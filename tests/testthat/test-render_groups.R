# GH #342. render_versions(workers = ) renders the groups of a report side by
# side, in copies of the project, and builds the site from their results. One
# group that fails does not stop the others, the groups that are done are kept
# for the next call, and a table tells how each one went.

## The parts, without Quarto ---------------------------------------------------

testthat::test_that("a folder of pages with none further down is a group, and other pages stand alone (#342)", {
  units <- saros.base:::render_units(c(
    "index.qmd", "rep/index.qmd", "rep/f/A/1.qmd", "rep/f/A/2.qmd", "rep/f/B/1.qmd",
    # A group with a page of its own above the pages of its programmes.
    "rep/s/C/1.qmd", "rep/s/C/P/1.qmd",
    # `rep/f/AB` begins like `rep/f/A`, and is no part of it.
    "rep/f/AB/1.qmd"
  ))
  testthat::expect_identical(units$unit, c(
    "index.qmd", "rep/index.qmd", "rep/s/C/1.qmd", "rep/f/A", "rep/f/B", "rep/s/C/P", "rep/f/AB"
  ))
  testthat::expect_identical(units$is_group, rep(c(FALSE, TRUE), c(3, 4)))
  testthat::expect_identical(units$pages, c(1L, 1L, 1L, 2L, 1L, 1L, 1L))
  testthat::expect_identical(units$files[[4]], c("rep/f/A/1.qmd", "rep/f/A/2.qmd"))
})

testthat::test_that("the pages are in the same order whatever order Quarto lists them in (#342)", {
  project <- withr::local_tempdir()
  writeLines(c("project:", "  type: website"), fs::path(project, "_quarto.yml"))
  listed <- function(...) {
    testthat::local_mocked_bindings(
      quarto_process = function(args, folder, log, env) {
        writeLines(c(...), env[["QUARTO_USE_FILE_FOR_PROJECT_INPUT_FILES"]])
        fs::file_create(fs::path(folder, "_saros_reached"))
        list(wait = function() NULL)
      },
      .package = "saros.base"
    )
    saros.base:::quarto_pages(project, "public", withr::local_tempdir())
  }
  pages <- c("g/A/1.qmd", "g/A/2.qmd", "g/B/1.qmd", "index.qmd")
  testthat::expect_identical(listed("index.qmd", "g/B/1.qmd", "g/A/2.qmd", "g/A/1.qmd"), pages)
  testthat::expect_identical(listed("g\\A\\1.qmd", "index.qmd", "g\\B\\1.qmd", "g\\A\\2.qmd"), pages)
})

testthat::test_that("the sample is spread over the groups, with as many of the other pages (#342)", {
  units <- saros.base:::render_units(c("index.qmd", paste0("g/", sprintf("%02d", 1:10), "/a.qmd")))
  sampled <- function(n) saros.base:::sample_units(units, n)$unit
  testthat::expect_identical(sampled(3), c("index.qmd", "g/01", "g/06", "g/10"))
  testthat::expect_identical(sampled(1), c("index.qmd", "g/01"))
  testthat::expect_identical(sampled(99), units$unit)
})

