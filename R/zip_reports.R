#' Make Zip Files of Finished Reports
#'
#' @description
#' Puts the finished reports of a rendered site into zip files, so that they can
#' be fetched together: all reports, and all reports at one level, such as all
#' institutions or all study programmes. Each format, HTML, PDF and Word, gets
#' zip files of its own, and so does each version of the reports, such as public
#' and internal. Run it after [render_versions()] or `quarto render`.
#'
#' @section The zip files:
#' With the versions `public` and `internal`, and the levels `institution` and
#' `programme`, the folder `output_dir` gets
#'
#' ```
#' public/public_all_html.zip
#' public/public_all_pdf.zip
#' public/public_institution_html.zip
#' public/public_institution_pdf.zip
#' public/public_programme_html.zip
#' public/public_programme_pdf.zip
#' internal/internal_all_html.zip
#' ...
#' ```
#'
#' A level or a format that a version does not have gets no file. The folder of
#' a version holds the zip files of the last call: those of an earlier call are
#' replaced or deleted, so that none of them holds a report that has since been
#' left out. Other files in the folder are not touched. A file `.saros-zips`
#' lists the zip files that belong to the function.
#'
#' @section HTML reports:
#' The pages keep their folders and names, since they link to each other. Unpack
#' the whole zip file before opening a page: figures, styles, tabs and data
#' files are files of their own, which the page finds by their place. The folder
#' says which level and group a page is for, such as
#' `mesos/institution/HVL/1_Results.html`.
#'
#' A zip file of one level holds the folder of the level, and the files outside
#' it that its pages use, such as styles and a logo. The pages of the other
#' levels and the front page of the site are not in it. Entries in the menus
#' that lead to them are removed from the pages in the zip file, and other links
#' to them become plain text. The site itself is not changed.
#'
#' PDF and Word files that the pages link to are in the HTML zip file too. The
#' search of the site needs a web server, and does not work in unpacked pages.
#'
#' @section PDF and Word reports:
#' The files lie in one folder, and are named by level, group and chapter, such
#' as `institution_HVL_1_Results.pdf`, so that a file still tells what it is
#' when it is sent on. All PDF and Word files of the site count as reports,
#' except those that [saros::make_link()] writes, which are named by a code of 32
#' characters.
#'
#' @section Who can have the files:
#' A zip file has no access restrictions of its own. Whoever can reach it can
#' read all the reports in it. The function therefore stops when `output_dir`
#' lies in a site, and leaves out the files that [setup_access_restrictions()]
#' writes. Give a zip file only to those who have access to all of its reports.
#'
#' @param sites *The folders of the finished reports*
#'
#'   `vector<character>` // Required
#'
#'   The folder of each version, named by the version, such as
#'   `c(public = "C:/sites/public", internal = "C:/sites/internal")`. This is
#'   what [render_versions()] returns. A single folder, such as `"_site"`, needs
#'   no name. Its zip files are then put in `output_dir` itself, and their names
#'   begin with the level.
#'
#' @param output_dir *Where to put the zip files*
#'
#'   `scalar<character>` // Required
#'
#'   A folder outside the sites. It is made if it does not exist, with a folder
#'   for each version.
#'
#' @param levels *The levels that get zip files of their own*
#'
#'   `vector<character>` // *default:* `NULL` (`optional`)
#'
#'   With `NULL`, the levels are found in the project: they are the folders that
#'   [setup_mesos()] made for the mesos variables. Otherwise, folders of the
#'   site, such as `"mesos/institution"`. A folder further down, such as
#'   `"mesos/programme/HVL"`, gives the reports below it. A name is used for the
#'   level in the names of the files, as in `c(universities =
#'   "mesos/institution")`. `character()` gives no zip files by level.
#'
#' @param all_reports *Whether to make a zip file of all reports*
#'
#'   `scalar<logical>` // *default:* `TRUE` (`optional`)
#'
#' @param formats *The formats that get zip files*
#'
#'   `vector<character>` // *default:* `NULL` (`optional`)
#'
#'   One or more of `"html"`, `"pdf"` and `"docx"`. With `NULL`, those that the
#'   site has.
#'
#' @param path *The Quarto project*
#'
#'   `scalar<character>` // *default:* `"."` (`optional`)
#'
#'   The folder with `_quarto.yml` that the reports were rendered from. It is
#'   read to find the levels.
#'
#' @return A data frame with a row for each zip file, invisibly: `version`,
#'   `level` (its folder in the site, `NA` for all reports), `format`,
#'   `n_reports` (the number of HTML pages, PDF files or Word files) and `file`.
#' @seealso [render_versions()], [setup_mesos()]
#' @export
#'
#' @examples
#' \dontrun{
#' sites <- render_versions(
#'   path = "Reports/2025",
#'   output_dirs = c(public = "C:/sites/2025/public", internal = "C:/sites/2025/internal")
#' )
#' zip_reports(sites, output_dir = "C:/zip/2025", path = "Reports/2025")
#'
#' # The PDF files of all institutions only
#' zip_reports(
#'   sites,
#'   output_dir = "C:/zip/2025",
#'   levels = "mesos/institution",
#'   all_reports = FALSE,
#'   formats = "pdf",
#'   path = "Reports/2025"
#' )
#' }
zip_reports <- function(sites,
                        output_dir,
                        levels = NULL,
                        all_reports = TRUE,
                        formats = NULL,
                        path = ".") {
  if (!rlang::is_bool(all_reports)) {
    cli::cli_abort("{.arg all_reports} must be {.code TRUE} or {.code FALSE}.")
  }
  wanted <- formats
  formats <- if (is.null(formats)) zip_formats else rlang::arg_match(formats, zip_formats, multiple = TRUE)
  sites <- check_zip_sites(sites)
  levels <- check_zip_levels(levels, sites, path)
  if (!all_reports && length(levels$folders) == 0L) {
    cli::cli_abort("There is nothing to make: {.arg all_reports} is {.code FALSE}, and there are no {.arg levels}.")
  }
  # The folder of each zip file in the site, `NA` for all reports.
  scopes <- c(if (all_reports) c(all = NA_character_), levels$folders)
  folders <- check_zip_folders(output_dir, sites, zip_names(names(sites), names(scopes), formats))

  work <- path_clean(tempfile("saros_zip_"))
  fs::dir_create(work)
  on.exit(unlink(work, recursive = TRUE, force = TRUE, expand = FALSE), add = TRUE)

  made <- list()
  for (i in seq_along(sites)) {
    index <- site_index(sites[[i]])
    for (label in names(scopes)) {
      for (format in formats) {
        # For files that get another name or other contents.
        staging <- fs::path(work, "staging")
        fs::dir_create(staging)
        contents <- if (format == "html") {
          html_zip_contents(index, scopes[[label]], levels$known, staging)
        } else {
          file_zip_contents(index, scopes[[label]], format, levels, staging)
        }
        if (is.null(contents)) {
          next
        }
        name <- zip_names(names(sites)[i], label, format)
        write_zip(fs::path(work, i, name), index$site, contents, staging)
        fs::dir_delete(staging)
        made[[length(made) + 1L]] <- data.frame(
          version = names(sites)[i],
          level = scopes[[label]],
          format = format,
          n_reports = contents$n_reports,
          file = as.character(fs::path(folders[[i]], name)),
          stringsAsFactors = FALSE
        )
      }
    }
  }
  if (length(made) == 0L) {
    cli::cli_abort("{cli::qty(length(sites))}The site{?s} {.path {unname(sites)}} {?has/have} no {.or {.val {formats}}} files to put in a zip file.")
  }
  made <- do.call(rbind, made)

  # Only when all of them are made.
  for (i in seq_along(sites)) {
    move_zips(fs::path(work, i), folders[[i]])
    zip_inform(made[made$version == names(sites)[i], , drop = FALSE], names(sites)[i], folders[[i]], wanted)
  }
  invisible(made)
}

