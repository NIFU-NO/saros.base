# Regression tests for GH #232.
#
# Both arguments were documented, present in the signature, and never read.

################################################################################
testthat::test_that("create_r_files() honours r_add_file_scope", {
  source_csv <- withr::local_tempfile(fileext = ".csv")
  utils::write.csv2(
    data.frame(
      folder_name = "01_folder",
      file_name = "01_script",
      file_scope = "SCOPE TEXT",
      folder_scope = "FOLDER SCOPE",
      optional = 1L
    ),
    file = source_csv,
    row.names = FALSE
  )

  with_scope <- withr::local_tempdir()
  saros.base::create_r_files(
    r_files_out_path = with_scope,
    r_files_source_path = source_csv,
    r_add_file_scope = TRUE
  )

  without_scope <- withr::local_tempdir()
  saros.base::create_r_files(
    r_files_out_path = without_scope,
    r_files_source_path = source_csv,
    r_add_file_scope = FALSE
  )

  written <- fs::path(with_scope, "01_folder", "01_script.R")
  omitted <- fs::path(without_scope, "01_folder", "01_script.R")

  # The placeholder file is created either way ...
  testthat::expect_true(fs::file_exists(written))
  testthat::expect_true(fs::file_exists(omitted))

  # ... but only the flagged one carries the scope text.
  testthat::expect_match(
    paste(readLines(written, warn = FALSE), collapse = "\n"),
    "SCOPE TEXT",
    fixed = TRUE
  )
  testthat::expect_false(
    grepl("SCOPE TEXT", paste(readLines(omitted, warn = FALSE), collapse = "\n"), fixed = TRUE)
  )
})

################################################################################
# A password store holding these users.
local_password_store <- function(usernames) {
  saros.base:::password_store_memory(usernames, paste0("secret", seq_along(usernames)))
}

testthat::test_that("create_email_credentials() warns about credentialled users with no email", {
  # "ada" has a password but no email address, so would silently receive nothing.
  password_store <- local_password_store(c("ada", "grace"))
  emails <- data.frame(username = "grace", email = "grace@example.net")

  testthat::expect_warning(
    saros.base::create_email_credentials(
      email_data_frame = emails,
      password_store = password_store
    ),
    regexp = "ada"
  )
})

testthat::test_that("create_email_credentials() honours ignore_missing_emails", {
  password_store <- local_password_store(c("ada", "grace"))
  emails <- data.frame(username = "grace", email = "grace@example.net")

  testthat::expect_no_warning(
    saros.base::create_email_credentials(
      email_data_frame = emails,
      password_store = password_store,
      ignore_missing_emails = TRUE
    )
  )
})

testthat::test_that("create_email_credentials() is silent when every account has an email", {
  password_store <- local_password_store(c("ada", "grace"))
  emails <- data.frame(
    username = c("ada", "grace"),
    email = c("ada@example.net", "grace@example.net")
  )

  testthat::expect_no_warning(
    saros.base::create_email_credentials(
      email_data_frame = emails,
      password_store = password_store
    )
  )
})

testthat::test_that("create_email_credentials() still warns in the original direction", {
  # Pre-existing behaviour: an email row with no matching password entry.
  password_store <- local_password_store("grace")
  emails <- data.frame(
    username = c("grace", "hopper"),
    email = c("grace@example.net", "hopper@example.net")
  )

  testthat::expect_warning(
    saros.base::create_email_credentials(
      email_data_frame = emails,
      password_store = password_store
    ),
    regexp = "hopper"
  )
})

################################################################################
# Regression tests for GH #245.
#
# `draft_report(log_file=)` was documented, declared as a formal and validated,
# but never read. It was not always dead: c73000f ("Remove timing in
# draft_report as it takes short time now") deleted the run-time entry it used
# to write and left the argument behind.
#
# Separately, both functions documented a default of `"_log.txt"` while the
# actual default was -- and deliberately remains -- `NULL`.

# The smallest overview that still refines into a usable chapter_structure.
# `ex_survey` has 32 columns and this uses one, so the unused list is long.
local_one_chapter_structure <- function() {
  suppressMessages(
    saros.base::refine_chapter_overview(
      chapter_overview = data.frame(
        chapter = "Bakgrunn", dep = "x1_sex", indep = ""
      ),
      data = saros.base::ex_survey
    )
  )
}

