# Rendering the groups of a report side by side, for
# `render_versions(workers = )` (#342).
#
# Quarto renders the pages of a project one after another. Here each worker has
# a copy of the project of its own, and renders one folder of pages at a time in
# it. Quarto keeps the results of the chunks in `_freeze`; they are gathered
# from the copies, with the files that the pages wrote, and a last call to
# Quarto builds the whole site from them. That call runs no chunk, and it is
# what gives the pages their common navigation, search and links.
#
# A copy in which groups are rendered has the pages of one group at a time.
# Every call to Quarto reads the whole project first: with 2000 pages it took
# half a minute before the first page, and a sidebar with `contents: auto`
# doubled that and added 5 seconds to each page.
#
# The results of a finished group are kept in `_saros_render` in the project
# until its version is complete, so that a run that stopped can go on.

render_store_folder <- "_saros_render"
render_log_file <- "render_log.csv"

# Returns the folder of the rendered site of each version, or, with `sample`,
# the expected time of a full run.
render_versions_by_group <- function(project, versions, leave_out, site_dirs, excluded, work, workers, sample, quiet) {
  rlang::check_installed("quarto", reason = "to render the groups of a report.")
  rlang::check_installed("processx", reason = "to render several groups at the same time.")
  store <- as.character(fs::path(project, render_store_folder))
  fs::dir_create(store)
  # Quarto skips a folder whose name starts with `_`; this is for git.
  writeLines("*", fs::path(store, ".gitignore"))
  fs::dir_create(fs::path(work, "log"))

  plans <- lapply(rlang::set_names(names(versions)), function(version) {
    copy <- as.character(fs::path(work, "site", version))
    copy_project_except(project, copy, excluded)
    for (folder in leave_out[[version]]) {
      fs::dir_delete(fs::path(copy, folder))
    }
    units <- render_units(quarto_pages(copy, version, work))
    if (nrow(units) == 0L) {
      cli::cli_abort("Quarto finds no page to render for version {.val {version}} in {.path {project}}.")
    }
    included <- included_files(copy, units)
    units$version <- version
    units$fingerprint <- render_fingerprints(copy, units, version, included)
    units$id <- substr(as.character(openssl::md5(units$unit)), 1L, 12L)
    quarto_local_config(copy, list(execute = list(freeze = "auto")))
    list(
      version = version,
      # The whole project. The site is built here.
      copy = copy,
      store = as.character(fs::path(store, version)),
      site = as.character(fs::path_rel(site_dirs[[version]], project)),
      units = units,
      included = included
    )
  })

  jobs <- do.call(rbind, lapply(plans, function(plan) {
    units <- plan$units
    if (!is.null(sample)) units <- sample_units(units, sample)
    units
  }))
  rownames(jobs) <- NULL
  kept <- lapply(seq_len(nrow(jobs)), function(i) {
    render_kept(plans[[jobs$version[i]]]$store, jobs$id[i], jobs$fingerprint[i], if (!is.null(sample)) workers)
  })
  is_kept <- !vapply(kept, is.null, logical(1))
  jobs$status <- ifelse(is_kept, "kept", NA_character_)
  jobs$seconds <- vapply(kept, function(x) if (is.null(x)) NA_real_ else x$seconds, numeric(1))
  jobs$error <- jobs$log <- ""

  jobs <- render_jobs(jobs, plans, work, workers, store)
  log_file <- render_log_write(jobs, store, final = TRUE)
  stop_for_failed_groups(jobs, log_file)
  for (version in names(plans)) {
    restore_results(plans[[version]], jobs$id[jobs$version == version])
  }
  if (!is.null(sample)) {
    return(report_estimate(jobs, plans, workers, sample, work))
  }

  rendered <- character()
  for (version in names(plans)) {
    plan <- plans[[version]]
    n_pages <- sum(plan$units$pages)
    cli::cli_inform("Version {.val {version}}: building the site of {n_pages} page{?s} from the results.")
    started <- Sys.time()
    rendered[[version]] <- render_version_copy(plan$copy, version, plan$site, quiet)
    jobs <- rbind(jobs, final_round_row(jobs, version, n_pages, seconds_since(started)))
    render_log_write(jobs, store, final = TRUE)
  }
  # The site is complete, so the results have done their work.
  for (plan in plans) {
    try(unlink(plan$store, recursive = TRUE, force = TRUE, expand = FALSE), silent = TRUE)
  }
  rendered
}