testthat::test_that("the results of a group depend on its own files and the shared ones, not on those of other groups (#342)", {
  copy <- withr::local_tempdir()
  put <- function(file, text) {
    fs::dir_create(fs::path(copy, fs::path_dir(file)))
    writeLines(text, fs::path(copy, file))
  }
  put("data.csv", "1")
  put("_ch.qmd", "chapter")
  put("index.qmd", "home")
  put("about.qmd", "{{< include part.qmd >}}")
  put("part.qmd", "a page that another page includes")
  put("source/ch.qmd", "a source file that is also a page")
  put("g/A/ch.qmd", c("{{< include ../../source/ch.qmd >}}", "{{< include _own.qmd >}}"))
  put("g/A/_own.qmd", "a")
  put("g/B/ch.qmd", "{{< include \"/source/ch.qmd\" >}}")
  units <- saros.base:::render_units(c("index.qmd", "about.qmd", "part.qmd", "source/ch.qmd", "g/A/ch.qmd", "g/B/ch.qmd"))
  included <- saros.base:::included_files(copy, units)
  testthat::expect_identical(sort(included), c("part.qmd", "source/ch.qmd"))
  testthat::local_mocked_bindings(render_software = function() "1", .package = "saros.base")
  prints <- function(version = "public") {
    stats::setNames(saros.base:::render_fingerprints(copy, units, version, included), units$unit)
  }
  changed_by <- function(change) {
    before <- prints()
    change
    names(before)[before != prints()]
  }
  testthat::expect_identical(prints(), prints())
  testthat::expect_identical(changed_by(put("g/A/ch.qmd", "a3")), c("index.qmd", "about.qmd", "part.qmd", "g/A"))
  testthat::expect_identical(changed_by(put("index.qmd", "home2")), c("index.qmd", "about.qmd", "part.qmd"))
  testthat::expect_identical(changed_by(put("data.csv", "2")), units$unit)
  testthat::expect_identical(changed_by(put("_ch.qmd", "chapter2")), units$unit)
  testthat::expect_identical(changed_by(put("part.qmd", "part2")), units$unit)
  testthat::expect_identical(changed_by(put("source/ch.qmd", "source2")), units$unit)
  testthat::expect_identical(changed_by(put("g/A/_own.qmd", "a2")), c("index.qmd", "about.qmd", "part.qmd", "g/A"))
  testthat::expect_identical(changed_by(put("new.csv", "x")), units$unit)

  testthat::expect_false(any(prints("public") == prints("internal")))
  before <- prints()
  testthat::local_mocked_bindings(render_software = function() "2", .package = "saros.base")
  testthat::expect_false(any(before == prints()))
})

testthat::test_that("the packages and programs of a render tell two builds of one version apart (#342)", {
  skip_unless_quarto_renders()
  software <- saros.base:::render_software()
  testthat::expect_identical(software[[1]], R.version.string)
  testthat::expect_identical(software[[2]], as.character(quarto::quarto_version()))
  testthat::expect_match(software[["saros.base"]], "^[0-9a-f]{32}$")
})

testthat::test_that("the error is found in the output of Quarto by its place, whatever the language (#342)", {
  log <- withr::local_tempfile(fileext = ".log")
  error_of <- function(...) {
    writeLines(enc2utf8(c(...)), log, useBytes = TRUE)
    saros.base:::render_log_error(as.character(log))
  }
  progress <- c("\r[1/2] g\\C\\c1.qmd\r", "\r", "processing file: c1.qmd\r", "1/3                  \r", "2/3 [unnamed-chunk-1]\r")
  testthat::expect_identical(
    error_of(progress, "Error:\r", "! no data\r", "\r", "Quitting from c1.qmd:5-7 [unnamed-chunk-1]\r", "Execution halted\r", "WARN: Error encountered when rendering files"),
    "Error: ! no data Quitting from c1.qmd:5-7 [unnamed-chunk-1]"
  )
  testthat::expect_identical(
    error_of(progress, "Feil i f(x) : ingen data for B\u00f8", "Quitting from c1.qmd:5-7 [b]"),
    "Feil i f(x) : ingen data for B\u00f8 Quitting from c1.qmd:5-7 [b]"
  )
  testthat::expect_identical(
    error_of("\033[31mERROR: Render failed due to invalid YAML.\033[39m", "", "Stack trace:", "    at main (file:///quarto.js:1:1)"),
    "ERROR: Render failed due to invalid YAML."
  )
  testthat::expect_identical(error_of(""), "Quarto stopped without a message.")
  testthat::expect_identical(nchar(error_of(progress, strrep("x", 900))), 500L)
  testthat::expect_identical(saros.base:::render_log_error("no/such/file.log"), "Quarto stopped without a message.")
})