zip_formats <- c("html", "pdf", "docx")

# Lists the zip files in a folder that zip_reports() may replace and delete.
zip_marker <- ".saros-zips"

# In every combination, such as `public_institution_pdf.zip`. A single site may
# have no name.
zip_names <- function(versions, labels, formats) {
  grid <- expand.grid(format = formats, label = labels, version = versions, stringsAsFactors = FALSE)
  paste0(ifelse(nzchar(grid$version), paste0(grid$version, "_"), ""), grid$label, "_", grid$format, ".zip")
}

## Checks ----------------------------------------------------------------------

check_zip_sites <- function(sites) {
  if (!is.character(sites) || length(sites) == 0L || anyNA(sites) || any(!nzchar(sites))) {
    cli::cli_abort("{.arg sites} must give the folder of the finished reports, one for each version, such as {.code c(public = \"C:/sites/public\")}.")
  }
  versions <- rlang::names2(sites)
  if (length(sites) > 1L && any(!nzchar(versions))) {
    cli::cli_abort("With more than one folder, each folder of {.arg sites} must be named by its version, such as {.code c(public = \"C:/sites/public\")}.")
  }
  # The name is used for a folder and in the names of the files.
  bad <- versions[nzchar(versions) & (!grepl("^[A-Za-z0-9_.-]+$", versions) | versions %in% c(".", ".."))]
  if (length(bad) > 0L) {
    cli::cli_abort("The version{?s} {.val {bad}} must be named with letters, digits, {.code _}, {.code -} and {.code .} only.")
  }
  if (anyDuplicated(path_key(versions)) > 0L) {
    cli::cli_abort("{.arg sites} names the version {.val {versions[duplicated(path_key(versions))][1]}} more than once.")
  }
  # As in setup_mesos(). fs has a `~` of its own on Windows.
  sites <- path.expand(sites)
  missing <- sites[!fs::dir_exists(sites)]
  if (length(missing) > 0L) {
    cli::cli_abort(c(
      "The folder{?s} {.path {unname(missing)}} in {.arg sites} {?does/do} not exist.",
      "i" = "Render the reports first, such as with {.fn render_versions}."
    ))
  }
  stats::setNames(path_clean(sites), versions)
}