## The pages and how they are divided -------------------------------------------

# The pages Quarto would render in the project, from its root and with `/`.
# Asked of Quarto itself, which knows the `render:` list and what it skips. It
# writes the list before the scripts of `pre-render`, and a script of ours stops
# it there. `quarto inspect` stops on the pages of setup_mesos() (#400).
quarto_pages <- function(copy, version, work) {
  probe <- as.character(fs::path(work, "pages", version))
  copy_project_except(copy, probe, character())
  on.exit(unlink(probe, recursive = TRUE, force = TRUE), add = TRUE)
  list_file <- as.character(fs::path(probe, "_saros_pages.txt"))
  reached <- fs::path(probe, "_saros_reached")
  # Quarto before 1.5 gives the list in the environment variable alone.
  writeLines(c(
    "pages <- Sys.getenv(\"QUARTO_PROJECT_INPUT_FILES\")",
    "if (nzchar(pages)) writeLines(enc2utf8(pages), \"_saros_pages.txt\", useBytes = TRUE)",
    "file.create(\"_saros_reached\")",
    "quit(status = 1)"
  ), fs::path(probe, "_saros_pages.R"))
  quarto_local_config(probe, list(project = list(`pre-render` = "_saros_pages.R")))

  log <- as.character(fs::path(probe, "_saros_pages.log"))
  process <- quarto_process(c("render", ".", "--profile", version), probe, log,
    env = c(QUARTO_USE_FILE_FOR_PROJECT_INPUT_FILES = list_file)
  )
  process$wait()
  if (!fs::file_exists(reached) || !fs::file_exists(list_file)) {
    cli::cli_abort(c(
      "Quarto could not list the pages of version {.val {version}}.",
      "x" = "{render_log_error(log)}",
      "i" = "No folder of a version was changed."
    ))
  }
  pages <- readLines(list_file, encoding = "UTF-8", warn = FALSE)
  pages <- unique(gsub("\\", "/", pages[nzchar(pages)], fixed = TRUE))
  # Quarto lists them in the order of the file system, which is any order on
  # Linux and macOS.
  sort(pages, method = "radix")
}

# What one call to Quarto renders. A folder of pages with no pages further down
# is a group. Any other page, such as an index of the groups, is rendered on its
# own: Quarto would render all that lies below its folder with it.
render_units <- function(pages) {
  folder <- dirname(pages)
  folders <- unique(folder)
  has_pages_below <- vapply(folders, function(one) any(startsWith(folders, paste0(one, "/"))), logical(1))
  is_group <- folder != "." & !has_pages_below[folder]
  unit <- ifelse(is_group, folder, pages)
  out <- data.frame(unit = unique(unit), stringsAsFactors = FALSE)
  out$is_group <- is_group[match(out$unit, unit)]
  out$files <- unname(split(pages, unit)[out$unit])
  out$pages <- lengths(out$files)
  # The other pages first: they are few, and a fault in one shows at once.
  out[order(out$is_group), , drop = FALSE]
}

# Groups spread over the whole list, since those next to each other may be of
# the same size or kind. As many of the other pages.
sample_units <- function(units, sample) {
  spread <- function(rows) {
    rows[unique(round(seq(1, length(rows), length.out = min(sample, length(rows)))))]
  }
  units[c(
    if (any(!units$is_group)) spread(which(!units$is_group)),
    if (any(units$is_group)) spread(which(units$is_group))
  ), , drop = FALSE]
}

# What the results of each unit depend on: the version, the packages, and the
# files of the project. A file in the folder of a group counts for that group
# alone, so that a correction there does not render the others again. The other
# pages do not count for the groups, unless a group includes them. They may
# themselves read any folder, so for them all files count.
render_fingerprints <- function(copy, units, version, included) {
  files <- sort(list.files(copy, recursive = TRUE, all.files = TRUE), method = "radix")
  sums <- paste(files, unname(tools::md5sum(file.path(copy, files))))
  base <- c(version, render_software())
  fingerprint <- function(lines) as.character(openssl::md5(paste(enc2utf8(c(base, lines)), collapse = "\n")))

  groups <- units$unit[units$is_group]
  of_group <- rep(NA_character_, length(files))
  for (group in groups) {
    of_group[startsWith(files, paste0(group, "/"))] <- group
  }
  own_page <- files %in% units$unit[!units$is_group]
  shared <- sums[(is.na(of_group) & !own_page) | files %in% included]
  vapply(seq_len(nrow(units)), function(i) {
    if (!units$is_group[i]) {
      return(fingerprint(c(units$unit[i], sums)))
    }
    fingerprint(c(units$unit[i], shared, sums[of_group %in% units$unit[i]]))
  }, character(1))
}

