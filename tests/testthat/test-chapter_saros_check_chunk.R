# The chunk that stops a chapter with an install hint when the installed saros
# is too old for it (GH #308).
#
# Since #280 the tables of the mesos templates (variants 2, 3 and 4) call
# `saros::n_range(crowd = )`. A saros without that argument stopped such a
# chapter with `unused argument (crowd = ...)`, which says neither that saros
# is too old nor what to install.
#
# Neither package lists the other in DESCRIPTION, so saros need not be
# installed where these tests run. What the check does is therefore tested on
# the code of the chunk, with stand-ins for the two things it asks saros
# about. That the real thing runs is covered by the render tests of the mesos
# chapters, which now open with this chunk.

names_a_crowd <- function(...) saros.base:::calls_n_range_with_crowd(...)
check_chunk <- function(...) saros.base:::chapter_saros_check_chunk(...)

with_crowd <- "saros::n_range(data = data_1_Ch1, dep = c(b_1), crowd = 'target')"
without_crowd <- "saros::n_range(data = data_1_Ch1, dep = c(b_1))"

draft_one_chapter <- function(path, variant, dep = "b_1", ...) {
  chapter_structure <- suppressMessages(suppressWarnings(
    saros.base::refine_chapter_overview(
      chapter_overview = data.frame(chapter = "Ch1", dep = dep),
      data = saros.base::ex_survey,
      label_separator = " - ",
      progress = FALSE,
      chunk_templates = saros.base::get_chunk_template_defaults(variant)
    )
  ))
  suppressMessages(suppressWarnings(saros.base::draft_report(
    data = saros.base::ex_survey,
    chapter_structure = chapter_structure,
    path = path,
    ...
  )))
  readLines(fs::path(path, "1_Ch1.qmd"), warn = FALSE)
}

# The R code of the check chunk of a drafted chapter, without its fences and
# chunk options. NULL when the chapter has no such chunk.
check_code <- function(lines) {
  label <- grep("#| label: 'Check of saros for ", lines, fixed = TRUE)
  if (length(label) == 0L) {
    return(NULL)
  }
  closes <- which(lines == "```")
  body <- lines[seq(label[1] + 1L, min(closes[closes > label[1]]) - 1L)]
  body[!startsWith(body, "#|")]
}

# Runs the code of the check with stand-ins for saros: `n_range` is what
# `saros::n_range` gives, saros exports the names in `exports`, and
# `packageVersion("saros")` gives `version`.
#
# With `installed = FALSE` saros is not there at all: `requireNamespace()`
# says so, and everything else that asks for it stops the way R does.
run_check <- function(code, n_range, exports = c("n_range", "hidden_note"), installed = TRUE,
                      version = "1.6.2") {
  no_saros <- function() stop("there is no package called 'saros'", call. = FALSE)
  env <- new.env(parent = baseenv())
  env$requireNamespace <- function(package, ...) {
    if (identical(package, "saros")) installed else base::requireNamespace(package, ...)
  }
  env$`::` <- function(pkg, name) {
    pkg <- as.character(substitute(pkg))
    name <- as.character(substitute(name))
    if (identical(pkg, "saros")) {
      if (!installed) no_saros()
      if (identical(name, "n_range")) {
        return(n_range)
      }
    }
    if (identical(pkg, "utils") && identical(name, "packageVersion")) {
      return(function(pkg) if (installed) package_version(version) else no_saros())
    }
    getExportedValue(pkg, name)
  }
  env$getNamespaceExports <- function(ns) {
    if (!identical(ns, "saros")) {
      return(base::getNamespaceExports(ns))
    }
    if (!installed) no_saros()
    exports
  }
  eval(parse(text = code), envir = env)
}

################################################################################

testthat::test_that("a call of n_range() that names a crowd is found", {
  testthat::expect_true(names_a_crowd(with_crowd))
  testthat::expect_true(names_a_crowd("n_range(data = d, dep = c(b_1), crowd='others')"))
  # Over several lines, with a call among its arguments, and as one of several
  # pieces of text.
  testthat::expect_true(names_a_crowd(c(
    "tbl <- gt::gt(tbl)",
    "nrange <- saros::n_range(data = d,\n\tdep = c(b_1, b_2),\n\tmesos_group = params$mesos_group,\n\tcrowd = crowd_of[[.x]])"
  )))
})

testthat::test_that("a crowd that belongs to another call does not count", {
  testthat::expect_false(names_a_crowd(without_crowd))
  # The crowd of makeme() is not the crowd of n_range(), whichever comes first.
  testthat::expect_false(names_a_crowd(paste0(
    "tbl <- saros::makeme(data = d, dep = c(b_1), crowd = c('target', 'others'))\n",
    without_crowd, "\n",
    "plot <- saros::makeme(data = d, dep = c(b_1), crowd = 'target')"
  )))
  # Other functions whose names hold `n_range`.
  testthat::expect_false(names_a_crowd("saros::n_range2(plot, crowd = 'target')"))
  testthat::expect_false(names_a_crowd("my_n_range(data = d, crowd = 'target')"))
  # Nothing to scan.
  testthat::expect_false(names_a_crowd(NULL))
  testthat::expect_false(names_a_crowd(character()))
  testthat::expect_false(names_a_crowd(NA_character_))
})