# `folders`: the levels to make zip files of, named by what they are called in
# the names of the files. `known`: all levels that are known of, whose files are
# not for the zip files of another level.
check_zip_levels <- function(levels, sites, path) {
  path <- if (is_string(path)) path.expand(path)
  is_project <- !is.null(path) && any(fs::file_exists(fs::path(path, c("_quarto.yml", "_quarto.yaml"))))
  if (is.null(levels) && !is_project) {
    cli::cli_abort(c(
      "{.arg path} must be the folder of the Quarto project that the reports were rendered from, as the levels are found there.",
      "i" = "Or give the {.arg levels}, such as {.code \"mesos/institution\"}, or {.code character()} for none."
    ))
  }
  known <- if (is_project) project_levels(path_clean(path)) else character()
  if (is.null(levels)) {
    # A version may leave out a level, but one that no version has was not
    # rendered, or is rendered to another place.
    folders <- known[in_any_site(known, sites)]
    if (length(folders) == 0L) {
      cli::cli_inform("No levels were found: {.path {path_clean(path)}} has no folder of a mesos variable that was rendered.")
    }
    return(list(folders = stats::setNames(folders, level_labels(folders, known)), known = known))
  }

  if (!is.character(levels) || anyNA(levels)) {
    cli::cli_abort("{.arg levels} must be folders of the site, such as {.code \"mesos/institution\"}.")
  }
  folders <- gsub("\\", "/", unname(levels), fixed = TRUE)
  folders <- sub("/+$", "", sub("^(\\./+)+", "", folders))
  bad <- !nzchar(folders) | fs::is_absolute_path(folders) | grepl("(^|/)\\.{1,2}(/|$)", folders)
  if (any(bad)) {
    cli::cli_abort("{.val {unname(levels)[bad]}} in {.arg levels} must be a folder inside the site, relative to it, such as {.code \"mesos/institution\"}.")
  }
  absent <- !in_any_site(folders, sites)
  if (any(absent)) {
    cli::cli_abort(c(
      "{.arg levels} gives {.val {folders[absent]}}, which {cli::qty(sites)}{?is not in the site/is in none of the sites} {.path {unname(sites)}}."
    ))
  }
  labels <- rlang::names2(levels)
  labels[!nzchar(labels)] <- level_labels(folders, known)[!nzchar(labels)]
  if (any(grepl("[/\\\\:*?\"<>|[:cntrl:]]", labels))) {
    cli::cli_abort("The names of {.arg levels} are used in the names of files, and cannot have any of {.code / \\ : * ? \" < > |}.")
  }
  if (anyDuplicated(path_key(c("all", labels))) > 0L) {
    cli::cli_abort(c(
      "The {.arg levels} must have different names, and none can be {.val all}, the name of the zip file with all reports.",
      "i" = "Name them, as in {.code c(universities = \"mesos/institution\")}."
    ))
  }
  list(folders = stats::setNames(folders, labels), known = unique(c(known, folders)))
}

# In upper and lower case as written: the files are found by name, also on
# Windows.
in_any_site <- function(folders, sites) {
  has <- function(site, folder) {
    for (part in strsplit(folder, "/", fixed = TRUE)[[1]]) {
      if (!part %in% list.files(site)) {
        return(FALSE)
      }
      site <- fs::path(site, part)
    }
    fs::dir_exists(site)[[1]]
  }
  vapply(folders, function(folder) any(vapply(sites, has, logical(1), folder)), logical(1), USE.NAMES = FALSE)
}