# The files that are included from outside their own folder. The chapters of
# the groups may be sources in a folder of their own, which Quarto also renders
# as pages, and which then looks like one more group. Quarto finds an included
# file from the folder of the page, also when it is a file included by the page
# that includes it, so each path is tried from every folder.
included_files <- function(copy, units) {
  files <- list.files(copy, recursive = TRUE, all.files = TRUE)
  sources <- files[grepl("[.](qmd|rmd|md)$", files, ignore.case = TRUE)]
  lines <- unlist(lapply(file.path(copy, sources), readLines, warn = FALSE, encoding = "UTF-8"), use.names = FALSE)
  paths <- stringi::stri_match_first_regex(lines, "\\{\\{<\\s*include\\s+[\"']?(.+?)[\"']?\\s*>\\}\\}")[, 2]
  paths <- unique(paths[!is.na(paths)])
  groups <- units$unit[units$is_group]
  found <- lapply(paths, function(path) {
    if (startsWith(path, "/")) {
      return(sub("^/+", "", path))
    }
    folders <- unique(dirname(sources))
    targets <- as.character(fs::path_norm(fs::path(folders, path)))
    targets[!(folders %in% groups & startsWith(targets, paste0(folders, "/")))]
  })
  intersect(unlist(found), files)
}

# DESCRIPTION has the time the package was built, which tells two builds of one
# version number apart.
render_software <- function() {
  packages <- vapply(c("saros", "saros.base"), function(package) {
    file <- system.file("DESCRIPTION", package = package)
    if (nzchar(file)) unname(tools::md5sum(file)) else ""
  }, character(1))
  c(R.version.string, as.character(quarto::quarto_version()), packages)
}

## Kept results -------------------------------------------------------------------

# The results of a unit are `<id>.zip` with the files, from the root of the
# project, and `<id>.rds`, written last. There is no archive for pages without
# chunks. NULL when there are no results, or none that fit.
render_kept <- function(store, id, fingerprint, workers = NULL) {
  record <- fs::path(store, paste0(id, ".rds"))
  if (!fs::file_exists(record)) {
    return(NULL)
  }
  kept <- tryCatch(readRDS(record), error = function(e) NULL)
  if (!is.list(kept) || !identical(kept$fingerprint, fingerprint)) {
    return(NULL)
  }
  if (kept$files > 0L && !fs::file_exists(fs::path(store, paste0(id, ".zip")))) {
    return(NULL)
  }
  # For an estimate, only a time measured with as many workers will do.
  if (!is.null(workers) && !identical(as.integer(kept$workers), as.integer(workers))) {
    return(NULL)
  }
  kept
}

# Quarto gives every page the same libraries, some megabytes of fonts and
# scripts, so they are kept once.
site_libs_folder <- "_freeze/site_libs"

keep_results <- function(copy, new_files, store, job, seconds, workers) {
  fs::dir_create(store)
  unlink(fs::path(store, paste0(job$id, c(".rds", ".zip", ".log"))), expand = FALSE)
  is_lib <- startsWith(new_files, paste0(site_libs_folder, "/"))
  libs <- new_files[is_lib]
  libs <- libs[!file.exists(file.path(store, sub("^_freeze/", "", libs)))]
  if (length(libs) > 0L) {
    to <- file.path(store, sub("^_freeze/", "", libs))
    fs::dir_create(unique(dirname(to)))
    fs::file_copy(file.path(copy, libs), to, overwrite = TRUE)
  }
  # Zipped outside the project first, so that a file that a program for
  # synchronising has locked, or a full disk, leaves nothing half written.
  results <- new_files[!is_lib]
  if (length(results) > 0L) {
    packed <- tempfile(fileext = ".zip")
    on.exit(unlink(packed), add = TRUE)
    zip::zip(packed, results, root = copy, mode = "mirror", include_directories = FALSE)
    fs::file_copy(packed, fs::path(store, paste0(job$id, ".zip")), overwrite = TRUE)
  }
  saveRDS(
    list(unit = job$unit, fingerprint = job$fingerprint, seconds = seconds, workers = workers, files = length(results)),
    fs::path(store, paste0(job$id, ".rds"))
  )
}