testthat::test_that("the chunk is written only for contents that need it", {
  testthat::expect_null(check_chunk("1_Ch1", chapter_contents = without_crowd))
  testthat::expect_null(check_chunk("1_Ch1", chapter_contents = NULL))

  out <- check_chunk("1_Ch1", chapter_contents = with_crowd)
  testthat::expect_type(out, "character")
  testthat::expect_length(out, 1L)
  testthat::expect_match(out, "#| label: 'Check of saros for 1_Ch1'", fixed = TRUE)
  testthat::expect_match(out, "#| include: false", fixed = TRUE)
  # It asks for the argument, not for a version number: 1.6.3 is carried by
  # builds of saros with the argument and by older ones without it.
  testthat::expect_match(out, "formals(saros::n_range)", fixed = TRUE)
  testthat::expect_no_match(out, "packageVersion(\"saros\") [<>=]")
})

testthat::test_that("the mesos variants get the check, and the others do not", {
  variants <- sort(as.integer(sub(
    "^default_chunk_templates_", "",
    grep("^default_chunk_templates_", names(saros.base:::.saros.env), value = TRUE)
  )))
  testthat::expect_identical(variants, 1:7)
  # Variants 6 and 7 count no N with n_range(), and are tested below
  variants <- 1:5

  has_check <- vapply(variants, function(variant) {
    path <- withr::local_tempdir()
    chapter <- draft_one_chapter(path, variant)
    # Positive control: every variant counts N with n_range() for this
    # variable, so the two groups differ in the crowd alone.
    testthat::expect_true(
      any(grepl("saros::n_range(", chapter, fixed = TRUE)),
      label = paste0("variant ", variant, " calls saros::n_range()")
    )
    !is.null(check_code(chapter))
  }, logical(1))
  testthat::expect_identical(variants[has_check], 2:4)
})

testthat::test_that("the check is the first chunk of the chapter", {
  path <- withr::local_tempdir()
  chapter <- draft_one_chapter(path, variant = 2)
  check <- grep("#| label: 'Check of saros for ", chapter, fixed = TRUE)
  testthat::expect_length(check, 1L)
  testthat::expect_identical(chapter[check - 1L], "```{r}")
  testthat::expect_identical(min(grep("^```[{]r", chapter)), check - 1L)
  # Ahead of the chunk that attaches saros, so that a missing saros meets the
  # hint and not the error of `library(saros)`. Positive control: that chunk
  # is there. The line is matched whole, since the templates of variant 2
  # also hold `library(saros)` inside the code they hand to knit_child().
  attaches <- which(chapter == "library(saros)")
  testthat::expect_length(attaches, 1L)
  testthat::expect_lt(check, attaches)
  first_use <- grep("saros::(makeme|n_range)\\(", chapter)
  testthat::expect_gt(length(first_use), 0L)
  testthat::expect_lt(check, min(first_use))
})

testthat::test_that("a mesos chapter that counts no N for a crowd is checked for hidden_note() alone (#339)", {
  # A numeric variable in variant 2 has a plot and no table. Before #339 such
  # a chapter got no check; now its plot writes the note of hidden_note().
  path <- withr::local_tempdir()
  chapter <- draft_one_chapter(path, variant = 2, dep = "c_1")
  testthat::expect_true(any(grepl("saros::makeme(", chapter, fixed = TRUE)))
  testthat::expect_false(names_a_crowd(paste(chapter, collapse = "\n")))
  testthat::expect_true(saros.base:::calls_hidden_note(chapter))
  code <- check_code(chapter)
  testthat::expect_false(is.null(code))
  testthat::expect_false(any(grepl("n_range", code, fixed = TRUE)))

  err <- testthat::expect_error(run_check(code, n_range = NULL, exports = "makeme", version = "1.6.3"))
  said <- conditionMessage(err)
  testthat::expect_match(said, "needs a saros that has `hidden_note()`.", fixed = TRUE)
  testthat::expect_match(said, "(1.6.3) does not have it.", fixed = TRUE)
  testthat::expect_no_error(run_check(code, n_range = NULL, exports = c("makeme", "hidden_note")))
})