# The folders of the mesos variables, from the root of the project. setup_mesos()
# puts `mesos_var` in the `_metadata.yml` of each.
project_levels <- function(project) {
  files <- list.files(project, pattern = "^_metadata\\.ya?ml$", recursive = TRUE)
  folders <- dirname(files)
  files <- files[folders != "."]
  folders <- folders[folders != "."]
  first <- order(lengths(strsplit(folders, "/", fixed = TRUE)), folders, method = "radix")
  levels <- character()
  for (i in first) {
    # The groups lie in the folder of a level, and can be hundreds.
    if (any(startsWith(folders[i], paste0(levels, "/", recycle0 = TRUE)))) {
      next
    }
    metadata <- tryCatch(yaml::read_yaml(fs::path(project, files[i])), error = function(e) NULL)
    if (is.list(metadata) && is.list(metadata$params) && !is.null(metadata$params$mesos_var)) {
      levels <- c(levels, folders[i])
    }
  }
  levels
}

# What a level is called in the names of files: `institution`, or `programme_HVL`
# for a folder further down in a level. More of the path where that is not
# enough to tell them apart.
level_labels <- function(folders, known) {
  labels <- vapply(folders, function(folder) {
    parent <- known[folder == known | startsWith(folder, paste0(known, "/", recycle0 = TRUE))]
    if (length(parent) == 0L) {
      return(basename(folder))
    }
    parent <- parent[which.min(nchar(parent))]
    gsub("/", "_", paste0(basename(parent), substring(folder, nchar(parent) + 1L)), fixed = TRUE)
  }, character(1), USE.NAMES = FALSE)
  key <- path_key(c("all", labels))
  same <- (duplicated(key) | duplicated(key, fromLast = TRUE))[-1]
  labels[same] <- gsub("/", "_", folders[same], fixed = TRUE)
  labels
}

# The folder for the zip files of each site.
check_zip_folders <- function(output_dir, sites, names) {
  if (!is_string(output_dir) || !nzchar(output_dir)) {
    cli::cli_abort("{.arg output_dir} must be a folder for the zip files.")
  }
  output_dir <- path.expand(output_dir)
  folders <- path_clean(ifelse(nzchar(names(sites)), fs::path(output_dir, names(sites)), output_dir))
  for (folder in folders) {
    site <- site_holding(folder, sites)
    if (!is.null(site)) {
      cli::cli_abort(c(
        "The zip files would be put in {.path {folder}}, which lies in the site {.path {site}}.",
        "x" = "All who can open the site could then fetch every report in them.",
        "i" = "Give an {.arg output_dir} outside the sites."
      ))
    }
    taken <- names[fs::file_exists(fs::path(folder, names)) & !names %in% listed_zips(folder)]
    if (length(taken) > 0L) {
      cli::cli_abort(c(
        "{.path {folder}} has the file{cli::qty(taken)}{?s} {.file {taken}}, which {.fn zip_reports} did not make.",
        "i" = "Move {cli::qty(taken)}{?it/them}, or give another {.arg output_dir}."
      ))
    }
  }
  folders
}

# One of the sites given, or another finished site that `folder` lies in.
site_holding <- function(folder, sites) {
  inside <- vapply(sites, function(site) path_is_within(folder, site), logical(1))
  if (any(inside)) {
    return(sites[inside][[1]])
  }
  repeat {
    has <- function(file) fs::file_exists(fs::path(folder, file))[[1]]
    if (has(versions_marker) || (has("site_libs") && (has("index.html") || has("search.json")))) {
      return(folder)
    }
    parent <- as.character(fs::path_dir(folder))
    if (parent == folder) {
      return(NULL)
    }
    folder <- parent
  }
}

# The zip files in a folder that belong to zip_reports().
listed_zips <- function(folder) {
  marker <- fs::path(folder, zip_marker)
  if (!fs::file_exists(marker)) {
    return(character())
  }
  lines <- readLines(marker, encoding = "UTF-8", warn = FALSE)
  lines[grepl("\\.zip$", lines) & basename(lines) == lines]
}

## What goes into a zip file ---------------------------------------------------

# The files of a site, from its root and with `/`, without those that only a web
# server uses. list.files() leaves out the files and folders whose names start
# with a dot, such as `.htaccess`.
site_index <- function(site) {
  files <- list.files(site, recursive = TRUE)
  files <- files[!basename(files) %in% versions_access_names &
    !files %in% c("search.json", "listings.json", "sitemap.xml", "robots.txt", "_redirects")]
  # The folder of the scripts and styles that the pages share, `site_libs`
  # unless the project says otherwise.
  libs <- unique(sub("^(.*?)/quarto-(html|nav)/.*$", "\\1", files[grepl("/quarto-(html|nav)/", files)], perl = TRUE))
  is_lib <- in_folders(files, libs)
  list(
    site = site,
    files = files,
    libs = libs,
    pages = files[!is_lib & grepl("\\.html?$", files, ignore.case = TRUE)],
    # Quarto keeps the figures of a page in `<page>_files`, and
    # saros::make_link() names its files by a hash.
    reports = files[!is_lib & !grepl("_files/", files, fixed = TRUE) & !grepl("[0-9a-f]{32}\\.[[:alnum:]]+$", files)]
  )
}