restore_results <- function(plan, ids) {
  libs <- fs::path(plan$store, "site_libs")
  if (fs::dir_exists(libs)) {
    fs::dir_create(fs::path(plan$copy, "_freeze"))
    fs::dir_copy(libs, fs::path(plan$copy, site_libs_folder), overwrite = TRUE)
  }
  archives <- fs::path(plan$store, paste0(ids, ".zip"))
  for (archive in archives[fs::file_exists(archives)]) {
    zip::unzip(archive, exdir = plan$copy, overwrite = TRUE)
  }
}

## Running the groups ---------------------------------------------------------------

# Renders the jobs that have no status, `workers` at a time, and returns the
# jobs with their status, time and error. One that fails does not stop the rest.
render_jobs <- function(jobs, plans, work, workers, store) {
  todo <- which(is.na(jobs$status))
  render_jobs_inform(jobs, workers, length(todo))
  render_log_write(jobs, store)
  running <- rep(list(NULL), workers)
  copies <- rep(list(NULL), workers)
  on.exit(
    for (one in running) {
      if (!is.null(one)) try(one$process$kill_tree(), silent = TRUE)
    },
    add = TRUE
  )
  started <- Sys.time()
  total <- length(todo)
  done <- 0L
  while (length(todo) > 0L || !all(vapply(running, is.null, logical(1)))) {
    for (k in seq_len(workers)) {
      if (is.null(running[[k]]) && length(todo) > 0L) {
        job <- jobs[todo[1], ]
        if (!identical(copies[[k]][c("version", "for_groups")], list(version = job$version, for_groups = job$is_group))) {
          if (!is.null(copies[[k]])) unlink(copies[[k]]$folder, recursive = TRUE, force = TRUE)
          copies[[k]] <- worker_copy(plans[[job$version]], job$is_group, fs::path(work, "worker", k, paste0(job$version, if (job$is_group) "-groups")))
        }
        running[[k]] <- start_unit(todo[1], job, copies[[k]], plans[[job$version]], fs::path(work, "log", paste0("worker", k, ".log")))
        todo <- todo[-1]
      }
    }
    Sys.sleep(0.2)
    for (k in seq_len(workers)) {
      one <- running[[k]]
      if (is.null(one) || one$process$is_alive()) next
      # `list(NULL)`: assigning NULL would take the worker out of the list.
      running[k] <- list(NULL)
      finished <- finish_unit(one, jobs[one$row, ], copies[[k]], plans[[jobs$version[one$row]]], workers)
      copies[[k]]$files <- finished$files
      jobs[one$row, names(finished$result)] <- finished$result
      done <- done + 1L
      render_log_write(jobs, store)
      progress_inform(jobs[one$row, ], done, total, started, several = length(plans) > 1L)
    }
  }
  jobs
}

# For the groups, a copy without their pages: start_unit() puts in those of one
# group at a time. Their folders and all other files are there, and the pages
# that others include. The other pages may list the groups, so they get the
# whole project.
worker_copy <- function(plan, for_groups, folder) {
  folder <- as.character(folder)
  units <- plan$units
  pages <- if (for_groups) setdiff(unlist(units$files[units$is_group]), plan$included)
  copy_project_except(plan$copy, folder, fs::path(plan$copy, pages))
  list(version = plan$version, for_groups = for_groups, folder = folder, site = plan$site, files = files_state(folder))
}

start_unit <- function(row, job, copy, plan, log) {
  log <- as.character(log)
  if (job$is_group) {
    pages <- setdiff(job$files[[1]], plan$included)
    fs::file_copy(fs::path(plan$copy, pages), fs::path(copy$folder, pages), overwrite = TRUE)
  }
  list(
    row = row,
    log = log,
    started = Sys.time(),
    process = quarto_unit_process(job, copy$folder, copy$version, log)
  )
}

# Quarto takes brackets and braces in a path for a pattern, and then finds no
# page. So it is started in the folder of the group, or of the page.
quarto_unit_process <- function(job, copy, version, log, args = character()) {
  folder <- if (job$is_group) job$unit else dirname(job$unit)
  quarto_process(
    c("render", if (job$is_group) "." else basename(job$unit), "--profile", version, args),
    as.character(fs::path(copy, folder)), log
  )
}