testthat::test_that("a call of hidden_note() is found, and its setting is not (#339)", {
  calls_note <- function(...) saros.base:::calls_hidden_note(...)
  testthat::expect_true(calls_note("note_hidden <- saros::hidden_note(plots)"))
  testthat::expect_true(calls_note(c("x <- 1", "hidden_note (tbl, crowd = 'target')")))
  # The text of the note is a setting of the same name.
  testthat::expect_false(calls_note("saros::global_settings_get(fn_name = 'makeme')$translations$hidden_note"))
  testthat::expect_false(calls_note("my_hidden_note(x)"))
  testthat::expect_false(calls_note("x$hidden_note(y)"))
  testthat::expect_false(calls_note(NULL))
  testthat::expect_false(calls_note(NA_character_))
})

testthat::test_that("the check stops when saros has n_range(crowd = ) but no hidden_note() (#339)", {
  # saros 1.6.3 counts N for a crowd, and has no hidden_note(), which the
  # mesos templates call since #339.
  path <- withr::local_tempdir()
  code <- check_code(draft_one_chapter(path, variant = 2))
  testthat::expect_false(is.null(code))
  with_crowd_fn <- function(data, dep, indep = NULL, mesos_var = NULL, mesos_group = NULL, crowd = NULL, ...) NULL

  err <- testthat::expect_error(run_check(code, n_range = with_crowd_fn, exports = "n_range", version = "1.6.3"))
  said <- conditionMessage(err)
  testthat::expect_match(said, "needs a saros that has `n_range(crowd = )` and `hidden_note()`.", fixed = TRUE)
  testthat::expect_match(said, "(1.6.3) does not have both.", fixed = TRUE)
  testthat::expect_match(said, "pak::pak(\"NIFU-NO/saros\")", fixed = TRUE)
  testthat::expect_match(said, "pak::pak(\"NIFU-NO/saros.base@v1\")", fixed = TRUE)

  # Positive control: with both, the same code is silent.
  testthat::expect_no_error(run_check(code, n_range = with_crowd_fn, exports = c("n_range", "hidden_note")))
})

testthat::test_that("switching off the other opening chunks leaves the check", {
  path <- withr::local_tempdir()
  chapter <- draft_one_chapter(
    path,
    variant = 2,
    chapter_setup_packages = NULL,
    chapter_setup_parameters = FALSE
  )
  testthat::expect_false(any(grepl("#| label: 'Setup for ", chapter, fixed = TRUE)))
  testthat::expect_false(any(grepl("#| label: 'Parameters for ", chapter, fixed = TRUE)))
  testthat::expect_false(is.null(check_code(chapter)))
})

testthat::test_that("the check stops with an install hint when n_range() takes no crowd", {
  path <- withr::local_tempdir()
  code <- check_code(draft_one_chapter(path, variant = 2))
  testthat::expect_false(is.null(code))

  err <- testthat::expect_error(
    run_check(code, n_range = function(data, dep, indep = NULL, mesos_var = NULL, mesos_group = NULL, ...) NULL)
  )
  said <- conditionMessage(err)
  testthat::expect_match(said, "n_range(crowd = )", fixed = TRUE)
  # The version that is installed, and both ways out.
  testthat::expect_match(said, "(1.6.2)", fixed = TRUE)
  testthat::expect_match(said, "pak::pak(\"NIFU-NO/saros\")", fixed = TRUE)
  testthat::expect_match(said, "pak::pak(\"NIFU-NO/saros.base@v1\")", fixed = TRUE)

  # A saros so old that it has no n_range() gets the same message, not an
  # error about a missing export.
  err <- testthat::expect_error(
    run_check(code, n_range = NULL, exports = "makeme")
  )
  testthat::expect_match(conditionMessage(err), "n_range(crowd = )", fixed = TRUE)
})

testthat::test_that("the check gives the same hint when saros is not installed", {
  # R's own "there is no package called 'saros'" leads to install.packages(),
  # which gives saros 1.6.2 from CRAN, which this chapter then refuses.
  path <- withr::local_tempdir()
  code <- check_code(draft_one_chapter(path, variant = 2))
  testthat::expect_false(is.null(code))

  err <- testthat::expect_error(
    run_check(code, n_range = NULL, installed = FALSE)
  )
  said <- conditionMessage(err)
  testthat::expect_no_match(said, "there is no package called", fixed = TRUE)
  testthat::expect_match(said, "saros is not installed", fixed = TRUE)
  testthat::expect_match(said, "n_range(crowd = )", fixed = TRUE)
  testthat::expect_match(said, "pak::pak(\"NIFU-NO/saros\")", fixed = TRUE)
  testthat::expect_match(said, "pak::pak(\"NIFU-NO/saros.base@v1\")", fixed = TRUE)
})

testthat::test_that("the check is silent when n_range() takes a crowd", {
  path <- withr::local_tempdir()
  code <- check_code(draft_one_chapter(path, variant = 2))
  testthat::expect_false(is.null(code))
  testthat::expect_no_error(
    run_check(code, n_range = function(data, dep, indep = NULL, mesos_var = NULL, mesos_group = NULL, crowd = NULL, ...) NULL)
  )
})