in_folders <- function(files, folders) {
  inside <- logical(length(files))
  for (folder in folders) {
    inside <- inside | startsWith(files, paste0(folder, "/"))
  }
  inside
}

# The files for a zip file of HTML reports: `as_is` those of the site, and
# `staged` the pages that are changed, which are written to the folder
# `staging`. NULL without pages.
html_zip_contents <- function(index, folder, known, staging) {
  if (is.na(folder)) {
    pages <- index$pages
    linked <- index$files
  } else {
    in_scope <- in_folders(index$files, folder)
    pages <- index$pages[in_folders(index$pages, folder)]
    # A page can link to a file outside the level, such as a questionnaire at
    # the root. Not to pages, nor to files of another level: they may be for
    # others to read.
    linked <- index$files[in_scope | !(index$files %in% index$pages | in_folders(index$files, known))]
  }
  if (length(pages) == 0L) {
    return(NULL)
  }

  changed <- character()
  used <- character()
  for (i in cli::cli_progress_along(pages, name = "Pages")) {
    page <- pages[i]
    bytes <- readBin(fs::path(index$site, page), "raw", file.size(fs::path(index$site, page)))
    if (any(bytes == as.raw(0L))) {
      # In UTF-16, and so not made by Quarto. It goes in as it is.
      next
    }
    out <- page_for_zip(bytes, page, index, linked)
    if (!identical(out$bytes, bytes)) {
      changed <- c(changed, page)
      fs::dir_create(fs::path_dir(fs::path(staging, page)))
      writeBin(out$bytes, as.character(fs::path(staging, page)))
    }
    if (!is.na(folder)) {
      used <- union(used, c(out$links, page_uses(bytes, page, index)))
    }
  }
  files <- if (is.na(folder)) index$files else union(index$files[in_scope], with_styles(used, index))
  list(as_is = setdiff(files, changed), staged = changed, n_reports = length(pages))
}

# The files that the files of `used` need in turn: all of a folder of shared
# scripts and styles, and what a style sheet names.
with_styles <- function(used, index) {
  used <- union(used, index$files[in_folders(index$files, index$libs[vapply(index$libs, function(lib) {
    any(startsWith(used, paste0(lib, "/")))
  }, logical(1))])])
  todo <- used[grepl("\\.css$", used) & !in_folders(used, index$libs)]
  done <- character()
  while (length(todo) > 0L) {
    text <- paste(readLines(fs::path(index$site, todo[1]), encoding = "UTF-8", warn = FALSE), collapse = "\n")
    links <- c(matched(text, css_url), matched(text, "@import\\s+[\"']([^\"']+)[\"']"))
    found <- intersect(resolve_links(links, dirname(todo[1])), index$files)
    done <- c(done, todo[1])
    used <- union(used, found)
    todo <- setdiff(c(todo, found[grepl("\\.css$", found)]), done)
  }
  used
}

# The same for a zip file of PDF or Word reports, which all get another name.
file_zip_contents <- function(index, folder, format, levels, staging) {
  files <- index$reports[grepl(paste0("\\.", format, "$"), index$reports, ignore.case = TRUE)]
  if (!is.na(folder)) {
    files <- files[in_folders(files, folder)]
  }
  if (length(files) == 0L) {
    return(NULL)
  }
  names <- report_names(files, levels)
  fs::file_copy(fs::path(index$site, files), fs::path(staging, names))
  list(as_is = character(), staged = names, n_reports = length(files))
}

# `mesos/institution/HVL/1_Results.pdf` becomes `institution_HVL_1_Results.pdf`.
# A level that the user has named has that name.
report_names <- function(files, levels) {
  folders <- unique(c(levels$folders, levels$known))
  labels <- level_labels(folders, levels$known)
  given <- match(folders, levels$folders)
  labels[!is.na(given)] <- names(levels$folders)[given[!is.na(given)]]
  names <- files
  # The folder furthest down last, so that it is the one that counts.
  for (i in order(nchar(folders))) {
    below <- in_folders(files, folders[i])
    names[below] <- paste0(labels[i], substring(files[below], nchar(folders[i]) + 1L))
  }
  flat <- function(x) gsub("/", "_", x, fixed = TRUE)
  names <- flat(names)
  same <- duplicated(tolower(names)) | duplicated(tolower(names), fromLast = TRUE)
  names[same] <- flat(files[same])
  # `a_b/c.pdf` and `a/b_c.pdf`
  while (anyDuplicated(tolower(names)) > 0L) {
    same <- duplicated(tolower(names))
    names[same] <- sub("(\\.[^.]*)$", "_2\\1", names[same])
  }
  names
}

