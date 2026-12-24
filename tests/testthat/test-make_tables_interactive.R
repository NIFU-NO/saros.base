# NIFU-NO/saros.base#258. Interactive tables, by a change of the chunk templates.

# The calls of gt() in the text of templates that are not in a comment
n_gt_calls <- function(templates) {
  lines <- unlist(strsplit(templates, "\n", fixed = TRUE))
  lines <- lines[!grepl("^\\s*#", lines)]
  sum(lengths(regmatches(lines, gregexpr("gt::gt(", lines, fixed = TRUE))))
}

interactive_call <- function(options = "use_filters = TRUE, use_highlight = TRUE") {
  paste0(" |> gt::opt_interactive(", options, ", active = knitr::is_html_output())")
}

# The tables in each variant. Counted, for a pattern that misses one spelling of
# the argument of gt() leaves the tables of some variants as they are, which
# looks the same as success. Variants 6 and 7 have figures of indices only.
expected <- c(4L, 3L, 5L, 3L, 3L, 0L, 0L)

testthat::test_that("every table of every variant becomes interactive (#258)", {
  testthat::expect_identical(as.integer(chunk_template_variants()), seq_along(expected))
  for (variant in which(expected == 0L)) {
    before <- get_chunk_template_defaults(variant)
    testthat::expect_identical(n_gt_calls(before$.template), 0L, info = as.character(variant))
    testthat::expect_warning(after <- make_tables_interactive(before), "No template")
    testthat::expect_identical(after, before)
  }
  for (variant in which(expected > 0L)) {
    before <- get_chunk_template_defaults(variant)
    after <- make_tables_interactive(before)
    testthat::expect_identical(n_gt_calls(before$.template), expected[variant], info = as.character(variant))
    added <- unlist(gregexpr(") |> gt::opt_interactive(", after$.template, fixed = TRUE))
    testthat::expect_identical(sum(added > 0), expected[variant], info = as.character(variant))
    # And nothing else is changed
    testthat::expect_identical(gsub(interactive_call(), "", after$.template, fixed = TRUE), before$.template, info = as.character(variant))
    testthat::expect_identical(after[names(after) != ".template"], before[names(before) != ".template"])
  }
})

testthat::test_that("the drafted chapters are valid R code (#258)", {
  for (variant in which(expected > 0L)) {
    chapter_structure <- suppressMessages(suppressWarnings(refine_chapter_overview(
      chapter_overview = data.frame(chapter = "Ch1", dep = "b_1, c_1, open_comments", indep = "x1_sex"),
      data = ex_survey,
      progress = FALSE,
      chunk_templates = make_tables_interactive(
        get_chunk_template_defaults(variant),
        pagination_type = "simple", page_size_values = c(5, 20), locale = "nb"
      )
    )))
    path <- withr::local_tempdir()
    suppressMessages(suppressWarnings(draft_report(ex_survey, chapter_structure, path = path)))
    qmd <- readLines(file.path(path, "1_Ch1.qmd"))
    calls <- grep("opt_interactive(", qmd, fixed = TRUE, value = TRUE)
    testthat::expect_gt(length(calls), 0L)
    testthat::expect_match(calls, 'locale = "nb") |> gt::opt_interactive(', fixed = TRUE)
    testthat::expect_match(calls, 'pagination_type = "simple", page_size_values = c(5, 20)', fixed = TRUE)
    # In variants 2 and 4 the call is in a string, which ends at its quote
    code <- sub("^ *'(.*)',$", "\\1", calls)
    code <- gsub("\\'", "'", code, fixed = TRUE)
    for (line in code) testthat::expect_no_error(parse(text = line))
    chunks <- cumsum(grepl("^```", qmd))
    inside <- split(qmd, chunks)[as.character(seq(1, max(chunks), by = 2))]
    for (chunk in inside) testthat::expect_no_error(parse(text = chunk[-1]))
  }
})

testthat::test_that("templates of your own, and the options (#258)", {
  own <- function(text) data.frame(.template_name = seq_along(text), .template = text)
  changed <- function(text, ...) make_tables_interactive(own(text), ...)$.template
  testthat::expect_identical(changed("gt(tbl)"), paste0("gt(tbl)", interactive_call()))
  testthat::expect_identical(
    changed("gt::gt(head(x[f(1), ], 3)) |> gt::tab_options()"),
    paste0("gt::gt(head(x[f(1), ], 3))", interactive_call(), " |> gt::tab_options()")
  )
  testthat::expect_identical(
    changed("tbl |> gt::gt()", locale = "nb"),
    paste0('tbl |> gt::gt(locale = "nb")', interactive_call())
  )
  # Not twice, and not another function whose name ends in gt
  text <- c("library(gt)\nsgt(x)\nmy.gt(x)", "gt::gt(x, locale = \"da\")", "gt::opt_interactive(gt::gt(x))", NA)
  testthat::expect_identical(
    changed(text, locale = "nb"),
    c(text[1], paste0(text[2], interactive_call()), text[3:4])
  )
  testthat::expect_identical(
    changed("gt(x)", use_filters = FALSE, page_size_default = 25L),
    paste0("gt(x)", interactive_call("use_filters = FALSE, use_highlight = TRUE, page_size_default = 25L"))
  )
})

testthat::test_that("a second call and a set without tables give a warning (#258)", {
  once <- make_tables_interactive(get_chunk_template_defaults(2))
  testthat::expect_warning(twice <- make_tables_interactive(once), "No template")
  testthat::expect_identical(twice, once)
  testthat::expect_warning(make_tables_interactive(data.frame(.template = "text")), "No template")
})

testthat::test_that("make_tables_interactive() checks its arguments (#258)", {
  templates <- get_chunk_template_defaults(1)
  testthat::expect_error(make_tables_interactive(list(1)), "chunk_templates")
  testthat::expect_error(make_tables_interactive(templates[1]), "chunk_templates")
  testthat::expect_error(make_tables_interactive(templates, TRUE), "must be named")
  testthat::expect_error(make_tables_interactive(templates, active = TRUE), "active")
  testthat::expect_error(make_tables_interactive(templates, use_filters = NA), "use_filters")
  testthat::expect_error(make_tables_interactive(templates, use_search = NULL), "use_search")
  testthat::expect_error(make_tables_interactive(templates, use_search = mean), "use_search")
  testthat::expect_error(make_tables_interactive(templates, height = "it's"), "height")
  testthat::expect_error(make_tables_interactive(templates, height = "{x}"), "height")
  testthat::expect_error(make_tables_interactive(templates, locale = 1), "locale")
  testthat::expect_error(make_tables_interactive(templates, locale = ""), "locale")
})
