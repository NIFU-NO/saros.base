testthat::test_that("remove_from_chapter_overview_if_no_type_match", {
  df1 <-
    data.frame(
      a = 1:3,
      .variable_type_dep = c("fct", "fct", NA),
      .variable_type_indep = c("fct", "fct", NA),
      .template_variable_type_dep = c("fct;ord;int", "int;num", "int;num"),
      .template_variable_type_indep = c("fct;ord;int", "int;num", "int;num")
    )
  df1 <- dplyr::group_by(df1, .data[["a"]])
  df2 <-
    df1 |>
    saros.base:::remove_from_chapter_structure_if_no_type_match()
  testthat::expect_equal(ncol(df2), expected = ncol(df1) + 4)
  testthat::expect_equal(nrow(df2), expected = 2)
  testthat::expect_equal(dplyr::group_vars(df2), expected = "a")
})

testthat::test_that("remove_from_chapter_structure_if_no_type_match logs to file", {
  df1 <-
    data.frame(
      .variable_name_dep = c("var1", "var2", "var3"),
      .variable_name_indep = c("indep1", "indep2", NA),
      .variable_type_dep = c("fct", "chr", "int"),
      .variable_type_indep = c("fct", "int", NA),
      .template_variable_type_dep = c("fct;ord;int", "int;num", "int;num"),
      .template_variable_type_indep = c("fct;ord;int", "int;num", "int;num")
    )

  log_file <- tempfile(fileext = ".txt")
  on.exit(unlink(log_file))

  result <- saros.base:::remove_from_chapter_structure_if_no_type_match(
    chapter_structure = df1,
    log_file = log_file
  )

  # Should have removed var2 due to type mismatch (chr vs int/num)
  testthat::expect_true(file.exists(log_file))
  log_content <- readLines(log_file)
  testthat::expect_true(any(grepl("no type match", log_content)))
  testthat::expect_true(any(grepl("var2", log_content)))
  testthat::expect_true(any(grepl("chr", log_content)))
})

################################################################################

# Regression tests for GH #309.
#
# The type lists of the templates are split into one column per type, and a
# list shorter than the longest of the set is padded with NA. An entry without
# an independent variable has NA as the type of that variable, and
# `NA %in% c("fct", NA)` is TRUE. So such an entry was given every template
# whose list of independent types was shorter than the longest: a template
# written for two variables.
#
# It takes a set whose lists differ in length. In the five default sets every
# list is either NA or `fct;ord`, so no fixture padded anything.

# The templates of the issue: one for a variable alone, and two for a variable
# by another, with lists of independent types of different lengths.
templates_309 <- function(names = c("uni", "bi_fct_ord", "bi_fct")) {
  all <- data.frame(
    .template_name = c("uni", "bi_fct_ord", "bi_fct"),
    .template = c(
      "uni {.variable_name_dep}", "bi2 {.variable_name_dep}", "bi1 {.variable_name_dep}"
    ),
    .template_variable_type_dep = "fct;ord",
    .template_variable_type_indep = c(NA, "fct;ord", "fct")
  )
  all[all$.template_name %in% names, ]
}

# The templates each entry of the chapter is given, as "dep by indep: names".
templates_given <- function(chapter_overview, chunk_templates) {
  chapter_structure <- suppressMessages(suppressWarnings(
    saros.base::refine_chapter_overview(
      chapter_overview = chapter_overview,
      data = saros.base::ex_survey,
      label_separator = " - ",
      progress = FALSE,
      chunk_templates = chunk_templates
    )
  ))
  out <- as.data.frame(chapter_structure)
  out <- out[!is.na(out$.variable_name_dep), ]
  entry <- paste0(out$.variable_name_dep, " by ", out$.variable_name_indep)
  lapply(split(as.character(out$.template_name), entry), function(x) sort(unique(x)))
}

testthat::test_that("an entry without an independent variable is not given a template whose list of independent types is merely shorter", {
  # One entry of a chapter structure against each template of a set: the names
  # of the templates it is left with. `templates` holds the list of
  # independent types of each template, by the name of the template.
  kept <- function(type_indep, templates) {
    entry <- data.frame(
      .variable_name_dep = "y",
      .variable_name_indep = if (is.na(type_indep)) NA_character_ else "x",
      .variable_type_dep = "fct",
      .variable_type_indep = type_indep,
      .template_name = names(templates),
      .template_variable_type_dep = "fct;ord",
      .template_variable_type_indep = unname(templates)
    )
    out <- suppressMessages(saros.base:::remove_from_chapter_structure_if_no_type_match(entry))
    out$.template_name
  }
  all_three <- c(uni = NA, bi_fct_ord = "fct;ord", bi_fct = "fct")

  # The reported case: the padded list "fct" took the entry.
  testthat::expect_identical(kept(NA_character_, all_three), "uni")
  # Without a template for a variable alone, the entry is left without one.
  testthat::expect_identical(kept(NA_character_, all_three[-1]), character())

  # Positive controls: the repair must not cost a short list its real types.
  # A factor is in both lists, an ordered factor in the longer one only, and
  # neither is given the template for a variable alone.
  testthat::expect_identical(kept("fct", all_three), c("bi_fct_ord", "bi_fct"))
  testthat::expect_identical(kept("ord", all_three), "bi_fct_ord")
  # And lists of one length, where nothing is padded, behave as they did.
  testthat::expect_identical(kept(NA_character_, all_three[-3]), "uni")
  testthat::expect_identical(kept("fct", all_three[-3]), "bi_fct_ord")
})