## The pages -------------------------------------------------------------------

# A page as it is to be in a zip file, where only the files of `linked` are, or
# at least can be, linked to. `links` are the files it links to.
#
# Entries in the menus that lead to pages outside the zip file are removed.
# Quarto builds its menus of `<li>` in `<nav>`. Where that does not hold, and for
# other links, the link becomes plain text. A link to a folder, as that of the
# title of the site, gets the name of the page: without a web server it would
# show the list of files in the folder.
#
# The page is handled as bytes, since positions in a page of several megabytes
# are slow to find by character.
page_for_zip <- function(bytes, page, index, linked) {
  tags <- html_tags(rawToChar(bytes))
  if (is.null(tags)) {
    return(list(bytes = bytes, links = character()))
  }
  is_link <- !is.na(tags$href)
  target <- rep(NA_character_, length(is_link))
  target[is_link] <- resolve_links(tags$href[is_link], dirname(page))
  # The front page of a folder.
  front <- ifelse(nzchar(target), paste0(target, "/index.html"), "index.html")
  is_folder <- !is.na(target) & !target %in% index$files & front %in% index$files
  target[is_folder] <- front[is_folder]

  outside <- target %in% index$files & !target %in% linked
  leads_on <- is_link & !outside & nzchar(tags$href) & !startsWith(tags$href, "#")

  cut <- rbind(menu_entries(tags, outside, leads_on), page_buttons(tags, outside))
  unlink <- which(outside)
  cut <- rbind(cut, data.frame(from = tags$href_from[unlink], to = tags$href_to[unlink]))
  keep <- rep(TRUE, length(bytes))
  for (i in seq_len(nrow(cut))) {
    keep[cut$from[i]:cut$to[i]] <- FALSE
  }

  add <- which(is_folder & !outside)
  add <- add[keep[tags$from[add]]]
  bytes <- if (length(add) == 0L) {
    bytes[keep]
  } else {
    # The part of the link before any `?` or `#`.
    path <- sub("[?#].*$", "", tags$href[add])
    after <- tags$href_value_from[add] + nchar(path, "bytes") - 1L
    file <- lapply(ifelse(endsWith(path, "/"), "index.html", "/index.html"), charToRaw)
    from <- c(1L, after + 1L)
    to <- c(after, length(bytes))
    parts <- lapply(seq_along(from), function(i) {
      if (from[i] > to[i]) raw() else bytes[from[i]:to[i]][keep[from[i]:to[i]]]
    })
    unlist(c(rbind(parts, c(file, list(raw())))))
  }
  list(bytes = bytes, links = unique(target[target %in% linked]))
}

# The tags of a page that matter for its links, with their first and last byte.
# For `<a>` also the link, and where `href="..."` and what is in it are.
html_tags <- function(text) {
  tag <- "<(/?)(a|li|nav)\\b(?>[^>\"']+|\"[^\"]*\"|'[^']*')*+>"
  found <- gregexpr(tag, text, perl = TRUE, useBytes = TRUE, ignore.case = TRUE)[[1]]
  if (found[1] == -1L) {
    return(NULL)
  }
  from <- as.integer(found)
  to <- from + attr(found, "match.length") - 1L
  closes <- attr(found, "capture.length")[, 1] == 1L
  tags <- list(
    from = from, to = to, closes = closes,
    name = c("a", "li", "nav")[attr(found, "capture.length")[, 2]],
    text = character(length(from)),
    href = rep(NA_character_, length(from)),
    href_from = rep(NA_integer_, length(from)),
    href_to = rep(NA_integer_, length(from)),
    href_value_from = rep(NA_integer_, length(from))
  )
  tags$text[!closes] <- cut_bytes(text, from[!closes], to[!closes])

  is_link <- which(!closes & tags$name == "a")
  link <- tags$text[is_link]
  href <- regexpr("\\shref\\s*=\\s*(?:\"([^\"]*)\"|'([^']*)')", link, perl = TRUE, useBytes = TRUE, ignore.case = TRUE)
  has <- which(href != -1L)
  if (length(has) > 0L) {
    start <- pmax(attr(href, "capture.start")[has, 1], attr(href, "capture.start")[has, 2])
    length <- pmax(attr(href, "capture.length")[has, 1], attr(href, "capture.length")[has, 2])
    at <- is_link[has]
    tags$href[at] <- substring(link[has], start, start + length - 1L)
    Encoding(tags$href) <- "UTF-8"
    tags$href_from[at] <- from[at] + href[has] - 1L
    tags$href_to[at] <- tags$href_from[at] + attr(href, "match.length")[has] - 1L
    tags$href_value_from[at] <- from[at] + start - 1L
  }
  tags
}