finish_unit <- function(one, job, copy, plan, workers) {
  seconds <- seconds_since(one$started)
  # The rendered pages are not needed, only their results.
  unlink(fs::path(copy$folder, copy$site), recursive = TRUE, force = TRUE)
  if (job$is_group) {
    # Not unlink(), which takes `[` in a name for a pattern.
    fs::file_delete(fs::path(copy$folder, setdiff(job$files[[1]], plan$included)))
  }
  files <- files_state(copy$folder)
  new_files <- names(files)[!names(files) %in% names(copy$files) | files != copy$files[names(files)]]
  error <- if (!identical(one$process$get_exit_status(), 0L)) render_log_error(one$log)
  if (is.null(error)) {
    error <- tryCatch(
      {
        keep_results(copy$folder, new_files, plan$store, job, seconds, workers)
        NULL
      },
      error = function(e) paste("It was rendered, but its results could not be kept:", one_line(conditionMessage(e)))
    )
  }
  result <- list(status = "rendered", seconds = seconds, error = "", log = "")
  if (!is.null(error)) {
    result$status <- "failed"
    result$error <- error
    result$log <- tryCatch(
      {
        fs::dir_create(plan$store)
        log <- fs::path(plan$store, paste0(job$id, ".log"))
        fs::file_copy(one$log, log, overwrite = TRUE)
        as.character(log)
      },
      error = function(e) ""
    )
  }
  list(result = result, files = files)
}

# The files of a worker's copy, and what shows that one has changed. Quarto's
# own files and the caches of knitr are no results.
files_state <- function(folder) {
  files <- list.files(folder, recursive = TRUE, all.files = TRUE)
  files <- files[!grepl("^[.]quarto/|(^|/)[^/]+_cache/", files)]
  info <- file.info(file.path(folder, files), extra_cols = FALSE)
  stats::setNames(paste(info$size, as.numeric(info$mtime)), files)
}

## Quarto ----------------------------------------------------------------------------

quarto_process <- function(args, folder, log, env = character()) {
  # The R of this session, as with quarto::quarto_render(): Quarto may find
  # another one.
  if (!nzchar(Sys.getenv("QUARTO_R"))) {
    env <- c(env, QUARTO_R = R.home("bin"))
  }
  processx::process$new(
    quarto::quarto_path(), args,
    wd = folder, stdout = log, stderr = "2>&1",
    env = c("current", env), cleanup_tree = TRUE
  )
}

# Adds options to `_quarto.yml.local`, which Quarto puts over `_quarto.yml` and
# over the file of the profile. For a copy of a project only.
quarto_local_config <- function(copy, options) {
  file <- fs::path(copy, "_quarto.yml.local")
  if (fs::file_exists(file)) {
    present <- yaml::read_yaml(file)
    if (is.list(present)) options <- utils::modifyList(present, options)
  }
  yaml::write_yaml(options, file, handlers = list(logical = yaml::verbatim_logical))
}

# The error of a render, on one line. The output of knitr is the progress of the
# chunks, then the message, then `Quitting from`. The words of R depend on the
# language it runs in, so the message is taken by its place.
render_log_error <- function(log) {
  lines <- if (fs::file_exists(log)) readLines(log, warn = FALSE, encoding = "UTF-8") else character()
  lines <- cli::ansi_strip(stringi::stri_enc_toutf8(lines, validate = TRUE))
  lines <- trimws(gsub("\r", "", lines))
  quarto_error <- which(startsWith(lines, "ERROR:"))
  progress <- which(grepl("^[0-9]+/[0-9]+( |$)", lines))
  if (length(quarto_error) > 0L) {
    lines <- lines[seq(quarto_error[1], length(lines))]
  } else if (length(progress) > 0L) {
    lines <- lines[-seq_len(max(progress))]
  }
  drop <- !nzchar(lines) | grepl("^(Execution halted|WARN: Error encountered when rendering files|Stack trace:|at )", lines)
  lines <- lines[!drop]
  if (length(lines) == 0L) {
    return("Quarto stopped without a message.")
  }
  one_line(utils::head(lines, 12L))
}

one_line <- function(x) {
  x <- trimws(gsub("[[:space:]]+", " ", paste(x, collapse = " ")))
  if (nchar(x) > 500L) paste0(substr(x, 1L, 497L), "...") else x
}

## The table and the messages ----------------------------------------------------------