testthat::test_that("draft_report(log_file=) writes the log file it documents", {
  log_file <- withr::local_tempfile(fileext = ".txt")

  suppressMessages(
    saros.base::draft_report(
      chapter_structure = local_one_chapter_structure(),
      data = saros.base::ex_survey,
      path = withr::local_tempdir(),
      log_file = log_file
    )
  )

  testthat::expect_true(file.exists(log_file))

  content <- paste(readLines(log_file, warn = FALSE), collapse = "\n")
  testthat::expect_match(content, "Not using the following variables", fixed = TRUE)
  # In `data`, absent from this chapter_structure.
  testthat::expect_match(content, "open_comments", fixed = TRUE)
  # The one variable the report actually uses, so it must not be listed.
  testthat::expect_false(grepl("x1_sex", content, fixed = TRUE))
})

testthat::test_that("draft_report(log_file=) counts auxiliary_variables as used", {
  # `log_unused_variables()` has always had an `auxiliary_variables` parameter
  # that no caller ever supplied. `refine_chapter_overview()` has no such
  # argument and so cannot supply it; `draft_report()` is the only function
  # that can, which is what makes its list the accurate one.
  chapter_structure <- local_one_chapter_structure()

  without_aux <- withr::local_tempfile(fileext = ".txt")
  suppressMessages(
    saros.base::draft_report(
      chapter_structure = chapter_structure,
      data = saros.base::ex_survey,
      path = withr::local_tempdir(),
      log_file = without_aux
    )
  )

  with_aux <- withr::local_tempfile(fileext = ".txt")
  suppressMessages(
    saros.base::draft_report(
      chapter_structure = chapter_structure,
      data = saros.base::ex_survey,
      path = withr::local_tempdir(),
      auxiliary_variables = "open_comments",
      log_file = with_aux
    )
  )

  testthat::expect_match(
    paste(readLines(without_aux, warn = FALSE), collapse = "\n"),
    "open_comments",
    fixed = TRUE
  )
  testthat::expect_false(
    grepl(
      "open_comments",
      paste(readLines(with_aux, warn = FALSE), collapse = "\n"),
      fixed = TRUE
    )
  )
})

testthat::test_that("draft_report(log_file=) writes nothing when every column is used", {
  # Raised in review of #245: `log_unused_variables()` only appends inside
  # `if (length(not_used_vars) > 0)`, so a `log_file` that is set but never
  # written to leaves no file behind. Verified end to end here rather than
  # only at the helper, and stated in the @param block, so that an absent log
  # is not mistaken for a logging failure.
  chapter_structure <- local_one_chapter_structure()

  log_file <- withr::local_tempfile(fileext = ".txt")
  suppressMessages(
    saros.base::draft_report(
      chapter_structure = chapter_structure,
      # Trimmed to the single column the chapter_structure uses.
      data = saros.base::ex_survey[, "x1_sex", drop = FALSE],
      path = withr::local_tempdir(),
      log_file = log_file
    )
  )

  testthat::expect_false(file.exists(log_file))
})

testthat::test_that("an empty-string log_file is rejected rather than sent to stdout", {
  # Raised in review of #245. `cat(file = "")` writes to stdout rather than to
  # a file, and the package's `is_string()` is `is.character(x) && length(x) ==
  # 1`, so `""` passed validation and the log was printed to the console with
  # no file created anywhere. Pre-existing and identical in both functions, so
  # both validators are fixed.
  #
  # The two report it differently, which is pre-existing and deliberate here:
  # `draft_report()` validates through `create_arg_validator_with_default()`
  # and so warns and falls back to the default, whereas
  # `refine_chapter_overview()` uses `create_arg_validator()` and aborts. Each
  # is pinned to its own function's established pattern rather than being
  # forced to agree.
  chapter_structure <- local_one_chapter_structure()

  testthat::expect_warning(
    suppressMessages(
      saros.base::draft_report(
        chapter_structure = chapter_structure,
        data = saros.base::ex_survey,
        path = withr::local_tempdir(),
        log_file = ""
      )
    ),
    regexp = "log_file"
  )

  testthat::expect_error(
    suppressMessages(
      saros.base::refine_chapter_overview(
        chapter_overview = data.frame(
          chapter = "Bakgrunn", dep = "x1_sex", indep = ""
        ),
        data = saros.base::ex_survey,
        log_file = ""
      )
    ),
    regexp = "log_file"
  )
})