testthat::test_that("the expected time follows the number of groups, pages and workers (#342)", {
  plans <- list(v = list(version = "v", units = saros.base:::render_units(c(
    "index.qmd", paste0("g/", rep(1:100, each = 2), "/", c("a", "b"), ".qmd")
  ))))
  jobs <- data.frame(version = "v", is_group = c(FALSE, TRUE, TRUE), seconds = c(8, 30, 50))
  testthat::expect_equal(
    saros.base:::estimate_render_time(jobs, plans, workers = 4, site = list(v = c(fixed = 20, page = 2))),
    c(groups = (100 * 40 + 8) / 4, site = 20 + 2 * 201)
  )
  # Five pages started after 10, 16, 18, 20 and 22 seconds, and 5 seconds to
  # end with. The first page took longer, and counts in the fixed part.
  testthat::expect_equal(saros.base:::time_per_page(c(10, 16, 18, 20, 22), 29), c(fixed = 19, page = 2))
  # Without the times of the pages, the whole is shared among them.
  testthat::expect_equal(saros.base:::time_per_page(numeric(), 12), c(fixed = 0, page = 12))
  testthat::expect_identical(
    vapply(c(0.2, 45, 59.6, 600, 3570, 12000), saros.base:::format_duration, character(1)),
    c("1 s", "45 s", "1 min", "10 min", "1 h 0 min", "3 h 20 min")
  )
})

testthat::test_that("kept results are used for the same fingerprint only, and for an estimate with as many workers (#342)", {
  copy <- withr::local_tempdir()
  store <- fs::path(withr::local_tempdir(), "public")
  files <- c("g/A/data.csv", "_freeze/g/A/ch/execute-results/html.json", "_freeze/site_libs/lib/x.js")
  for (file in files) {
    fs::dir_create(fs::path(copy, fs::path_dir(file)))
    writeLines(file, fs::path(copy, file))
  }
  job <- data.frame(unit = "g/A", fingerprint = "f1", id = "id1")
  kept <- function(...) saros.base:::render_kept(store, "id1", ...)
  testthat::expect_null(kept("f1"))
  saros.base:::keep_results(copy, files, store, job, seconds = 3, workers = 4)
  testthat::expect_identical(kept("f1")$seconds, 3)
  testthat::expect_null(kept("f2"))
  testthat::expect_identical(kept("f1", workers = 4L)$seconds, 3)
  testthat::expect_null(kept("f1", workers = 2L))
  # The libraries, which are the same for all pages, are outside the archive.
  testthat::expect_identical(files_in(store), c("id1.rds", "id1.zip", "site_libs/lib/x.js"))

  other <- withr::local_tempdir()
  saros.base:::restore_results(list(store = store, copy = other), "id1")
  testthat::expect_identical(files_in(other), sort(files))
  testthat::expect_identical(readLines(fs::path(other, "g/A/data.csv")), "g/A/data.csv")

  # An archive that is gone, or a record that is damaged, is no result.
  fs::file_delete(fs::path(store, "id1.zip"))
  testthat::expect_null(kept("f1"))
  saros.base:::keep_results(copy, files, store, job, seconds = 3, workers = 4)
  writeLines("x", fs::path(store, "id1.rds"))
  testthat::expect_null(kept("f1"))
  # Pages without chunks leave nothing, and count as rendered.
  saros.base:::keep_results(copy, character(), store, job, seconds = 1, workers = 4)
  testthat::expect_identical(kept("f1")$seconds, 1)
  testthat::expect_false(fs::file_exists(fs::path(store, "id1.zip")))
})