# Parts of a text by the number of their first and last byte.
cut_bytes <- function(text, from, to) {
  Encoding(text) <- "bytes"
  substring(text, from, to)
}

# First and last byte of the menu entries that lead to pages outside alone. An
# entry with others below it stays as long as one of them does.
menu_entries <- function(tags, outside, leads_on) {
  none <- data.frame(from = integer(), to = integer())
  step <- ifelse(tags$closes, -1L, 1L)
  in_nav <- cumsum(ifelse(tags$name == "nav", step, 0L)) > 0L
  is_li <- tags$name == "li" & in_nav
  li <- lapply(tags, `[`, is_li)
  depth <- cumsum(step[is_li])
  if (!any(is_li) || any(depth < 0L) || depth[length(depth)] != 0L) {
    return(none)
  }
  # The nth to open at a depth is the nth to close at it.
  opens <- which(!li$closes)
  closes <- which(li$closes)
  opens <- opens[order(depth[opens], opens)]
  closes <- closes[order(depth[closes] + 1L, closes)]
  entry <- data.frame(from = li$from[opens], to = li$to[closes])
  count <- function(which) {
    at <- tags$from[which]
    findInterval(entry$to, at) - findInterval(entry$from, at)
  }
  # The path to the page, above its title, is a list too, and stays.
  drop <- count(outside) > 0L & count(leads_on) == 0L &
    !grepl("breadcrumb-item", li$text[opens], fixed = TRUE, useBytes = TRUE)
  entry[drop, , drop = FALSE]
}

# The buttons to the previous and next page below the text, when that page is
# outside.
page_buttons <- function(tags, outside) {
  buttons <- which(outside & grepl("pagination-link", tags$text, fixed = TRUE, useBytes = TRUE))
  ends <- which(tags$name == "a" & tags$closes)
  following <- ends[findInterval(buttons, ends) + 1L]
  buttons <- buttons[!is.na(following)]
  following <- following[!is.na(following)]
  data.frame(from = tags$from[buttons], to = tags$to[following])
}

css_url <- "url\\(\\s*[\"']?([^\"')]+?)[\"']?\\s*\\)"

# The files of the site that a page loads, such as scripts, styles, images and
# embedded pages.
page_uses <- function(bytes, page, index) {
  text <- rawToChar(bytes)
  uses <- c(
    matched(text, "\\s(?:src|data-src|poster|data-background-image|data-background-video)\\s*=\\s*(?|\"([^\"]*)\"|'([^']*)')"),
    matched(text, css_url)
  )
  # `<link rel="next">` names a page, and loads nothing.
  head <- matched(text, "<link\\b[^>]*?\\shref\\s*=\\s*[\"']([^\"']*)[\"']")
  uses <- resolve_links(uses, dirname(page))
  head <- setdiff(resolve_links(head, dirname(page)), index$pages)
  intersect(c(uses, head), index$files)
}

# What the first group of `pattern` holds in each match.
matched <- function(text, pattern) {
  found <- gregexpr(pattern, text, perl = TRUE, useBytes = TRUE)[[1]]
  if (found[1] == -1L) {
    return(character())
  }
  start <- attr(found, "capture.start")[, 1]
  length <- attr(found, "capture.length")[, 1]
  # Images and fonts written into the page are long, and no files.
  is_file <- length > 0L & length < 5000L
  out <- cut_bytes(text, start[is_file], start[is_file] + length[is_file] - 1L)
  Encoding(out) <- "UTF-8"
  unique(out)
}