testthat::test_that("draft_report(log_file = NULL) writes no log at all", {
  # Pins the decision that logging stays off by default, and in particular that
  # the `"_log.txt"` the docs used to claim is never written into the working
  # directory. NB: this also passed against the pre-fix code, where the
  # argument was inert -- it guards the decision, not the defect.
  out_path <- withr::local_tempdir()
  working_dir <- withr::local_tempdir()

  withr::with_dir(working_dir, {
    suppressMessages(
      saros.base::draft_report(
        chapter_structure = local_one_chapter_structure(),
        data = saros.base::ex_survey,
        path = out_path
      )
    )
  })

  testthat::expect_false(file.exists(file.path(working_dir, "_log.txt")))
  testthat::expect_equal(list.files(working_dir, all.files = TRUE, no.. = TRUE), character(0))
})

# Pull the `*default:*` value out of the roxygen @param block for `param`.
roxygen_documented_default <- function(path, param) {
  src <- readLines(path, warn = FALSE)

  start <- grep(paste0("^\\s*#'\\s*@param\\s+", param, "\\s"), src)
  if (length(start) != 1L) {
    return(paste0("<", length(start), " @param blocks for ", param, ">"))
  }

  section <- src[(start + 1L):length(src)]
  next_tag <- grep("^\\s*#'\\s*@", section)
  if (length(next_tag) > 0L) section <- section[seq_len(next_tag[1] - 1L)]

  hit <- regmatches(section, regexec("\\*default:\\*\\s*`([^`]*)`", section))
  hit <- Filter(function(x) length(x) == 2L, hit)
  if (length(hit) != 1L) {
    return(paste0("<", length(hit), " documented defaults for ", param, ">"))
  }
  hit[[1]][2]
}

testthat::test_that("the documented default for log_file matches the formal", {
  # The doc/formal drift this pins has appeared three times (#232, #245, #251).
  # The general sweep this comment used to defer is now
  # `tests/testthat/test-documented_defaults.R`, which checks every documented
  # argument in `man/` and so subsumes this test. Kept anyway: it reads the
  # roxygen in `R/` directly rather than the generated `man/`, so it still
  # holds if the two ever drift, and it names the specific argument whose
  # history motivated it.
  testthat::skip_on_cran()

  r_dir <- testthat::test_path("..", "..", "R")
  # An *installed* package also has an R/ directory, but it holds the .rdb
  # rather than sources, so scanning it would pass vacuously.
  testthat::skip_if(
    length(list.files(r_dir, pattern = "[.][Rr]$")) == 0,
    "no R/ sources available (running against an installed package)"
  )

  specs <- list(
    draft_report.R = saros.base::draft_report,
    refine_chapter_overview.R = saros.base::refine_chapter_overview
  )

  documented <- vapply(
    names(specs),
    function(file) roxygen_documented_default(file.path(r_dir, file), "log_file"),
    character(1)
  )
  actual <- vapply(
    specs,
    function(fn) paste(deparse(formals(fn)$log_file), collapse = ""),
    character(1)
  )

  testthat::expect_equal(documented, actual)
})

# Two more arguments that were declared but did not work (#264, #265).
#
# Same family as #232 and the `log_file` tests above: present in a signature,
# documented, validated, and unreachable. Four instances now, which is why the
# handoff notes suggest a systematic sweep rather than continued one-at-a-time
# discovery.

drafted <- function(path, ...) {
  chapter_structure <- suppressMessages(suppressWarnings(
    saros.base::refine_chapter_overview(
      chapter_overview = data.frame(chapter = "Ch1", dep = "a_1", indep = ""),
      data = saros.base::ex_survey,
      label_separator = " - ",
      progress = FALSE
    )
  ))
  suppressMessages(suppressWarnings(saros.base::draft_report(
    data = saros.base::ex_survey,
    chapter_structure = chapter_structure,
    path = path,
    ...
  )))
}

# The front matter of a generated file, and the name of its format: a string, or
# the name of the one entry when the format has options, as "html" has.
yaml_front_matter <- function(path, file) {
  lines <- readLines(fs::path(path, file), warn = FALSE)
  fences <- which(lines == "---")
  yaml::yaml.load(lines[seq(fences[1] + 1, fences[2] - 1)])
}
yaml_format <- function(path, file) {
  format <- yaml_front_matter(path, file)$format
  if (is.list(format)) names(format) else format
}

################################################################################

testthat::test_that("draft_report(format=) reaches every generated file", {
  # `process_yaml()` has always had a `format` argument, and neither of its two
  # call sites ever passed it -- so every generated file said `format: html`
  # with no way to change it short of hand-writing a whole YAML file (#264).
  path <- withr::local_tempdir()
  drafted(path, title = "My Report", format = "pdf")

  testthat::expect_identical(yaml_format(path, "1_Ch1.qmd"), "pdf")
  testthat::expect_identical(yaml_format(path, "index.qmd"), "pdf")
  testthat::expect_identical(yaml_format(path, "report.qmd"), "pdf")
})