testthat::test_that("a copy for groups has the pages of one group at a time, and all other files (#342)", {
  project <- withr::local_tempdir()
  # A folder with brackets, which are a pattern for some functions, and a
  # source file that is also a page.
  files <- c("index.qmd", "_ch.qmd", "g/A [1]/ch.qmd", "g/A [1]/a.csv", "g/B/ch.qmd", "g/B/b.csv", "source/s.qmd")
  for (file in files) {
    fs::dir_create(fs::path(project, fs::path_dir(file)))
    writeLines(file, fs::path(project, file))
  }
  plan <- list(
    version = "v", copy = project, site = "_site", included = "source/s.qmd",
    units = saros.base:::render_units(c("index.qmd", "g/A [1]/ch.qmd", "g/B/ch.qmd", "source/s.qmd"))
  )
  folder <- withr::local_tempdir()
  full <- saros.base:::worker_copy(plan, FALSE, fs::path(folder, "full"))
  testthat::expect_identical(files_in(full$folder), sort(files))

  copy <- saros.base:::worker_copy(plan, TRUE, fs::path(folder, "groups"))
  testthat::expect_identical(files_in(copy$folder), sort(setdiff(files, c("g/A [1]/ch.qmd", "g/B/ch.qmd"))))
  # The page that others include stays in the copy, and is not written again.
  writeLines("as it was in the copy", fs::path(copy$folder, "source/s.qmd"))
  copy$files <- saros.base:::files_state(copy$folder)
  # Quarto is replaced by a process that has ended, and that wrote a file.
  testthat::local_mocked_bindings(
    quarto_process = function(args, folder, log, ...) {
      writeLines(args, log)
      writeLines("result", fs::path(folder, "new.csv"))
      list(get_exit_status = function() 0L)
    },
    .package = "saros.base"
  )
  stay <- c("index.qmd", "_ch.qmd", "source/s.qmd")
  seen <- list()
  testthat::local_mocked_bindings(
    keep_results = function(copy, new_files, ...) seen[[length(seen) + 1L]] <<- new_files,
    .package = "saros.base"
  )
  for (row in 2:4) {
    job <- plan$units[row, ]
    one <- saros.base:::start_unit(row, job, copy, plan, fs::path(folder, "log"))
    testthat::expect_identical(readLines(one$log), c("render", ".", "--profile", "v"))
    testthat::expect_identical(readLines(fs::path(copy$folder, "source/s.qmd")), "as it was in the copy")
    testthat::expect_identical(sort(grep("qmd$", files_in(copy$folder), value = TRUE)), sort(unique(c(stay, job$files[[1]]))))
    done <- saros.base:::finish_unit(one, job, copy, plan, workers = 1)
    testthat::expect_identical(done$result$status, "rendered")
    testthat::expect_identical(sort(grep("qmd$", files_in(copy$folder), value = TRUE)), sort(stay))
    copy$files <- done$files
  }
  # Each group keeps what it wrote, not its pages, and not what others wrote.
  testthat::expect_identical(seen, list("g/A [1]/new.csv", "g/B/new.csv", "source/new.csv"))
})

testthat::test_that("options are added to a local configuration that the project has (#342)", {
  copy <- withr::local_tempdir()
  file <- fs::path(copy, "_quarto.yml.local")
  saros.base:::quarto_local_config(copy, list(execute = list(freeze = "auto")))
  testthat::expect_identical(readLines(file), c("execute:", "  freeze: auto"))
  writeLines(c("execute:", "  freeze: false", "  echo: false", "lang: nb"), file)
  saros.base:::quarto_local_config(copy, list(execute = list(freeze = "auto")))
  testthat::expect_identical(readLines(file), c("execute:", "  freeze: auto", "  echo: false", "lang: nb"))
})

testthat::test_that("the table is written elsewhere when its file is locked (#342)", {
  store <- withr::local_tempdir()
  jobs <- data.frame(
    version = "v", unit = c("g/A", "g/B"), pages = 1L, status = c("failed", NA),
    seconds = c(1.26, NA), error = c("no \"data\", {x}", ""), log = ""
  )
  saros.base:::render_log_write(jobs, store, final = TRUE)
  table <- utils::read.csv(fs::path(store, "render_log.csv"))
  testthat::expect_identical(names(table), c("version", "group", "pages", "status", "seconds", "error", "log"))
  testthat::expect_identical(table$group, "g/A")
  testthat::expect_identical(table$seconds, 1.3)
  testthat::expect_identical(table$error, "no \"data\", {x}")

  # A folder of that name cannot be written to, as a locked file cannot.
  fs::file_delete(fs::path(store, "render_log.csv"))
  fs::dir_create(fs::path(store, "render_log.csv"))
  testthat::expect_silent(saros.base:::render_log_write(jobs, store))
  testthat::expect_identical(length(fs::dir_ls(store)), 1L)
  testthat::expect_warning(file <- saros.base:::render_log_write(jobs, store, final = TRUE), "could not be written")
  testthat::expect_match(file, "render_log-[0-9-]+[.]csv$")
  testthat::expect_identical(utils::read.csv(file)$group, "g/A")
  # The error names the file that was written, and keeps the braces and quotes
  # of the messages of others as they are.
  err <- error_text(saros.base:::stop_for_failed_groups(jobs[1, ], file))
  testthat::expect_match(err, basename(file), fixed = TRUE)
  testthat::expect_match(err, "g/A (v): no \"data\", {x}", fixed = TRUE)
})