render_log_table <- function(jobs) {
  jobs <- jobs[!is.na(jobs$status), ]
  data.frame(
    version = jobs$version,
    group = jobs$unit,
    pages = jobs$pages,
    status = jobs$status,
    seconds = round(jobs$seconds, 1),
    error = jobs$error,
    log = jobs$log
  )
}

# Written after each group, so that a run can be followed. A spreadsheet that
# has the file open can lock it, and that must not stop the run.
render_log_write <- function(jobs, store, final = FALSE) {
  write <- function(file) {
    tryCatch(
      {
        suppressWarnings(utils::write.csv(render_log_table(jobs), file, row.names = FALSE, fileEncoding = "UTF-8"))
        TRUE
      },
      error = function(e) FALSE
    )
  }
  file <- fs::path(store, render_log_file)
  if (write(file) || !final) {
    return(invisible(file))
  }
  other <- fs::path(store, sub("[.]csv$", format(Sys.time(), "-%Y%m%d-%H%M%S.csv"), render_log_file))
  if (write(other)) {
    cli::cli_warn("{.path {file}} could not be written, so the table is in {.path {other}}.")
  }
  invisible(other)
}

render_jobs_inform <- function(jobs, workers, n_todo) {
  n_kept <- sum(!is.na(jobs$status))
  cli::cli_inform(c(
    if (n_todo > 0L) "Rendering {n_todo} group{?s} or single page{?s}, {min(workers, n_todo)} at a time.",
    "i" = if (n_kept > 0L) "{n_kept} {cli::qty(n_kept)}{?is/are} kept from an earlier run, as nothing {?it depends/they depend} on has changed."
  ))
}

progress_inform <- function(job, done, total, started, several) {
  left <- total - done
  expected <- if (left > 0L) {
    paste0(", about ", format_duration(seconds_since(started) / done * left), " left")
  } else {
    ""
  }
  name <- if (several) paste0(job$unit, " (", job$version, ")") else job$unit
  if (job$status == "failed") {
    cli::cli_inform(c("x" = "{done}/{total} {.val {name}} failed after {format_duration(job$seconds)}{expected}: {job$error}"))
  } else {
    cli::cli_inform(c("v" = "{done}/{total} {.val {name}}: {format_duration(job$seconds)}{expected}"))
  }
}

stop_for_failed_groups <- function(jobs, log_file) {
  failed <- jobs[jobs$status == "failed", ]
  if (nrow(failed) == 0L) {
    return(invisible())
  }
  shown <- utils::head(failed, 5L)
  name <- paste0(shown$unit, " (", shown$version, ")")
  text <- gsub("}", "}}", gsub("{", "{{", paste0(name, ": ", shown$error), fixed = TRUE), fixed = TRUE)
  more <- nrow(failed) - nrow(shown)
  cli::cli_abort(c(
    "{nrow(failed)} of {nrow(jobs)} group{?s} or single page{?s} could not be rendered.",
    rlang::set_names(text, rep("x", length(text))),
    " " = if (more > 0L) "And {more} more.",
    "i" = "No folder of a version was changed. The groups that were rendered are kept, so the same call renders the others only.",
    "i" = "The time, status and error of each group are in {.path {log_file}}."
  ), call = rlang::caller_env(2))
}

final_round_row <- function(jobs, version, pages, seconds) {
  row <- jobs[1L, ]
  row[] <- NA
  row$version <- version
  row$unit <- "(the whole site)"
  row$pages <- pages
  row$status <- "rendered"
  row$seconds <- seconds
  row$error <- row$log <- ""
  row
}

## The estimate --------------------------------------------------------------------------

# The expected seconds of a full run: the mean time of the groups and of the
# other pages in the sample, times their number, shared by the workers, and the
# last call to Quarto for all pages.
estimate_render_time <- function(jobs, plans, workers, site) {
  parts <- vapply(names(plans), function(version) {
    units <- plans[[version]]$units
    mine <- jobs[jobs$version == version, ]
    of_kind <- function(group) {
      n <- sum(units$is_group == group)
      if (n == 0L) 0 else n * mean(mine$seconds[mine$is_group == group])
    }
    c(
      groups = (of_kind(TRUE) + of_kind(FALSE)) / workers,
      site = site[[version]][["fixed"]] + site[[version]][["page"]] * sum(units$pages)
    )
  }, numeric(2))
  rowSums(parts)
}