# The files of a site that links on a page in `folder` lead to, from the root of
# the site: "" is the root. NA for links that lead out of the site.
resolve_links <- function(links, folder) {
  if (length(links) == 0L) {
    return(character())
  }
  each <- unique(links)
  path <- each
  path[!validUTF8(path)] <- NA
  path <- sub("[?#].*$", "", gsub("&amp;", "&", path, fixed = TRUE))
  # On Windows, Quarto writes `../..\doc/a.csv` for a link to `/doc/a.csv`, and
  # browsers take the one for the other.
  path <- gsub("\\", "/", path, fixed = TRUE)
  path[!nzchar(path) | grepl("^([A-Za-z][A-Za-z0-9+.-]*:|/)", path)] <- NA
  encoded <- which(grepl("%[0-9A-Fa-f]{2}", path))
  path[encoded] <- vapply(path[encoded], function(one) {
    one <- tryCatch(utils::URLdecode(one), error = function(e) NA_character_, warning = function(w) NA_character_)
    Encoding(one) <- "UTF-8"
    if (validUTF8(one)) one else NA_character_
  }, character(1))
  # The links of a page begin in few ways, such as with `../../`, and can be
  # thousands.
  begins <- attr(regexpr("^(\\.{1,2}/+)*", path, perl = TRUE), "match.length")
  start <- substr(path, 1L, begins)
  starts <- unique(start)
  start <- shorten_path(paste0(folder, "/", starts))[match(start, starts)]
  path <- ifelse(is.na(path), NA, paste0(start, ifelse(nzchar(start), "/", ""), substring(path, begins + 1L)))
  odd <- grepl("(^|/)\\.{0,2}(/|$)", path)
  path[odd] <- shorten_path(path[odd])
  path[path == ".." | startsWith(path, "../")] <- NA
  path[match(links, each)]
}

# `a/b/../c` becomes `a/c`, and `a/..` becomes "". fs::path_norm() gives `a` for
# the last one.
shorten_path <- function(path) {
  tidy <- function(x) sub("/$", "", sub("^/", "", gsub("/{2,}", "/", gsub("(^|/)\\.(?=/|$)", "", x, perl = TRUE))))
  path <- tidy(path)
  repeat {
    shorter <- tidy(gsub("(^|/)(?!\\.\\.(?:/|$))[^/]+/\\.\\.(?=/|$)", "", path, perl = TRUE))
    if (identical(shorter, path)) {
      return(path)
    }
    path <- shorter
  }
}

## Writing ---------------------------------------------------------------------

write_zip <- function(zip, site, contents, staging) {
  fs::dir_create(fs::path_dir(zip))
  add <- function(files, root) {
    if (length(files) > 0L) {
      write <- if (fs::file_exists(zip)) zip::zip_append else zip::zip
      write(as.character(zip), files, root = as.character(root), mode = "mirror", include_directories = FALSE)
    }
  }
  add(contents$as_is, site)
  add(contents$staged, staging)
}

# Puts the new zip files in place of those of an earlier call.
move_zips <- function(from, folder) {
  new <- if (fs::dir_exists(from)) list.files(from) else character()
  old <- listed_zips(folder)
  if (length(new) == 0L && length(old) == 0L) {
    return(invisible())
  }
  fs::dir_create(folder)
  list_zips <- function(names) {
    writeLines(
      enc2utf8(c("Zip files made by saros.base::zip_reports(), which replaces or deletes them when it runs again:", names)),
      fs::path(folder, zip_marker),
      useBytes = TRUE
    )
  }
  # First both, so that a call that is stopped here leaves none unlisted.
  list_zips(union(old, new))
  gone <- setdiff(old, new)
  gone <- gone[fs::file_exists(fs::path(folder, gone))]
  fs::file_delete(fs::path(folder, gone))
  fs::file_copy(fs::path(from, new), fs::path(folder, new), overwrite = TRUE)
  list_zips(new)
  if (length(gone) > 0L) {
    cli::cli_inform("Deleted {length(gone)} zip file{?s} of an earlier call from {.path {folder}}: {.file {gone}}.")
  }
}

zip_inform <- function(made, version, folder, wanted) {
  which <- if (nzchar(version)) "Version {.val {version}}" else "Zip files"
  if (nrow(made) > 0L) {
    size <- format(fs::file_size(made$file))
    cli::cli_inform(c(
      paste0(which, ": {.path {folder}}"),
      stats::setNames(sprintf("{.file %s}: %s, %s", braces(basename(made$file)), zip_counts(made), trimws(size)), rep("*", nrow(made)))
    ))
  }
  lacking <- setdiff(wanted, made$format)
  if (length(lacking) > 0L) {
    cli::cli_warn(paste0(if (nzchar(version)) which else "The site", " has no {.or {.val {lacking}}} files to put in a zip file."))
  }
}

zip_counts <- function(made) {
  what <- c(html = "page", pdf = "PDF file", docx = "Word file")[made$format]
  paste0(made$n_reports, " ", what, ifelse(made$n_reports == 1L, "", "s"))
}

# For text that cli reads as a template.
braces <- function(x) gsub("}", "}}", gsub("{", "{{", x, fixed = TRUE), fixed = TRUE)