testthat::test_that("workers and sample are checked before anything is rendered (#342)", {
  project <- versions_project()
  out <- c(public = fs::path(withr::local_tempdir(), "public"))
  for (bad in list(0, 1.5, NA, "2", c(2, 3), -1, Inf)) {
    testthat::expect_match(error_text(saros.base::render_versions(project, out, workers = bad)), "`workers` must be a whole number of at least 1", fixed = TRUE)
    testthat::expect_match(error_text(saros.base::render_versions(project, out, workers = 2, sample = bad)), "`sample` must be a whole number of at least 1", fixed = TRUE)
  }
  testthat::expect_match(error_text(saros.base::render_versions(project, out, sample = 2)), "`sample` needs `workers`", fixed = TRUE)
  testthat::expect_false(fs::dir_exists(fs::path(project, "_saros_render")))
  testthat::expect_false(fs::dir_exists(out))
})

## With Quarto -----------------------------------------------------------------

# Three groups with one shared chapter. It stops for a group without a limit,
# writes and links a file, and notes in the file of RUNS_342 that it has run.
# It also prints which files the folder of the groups has.
groups_project <- function(env = parent.frame()) {
  withr::local_envvar(QUARTO_PROFILE = NA, QUARTO_PROJECT_DIR = NA, RUNS_342 = withr::local_tempfile(.local_envir = env), .local_envir = env)
  project <- withr::local_tempdir(.local_envir = env)
  put <- function(file, ...) {
    fs::dir_create(fs::path(project, fs::path_dir(file)))
    writeLines(enc2utf8(c(...)), fs::path(project, file), useBytes = TRUE)
  }
  put("_quarto.yml", "project:", "  type: website", "  render:", "    - index.qmd", "    - g/", "    - source/", "execute:", "  freeze: false", "website:", "  title: Groups", "  sidebar:", "    contents: auto")
  put("data.txt", "ONE")
  put("index.qmd", "---", "title: Home", "---", "", "```{r}", "cat('GROUPS', list.files('g', 'ch.qmd', recursive = TRUE), 'END')", "```", "", "[A](g/A/ch.qmd)")
  put("drafts/not_rendered.qmd", "---", "title: Draft", "---", "", "```{r}", "stop('a page outside the render list')", "```")
  put(
    "_ch.qmd", "```{r}",
    "group <- basename(getwd())",
    "if (!file.exists('limit.txt')) stop('no limit for ', group)",
    "file <- paste0('data-', group, '.csv')",
    "writeLines(group, file)",
    "cat(paste0(group, ' ', Sys.getenv('QUARTO_PROFILE'), '\\n'), file = Sys.getenv('RUNS_342'), append = TRUE)",
    "cat('VALUE', group, Sys.getenv('QUARTO_PROFILE'), readLines('../../data.txt'), 'LIMITS', length(list.files('..', 'limit', recursive = TRUE)), 'END')",
    "```", "", "[data](`r file`)", "", "{{< include ../../source/note.qmd >}}"
  )
  # A source file that Quarto also renders as a page, in a folder that looks
  # like one more group.
  put("source/note.qmd", "---", "title: Note", "---", "", "SHARED-NOTE")
  for (group in c("A", "B [\u00f8]", "C")) {
    put(fs::path("g", group, "ch.qmd"), "---", "title: Chapter", "---", "", "{{< include ../../_ch.qmd >}}")
    put(fs::path("g", group, "limit.txt"), "1")
  }
  list(path = project, put = put)
}