testthat::test_that("refine_chapter_overview() gives a variable alone the template for one variable, whatever the lengths of the type lists", {
  alone <- data.frame(chapter = "Ch1", dep = "b_1")

  # The three runs of the issue.
  testthat::expect_identical(
    templates_given(alone, templates_309()),
    list("b_1 by NA" = "uni")
  )
  testthat::expect_identical(
    templates_given(alone, templates_309(c("uni", "bi_fct_ord"))),
    list("b_1 by NA" = "uni")
  )
  # No template for a variable alone: nothing is left, and the warning of
  # #299 says so.
  testthat::expect_warning(
    nothing <- suppressMessages(saros.base::refine_chapter_overview(
      chapter_overview = alone,
      data = saros.base::ex_survey,
      label_separator = " - ",
      progress = FALSE,
      chunk_templates = templates_309(c("bi_fct_ord", "bi_fct"))
    )),
    regexp = "No variable is left to draft"
  )
  testthat::expect_identical(nrow(nothing), 0L)

  # Positive control: with an independent variable, the entry for the pair
  # gets both templates for two variables, the short list included, and the
  # entry for the variable alone gets the one for one.
  testthat::expect_identical(
    templates_given(data.frame(chapter = "Ch1", dep = "b_1", indep = "x1_sex"), templates_309()),
    list("b_1 by NA" = "uni", "b_1 by x1_sex" = c("bi_fct", "bi_fct_ord"))
  )
})

testthat::test_that("a chapter drafts when one default template lists a single independent type", {
  # The consequence of #309 with real templates. The set of variant 1, with
  # the list of independent types of its bivariate `cat_plot_html` shortened
  # from `fct;ord` to `fct`. A variable alone was then given that template,
  # and draft_report() stopped on it with "Template is invalid": the template
  # names `.n_cats_indep`, which a chapter without an independent variable
  # does not have.
  templates <- saros.base::get_chunk_template_defaults(1)
  bivariate_plot <- which(
    templates$.template_name == "cat_plot_html" & !is.na(templates$.template_variable_type_indep)
  )
  testthat::expect_length(bivariate_plot, 1L)
  testthat::expect_identical(templates$.template_variable_type_indep[bivariate_plot], "fct;ord")
  alone <- data.frame(chapter = "Ch1", dep = "b_1")
  refine <- function(chunk_templates) {
    suppressMessages(suppressWarnings(
      saros.base::refine_chapter_overview(
        chapter_overview = alone,
        data = saros.base::ex_survey,
        label_separator = " - ",
        progress = FALSE,
        chunk_templates = chunk_templates
      )
    ))
  }
  # The templates are counted and not named: in this set the template for two
  # variables has the name of the one for a single variable.
  n_templates_given <- function(chapter_structure) {
    sum(!is.na(chapter_structure$.variable_name_dep))
  }
  testthat::expect_identical(n_templates_given(refine(templates)), 2L)

  templates$.template_variable_type_indep[bivariate_plot] <- "fct"
  chapter_structure <- refine(templates)
  testthat::expect_identical(n_templates_given(chapter_structure), 2L)

  path <- withr::local_tempdir()
  drafted <- tryCatch(
    {
      suppressMessages(suppressWarnings(saros.base::draft_report(
        data = saros.base::ex_survey,
        chapter_structure = chapter_structure,
        path = path
      )))
      "drafted"
    },
    error = function(e) conditionMessage(e)
  )
  testthat::expect_identical(drafted, "drafted")
  chapter <- fs::path(path, "1_Ch1.qmd")
  testthat::expect_true(fs::file_exists(chapter))
  if (fs::file_exists(chapter)) {
    qmd <- readLines(chapter, warn = FALSE)
    # One figure and one table, and neither names an independent variable.
    testthat::expect_identical(sum(grepl("saros::makeme(", qmd, fixed = TRUE)), 2L)
    testthat::expect_false(any(grepl("indep", qmd, fixed = TRUE)))
  }
})