testthat::test_that("the format default is unchanged", {
  # The point of the default is that no existing caller's output moves.
  path <- withr::local_tempdir()
  drafted(path, title = "My Report")

  testthat::expect_identical(yaml_format(path, "1_Ch1.qmd"), "html")
  testthat::expect_identical(yaml_format(path, "index.qmd"), "html")
})

testthat::test_that("every generated file has 96 dpi for HTML and 800 for other formats (#408)", {
  html <- withr::local_tempdir()
  drafted(html, title = "My Report")
  pdf <- withr::local_tempdir()
  drafted(pdf, title = "My Report", format = "pdf")

  for (file in c("1_Ch1.qmd", "index.qmd", "report.qmd")) {
    front <- yaml_front_matter(html, file)
    testthat::expect_equal(front$format, list(html = list(`fig-dpi` = 96)), info = file)
    testthat::expect_equal(front$`fig-dpi`, 800, info = file)

    front <- yaml_front_matter(pdf, file)
    testthat::expect_identical(front$format, "pdf", info = file)
    testthat::expect_equal(front$`fig-dpi`, 800, info = file)
  }
})

testthat::test_that("a supplied yaml_file still wins over format", {
  # `process_yaml()` takes the whole front matter from `yaml_file` when given
  # one, and that stays the higher-precedence route rather than being merged
  # with or overridden by the argument.
  yaml_file <- withr::local_tempfile(fileext = ".yaml")
  writeLines(c("format: docx", "toc: true"), yaml_file)

  path <- withr::local_tempdir()
  drafted(path, title = "My Report", format = "pdf", chapter_yaml_file = yaml_file)

  testthat::expect_identical(yaml_format(path, "1_Ch1.qmd"), "docx")
})

testthat::test_that("an invalid format is rejected", {
  path <- withr::local_tempdir()
  testthat::expect_warning(
    suppressMessages(saros.base::draft_report(
      data = saros.base::ex_survey,
      chapter_structure = suppressMessages(suppressWarnings(
        saros.base::refine_chapter_overview(
          chapter_overview = data.frame(chapter = "Ch1", dep = "a_1", indep = ""),
          data = saros.base::ex_survey, label_separator = " - ", progress = FALSE
        )
      )),
      path = path,
      format = 42
    )),
    regexp = "format"
  )
})

################################################################################

testthat::test_that("draft_report(report_filename = NULL) writes a title-named report", {
  # Documented ("If NULL, will generate a filename based on the report title,
  # prefixed with '0_'") and accepted by the validator, but the run aborted
  # before writing anything: `stri_replace_first_regex(NULL, ...)` returns
  # `character(0)`, and `check_string(null.ok = TRUE)` rejects an empty
  # character vector as distinct from NULL (#265).
  path <- withr::local_tempdir()
  testthat::expect_no_error(drafted(path, title = "My Report", report_filename = NULL))

  written <- basename(fs::dir_ls(path, glob = "*.qmd"))
  testthat::expect_true(any(grepl("^0_", written)))
  testthat::expect_false(any(written == "report.qmd"))
})

testthat::test_that("report_filename = NULL still lets the index link to the report", {
  # The reason the fix takes the name from the file gen_qmd_file() actually
  # wrote rather than merely keeping NULL as NULL: the index's link target has
  # to be the title-derived name, which the argument does not carry.
  yaml_file <- withr::local_tempfile(fileext = ".yaml")
  writeLines(c("format:", "  html: default"), yaml_file)

  path <- withr::local_tempdir()
  drafted(
    path,
    title = "My Report", report_filename = NULL,
    report_yaml_file = yaml_file
  )

  index <- readLines(fs::path(path, "index.qmd"), warn = FALSE)
  report <- grep("^0_", basename(fs::dir_ls(path, glob = "*.qmd")), value = TRUE)
  testthat::expect_length(report, 1L)
  # The link names the file that exists, not a fabricated one.
  testthat::expect_false(any(grepl("](.qmd", index, fixed = TRUE)))
})

testthat::test_that("a string report_filename is unaffected", {
  path <- withr::local_tempdir()
  drafted(path, title = "My Report", report_filename = "report")

  written <- basename(fs::dir_ls(path, glob = "*.qmd"))
  testthat::expect_true(any(written == "report.qmd"))
  testthat::expect_false(any(grepl("^0_", written)))
})