printed <- function(site, page, from = "VALUE") {
  html <- read_html(fs::path(site, page))
  regmatches(html, regexpr(paste0(from, " [^<']*END"), html))
}

# The groups whose chapter has run since the last call.
runs <- function() {
  file <- Sys.getenv("RUNS_342")
  if (!file.exists(file)) {
    return(character())
  }
  on.exit(unlink(file))
  sort(readLines(file, encoding = "UTF-8"))
}

render_log <- function(project) {
  utils::read.csv(fs::path(project, "_saros_render", "render_log.csv"), encoding = "UTF-8", colClasses = c(error = "character", log = "character"))
}

testthat::test_that("a failing group does not stop the others, and the next call renders that group only (#342)", {
  skip_unless_quarto_renders()
  project <- groups_project()
  site <- fs::path(withr::local_tempdir(), "public")
  groups <- c("g/A", "g/B [\u00f8]", "g/C")
  fs::file_delete(fs::path(project$path, "g/B [\u00f8]/limit.txt"))
  sources <- files_in(project$path)

  messages <- testthat::capture_messages(
    err <- error_text(saros.base::render_versions(project$path, c(public = site), workers = 2))
  )
  testthat::expect_match(err, "1 of 5 groups or single pages could not be rendered", fixed = TRUE)
  testthat::expect_match(err, "no limit for B [\u00f8]", fixed = TRUE)
  testthat::expect_false(fs::dir_exists(site))
  testthat::expect_identical(runs(), c("A public", "C public"))
  log <- render_log(project$path)
  # The page outside the render list is not among them.
  testthat::expect_identical(log$group, c("index.qmd", groups, "source"))
  testthat::expect_identical(log$status, c("rendered", "rendered", "failed", "rendered", "rendered"))
  testthat::expect_true(all(log$seconds > 0))
  testthat::expect_match(log$error[3], "no limit for B [\u00f8]", fixed = TRUE)
  testthat::expect_match(log$error[3], "ch.qmd", fixed = TRUE)
  testthat::expect_true(fs::file_exists(log$log[3]))
  testthat::expect_identical(log$error[-3], rep("", 4))
  # Nothing is written to the project except in the folder of the results,
  # which git ignores.
  testthat::expect_identical(grep("^_saros_render/", files_in(project$path), invert = TRUE, value = TRUE), sources)
  testthat::expect_identical(readLines(fs::path(project$path, "_saros_render/.gitignore")), "*")

  project$put("g/B [\u00f8]/limit.txt", "1")
  suppressMessages(saros.base::render_versions(project$path, c(public = site), workers = 2))
  log <- render_log(project$path)
  testthat::expect_identical(log$group, c("index.qmd", groups, "source", "(the whole site)"))
  testthat::expect_identical(log$status, c("rendered", "kept", "rendered", "kept", "kept", "rendered"))
  # The groups kept did not run again, and the last call to Quarto ran nothing.
  testthat::expect_identical(runs(), "B [\u00f8] public")
  for (group in groups) {
    testthat::expect_match(read_html(fs::path(site, group, "ch.html")), "SHARED-NOTE", fixed = TRUE)
    testthat::expect_match(printed(site, fs::path(group, "ch.html")), paste("VALUE", basename(group), "public ONE LIMITS", if (basename(group) == "B [\u00f8]") 3 else 2, "END"), fixed = TRUE)
    testthat::expect_identical(readLines(fs::path(site, group, paste0("data-", basename(group), ".csv")), encoding = "UTF-8"), basename(group))
  }
  # The index is computed where all groups are.
  testthat::expect_identical(printed(site, "index.html", "GROUPS"), "GROUPS A/ch.qmd B [\u00f8]/ch.qmd C/ch.qmd END")
  testthat::expect_match(read_html(fs::path(site, "index.html")), "href=\"./g/A/ch.html\"", fixed = TRUE)
  # The search of the site covers all pages.
  search <- read_html(fs::path(site, "search.json"))
  for (group in groups) {
    testthat::expect_match(search, paste0("\"href\": \"", group, "/ch.html\""), fixed = TRUE)
  }
  testthat::expect_false(fs::dir_exists(fs::path(site, "drafts")))
  # The results are gone once the site is complete, and the table stays.
  testthat::expect_identical(files_in(fs::path(project$path, "_saros_render")), c(".gitignore", "render_log.csv"))
})