# What the last call to Quarto costs: once for the whole project, and for each
# page. Both grow with the size of the project, so they are measured in the
# whole of it, on one group of the sample, whose results are there. The first
# page takes longer than the others, so there must be a few of them.
time_of_site <- function(plan, jobs, log) {
  job <- jobs[order(!jobs$is_group, -jobs$pages), ][1L, ]
  pages <- job$files[[1]]
  if (!job$is_group) {
    # There are no groups, and Quarto renders a whole folder or a single page.
    fs::file_delete(fs::path(plan$copy, setdiff(unlist(plan$units$files), pages)))
  }
  for (i in seq_len(max(0L, 4L - length(pages)))) {
    copy_page_with_results(plan$copy, rep(pages, length.out = 4L)[i], paste0("-saros", i))
  }
  started <- Sys.time()
  if (!job$is_group) {
    job$is_group <- TRUE
    job$unit <- "."
  }
  process <- quarto_unit_process(job, plan$copy, plan$version, log, "--use-freezer")
  on.exit(process$kill_tree(), add = TRUE)
  # Quarto says when it starts each page: `[ 2/10] rep/f_uni/A/2.qmd`.
  page_started <- numeric()
  while (process$is_alive()) {
    Sys.sleep(0.05)
    n <- sum(grepl("(^|\r)\\[ *[0-9]+/[0-9]+\\]", readLines(log, warn = FALSE), useBytes = TRUE))
    page_started <- c(page_started, rep(seconds_since(started), max(0L, n - length(page_started))))
  }
  total <- seconds_since(started)
  if (!identical(process$get_exit_status(), 0L)) {
    cli::cli_abort(c(
      "The groups of the sample were rendered, but Quarto could not build pages from their results.",
      "x" = "{render_log_error(log)}"
    ), call = rlang::caller_env(3))
  }
  time_per_page(page_started, total)
}

time_per_page <- function(page_started, total) {
  n <- length(page_started)
  if (n < 3L) {
    return(c(fixed = 0, page = total / max(n, 1L)))
  }
  page <- (page_started[n] - page_started[2]) / (n - 2)
  c(fixed = max(0, total - n * page), page = page)
}

copy_page_with_results <- function(copy, page, suffix) {
  stem <- sub("[.][^.]*$", "", page)
  fs::file_copy(fs::path(copy, page), fs::path(copy, paste0(stem, suffix, substring(page, nchar(stem) + 1L))))
  results <- fs::path(copy, "_freeze", stem)
  if (fs::dir_exists(results)) {
    fs::dir_copy(results, paste0(results, suffix))
  }
}

report_estimate <- function(jobs, plans, workers, sample, work) {
  cli::cli_inform("Timing how Quarto builds the pages of the site from the results.")
  site <- lapply(plans, function(plan) {
    time_of_site(plan, jobs[jobs$version == plan$version, ], as.character(fs::path(work, "log", "site.log")))
  })
  expected <- estimate_render_time(jobs, plans, workers, site)
  n_groups <- sum(vapply(plans, function(plan) sum(plan$units$is_group), integer(1)))
  n_pages <- sum(vapply(plans, function(plan) sum(plan$units$pages), integer(1)))
  mean_group <- mean(jobs$seconds[jobs$is_group])
  cli::cli_inform(c(
    "A full run is expected to take about {format_duration(sum(expected))} with {workers} worker{?s}:",
    "*" = if (n_groups > 0L) "{format_duration(expected[['groups']])} for the results of {n_groups} group{?s}, {format_duration(mean_group)} each, and of the other pages",
    "*" = if (n_groups == 0L) "{format_duration(expected[['groups']])} for the results of the pages",
    "*" = "{format_duration(expected[['site']])} to build the site of {n_pages} page{?s} from them",
    "i" = if (sample < workers && n_groups > sample) "The sample was smaller than the number of workers. A group takes longer when all workers are busy, so give {.arg sample} at least {workers}.",
    "i" = "No folder of a version was changed. The results of the sample are kept for the full run."
  ))
  as.difftime(sum(expected), units = "secs")
}

seconds_since <- function(time) {
  as.numeric(difftime(Sys.time(), time, units = "secs"))
}

format_duration <- function(seconds) {
  if (seconds < 59.5) {
    return(paste(max(1, round(seconds)), "s"))
  }
  minutes <- round(seconds / 60)
  if (minutes < 60) {
    return(paste(minutes, "min"))
  }
  paste(minutes %/% 60, "h", minutes %% 60, "min")
}