testthat::test_that("sample estimates the time, changes no folder, and its groups are used when nothing has changed (#342)", {
  skip_unless_quarto_renders()
  project <- groups_project()
  root <- withr::local_tempdir()
  sites <- c(public = fs::path(root, "public"), internal = fs::path(root, "internal"))
  leave_out <- list(public = "g/C")

  messages <- testthat::capture_messages(
    expected <- saros.base::render_versions(project$path, sites["public"], leave_out, workers = 2, sample = 1)
  )
  testthat::expect_s3_class(expected, "difftime")
  testthat::expect_gt(as.numeric(expected, units = "secs"), 1)
  testthat::expect_match(paste(messages, collapse = ""), "A full run is expected to take about", fixed = TRUE)
  testthat::expect_match(gsub("\\s+", " ", paste(messages, collapse = "")), "for the results of 3 groups", fixed = TRUE)
  testthat::expect_false(any(fs::dir_exists(sites)))
  log <- render_log(project$path)
  testthat::expect_identical(log$group, c("index.qmd", "g/A"))
  # Timing the pages of the site ran nothing.
  testthat::expect_identical(runs(), "A public")
  # With another number of workers, the time of a group is another.
  suppressMessages(saros.base::render_versions(project$path, sites["public"], leave_out, workers = 3, sample = 1))
  testthat::expect_identical(render_log(project$path)$status, c("rendered", "rendered"))
  testthat::expect_identical(runs(), "A public")

  suppressMessages(saros.base::render_versions(project$path, sites, leave_out, workers = 3))
  log <- render_log(project$path)
  # Each version has its own results, and its own groups.
  testthat::expect_identical(log$status[log$version == "public"], c("kept", "kept", "rendered", "rendered", "rendered"))
  testthat::expect_identical(log$status[log$version == "internal"], rep("rendered", 6))
  testthat::expect_identical(runs(), sort(c("B [\u00f8] public", paste(c("A", "B [\u00f8]", "C"), "internal"))))
  testthat::expect_match(printed(sites["public"], "g/A/ch.html"), "VALUE A public ONE", fixed = TRUE)
  testthat::expect_match(printed(sites["internal"], "g/A/ch.html"), "VALUE A internal ONE", fixed = TRUE)
  testthat::expect_false(fs::dir_exists(fs::path(sites["public"], "g", "C")))
  testthat::expect_true(fs::dir_exists(fs::path(sites["internal"], "g", "C")))

  # Results of data that has changed since are not used.
  suppressMessages(saros.base::render_versions(project$path, sites["public"], leave_out, workers = 2, sample = 1))
  project$put("data.txt", "TWO")
  suppressMessages(saros.base::render_versions(project$path, sites["public"], leave_out, workers = 2))
  testthat::expect_identical(render_log(project$path)$status, rep("rendered", 5))
  testthat::expect_identical(runs(), sort(c("A public", "A public", "B [\u00f8] public")))
  testthat::expect_match(printed(sites["public"], "g/A/ch.html"), "VALUE A public TWO", fixed = TRUE)
})

testthat::test_that("a project that Quarto cannot read stops with the words of Quarto (#342)", {
  skip_unless_quarto_renders()
  project <- groups_project()
  project$put("_quarto-public.yml", "website:", "  sidebar: [")
  site <- fs::path(withr::local_tempdir(), "public")
  err <- error_text(suppressMessages(saros.base::render_versions(project$path, c(public = site), workers = 2)))
  testthat::expect_match(err, "could not (be read|list the pages)")
  testthat::expect_false(fs::dir_exists(site))
})
