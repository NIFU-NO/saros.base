# Does the .qmd that draft_report() writes actually render? (GH #119)
#
# Nothing in this package had ever answered that. The only `quarto_render()`
# call in the suite, in test-draft_report.R, was guarded by `if (FALSE && ...)`
# from the very first commit (72d9487, July 2024) -- so the entire render path
# was untested for the whole life of the package, and #119 ("report.qmd setup
# seems unstable/not working") was filed four months into that gap.
#
# What the gap hid: the five default chunk template variants call `saros` and
# `gt` functions unqualified -- makeme(), make_link(), n_range(), girafe(),
# ggsaver, fig_height_h_barchart(), get_fig_title_suffix_from_ggplot(), gt() --
# and nothing attached either package. Not the generated qmd, not saros.base,
# not the project templates in inst/. The first failure was in a *chunk header*
# (`fig.height=fig_height_h_barchart(...)`), which knitr evaluates before the
# chunk body, so a chapter died before running a line of its own code.
#
# These tests are necessarily heavy: they shell out to Quarto, which executes R
# that calls saros and gt. All three are optional here, so every guard below is
# required -- and they mean the file contributes nothing on CRAN, which is the
# point rather than a defect.

skip_unless_renderable <- function() {
  testthat::skip_on_cran()
  testthat::skip_if_not_installed("quarto")
  testthat::skip_if_not_installed("saros")
  testthat::skip_if_not_installed("gt")
  path <- tryCatch(quarto::quarto_path(), error = function(e) NULL)
  testthat::skip_if(is.null(path) || !nzchar(path), "Quarto CLI not found")
}

# One chapter, one bivariate battery: enough to reach a plot template, the
# `fig.height=` chunk header and a `make_link()`/`ggsaver` call, without paying
# for the whole example report on every run.
draft_minimal <- function(path, variant = NULL, ...) {
  chapter_structure <- suppressMessages(suppressWarnings(
    saros.base::refine_chapter_overview(
      chapter_overview = data.frame(
        chapter = "Ch1", dep = "a_1, a_2", indep = "x1_sex"
      ),
      data = saros.base::ex_survey,
      label_separator = " - ",
      progress = FALSE,
      chunk_templates = if (!is.null(variant)) {
        saros.base::get_chunk_template_defaults(variant)
      }
    )
  ))
  suppressMessages(suppressWarnings(saros.base::draft_report(
    data = saros.base::ex_survey,
    chapter_structure = chapter_structure,
    path = path,
    ...
  )))
  path
}

################################################################################

testthat::test_that("a generated chapter renders with no setup section supplied", {
  # The whole point of #119. `chapter_qmd_start_section_filepath` is NOT passed:
  # a caller who supplies nothing must still get a chapter that renders, which
  # is what qualifying the template calls and emitting the library() preamble
  # buy. Before that, this died with
  # `could not find function "fig_height_h_barchart"`.
  skip_unless_renderable()

  path <- withr::local_tempdir()
  draft_minimal(path)
  chapter <- fs::path(path, "1_Ch1.qmd")
  testthat::expect_true(fs::file_exists(chapter))

  testthat::expect_no_error(
    withr::with_dir(path, quarto::quarto_render(
      input = "1_Ch1.qmd", quiet = TRUE
    ))
  )
  testthat::expect_true(fs::file_exists(fs::path(path, "1_Ch1.html")))
})

testthat::test_that("the rendered chapter contains the section heading and a figure", {
  # A positive control. `quarto_render()` succeeding proves the file parsed;
  # it does not prove any chunk produced output, and a chapter whose templates
  # silently emitted nothing would pass the test above.
  skip_unless_renderable()

  path <- withr::local_tempdir()
  draft_minimal(path)
  withr::with_dir(path, quarto::quarto_render(input = "1_Ch1.qmd", quiet = TRUE))

  html <- paste(readLines(fs::path(path, "1_Ch1.html"), warn = FALSE), collapse = "\n")
  testthat::expect_match(html, "Ch1", fixed = TRUE)
  # Every plot template ends in a figure div carrying the chunk anchor.
  testthat::expect_match(html, "fig-", fixed = TRUE)
})

testthat::test_that("report.qmd gains the chapter includes when asked for them", {
  # Not a render test -- no Quarto needed -- but it belongs with the others:
  # it is the other half of what "the report.qmd setup does not work" turned
  # out to mean. See the warning test in test-draft_report.R for the default.
  path <- withr::local_tempdir()
  draft_minimal(path, report_includes_files = TRUE)

  report <- readLines(fs::path(path, "report.qmd"), warn = FALSE)
  testthat::expect_true(any(grepl("{{< include", report, fixed = TRUE)))
  testthat::expect_true(any(grepl("1_Ch1.qmd", report, fixed = TRUE)))
})

testthat::test_that("a variant 5 chapter renders", {
  # Until #269 this could not render at all: variant 5's table templates piped
  # a bare `data` into `saros::makeme()`, and a generated chapter binds
  # `data_<chapter>`, never `data` -- so it resolved to `utils::data`, the
  # function, and the chunk died with "`x` must be a vector, not a function".
  #
  # Variant 5 is the only variant besides 1 that renders without `params`.
  # Variants 2, 3 and 4 are the mesos variants and need a fixture supplying
  # it; they are rendered at the end of this file.
  skip_unless_renderable()

  path <- withr::local_tempdir()
  draft_minimal(path, variant = 5)

  # Positive control on the fixture itself, not just on the render. Without it,
  # a regression in the `variant` plumbing would silently fall back to
  # `get_chunk_template_defaults()`'s default of variant 1 -- which also
  # renders and also produces tables, so every assertion below would still
  # pass while testing the wrong variant entirely.
  #
  # `tbl <- ` is the marker: variant 5 names its table object that, where
  # variant 1 uses the generated `{.obj_name}`. Verified absent from variant
  # 1's templates and present in variant 5's.
  qmd <- readLines(fs::path(path, "1_Ch1.qmd"), warn = FALSE)
  testthat::expect_true(any(grepl("tbl <- ", qmd, fixed = TRUE)))

  testthat::expect_no_error(
    withr::with_dir(path, quarto::quarto_render(
      input = "1_Ch1.qmd", quiet = TRUE
    ))
  )
  testthat::expect_true(fs::file_exists(fs::path(path, "1_Ch1.html")))

  # Positive control: rendering proves the file parsed and ran, not that any
  # template produced output.
  html <- paste(readLines(fs::path(path, "1_Ch1.html"), warn = FALSE), collapse = "\n")
  testthat::expect_match(html, "tbl-", fixed = TRUE)
})

################################################################################
# The mesos variants (2, 3 and 4).
#
# Their templates read `params$mesos_var` and `params$mesos_group`. The fixture
# writes them in the chapter's own YAML, as for a chapter that is rendered by
# itself. The last test of this file goes through `setup_mesos()` instead,
# where the values are in the `_metadata.yml` files (#275).
#
# The mesos variable is not a chapter variable, so `auxiliary_variables` has to
# keep it in the chapter's data.

mesos_group <- "Uni of A"

# One chapter with a factor, a numeric and an open-text variable, each with
# and without an independent variable where the variant has a template for it.
# `setup` is lines of R for a hidden chunk ahead of the chapter's own chunks.
draft_mesos <- function(path, variant,
                        data = saros.base::ex_survey,
                        mesos_var = "f_uni",
                        group = mesos_group,
                        setup = character()) {
  chapter_structure <- suppressMessages(suppressWarnings(
    saros.base::refine_chapter_overview(
      chapter_overview = data.frame(
        chapter = "Ch1", dep = "b_1, c_1, open_comments", indep = "x1_sex"
      ),
      data = data,
      label_separator = " - ",
      progress = FALSE,
      chunk_templates = saros.base::get_chunk_template_defaults(variant)
    )
  ))
  suppressMessages(suppressWarnings(saros.base::draft_report(
    data = data,
    chapter_structure = chapter_structure,
    path = path,
    auxiliary_variables = mesos_var
  )))
  chapter <- fs::path(path, "1_Ch1.qmd")
  qmd <- readLines(chapter, warn = FALSE)
  stopifnot(identical(qmd[1], "---"))
  qmd <- append(
    qmd,
    c(
      "params:",
      paste0("  mesos_var: ", mesos_var),
      paste0("  mesos_group: ", group)
    ),
    after = 1
  )
  if (length(setup) > 0L) {
    yaml_end <- which(qmd == "---")[2]
    stopifnot(!is.na(yaml_end))
    qmd <- append(
      qmd,
      c("", "```{r}", "#| include: false", setup, "```", ""),
      after = yaml_end
    )
  }
  writeLines(qmd, chapter)
  chapter
}

testthat::test_that("a mesos chapter renders with every template of its variant", {
  # Guards #296. Variant 4's `chr_table` looped over the result of a `makeme()`
  # call for one crowd, which is a data frame and not a list of crowds, so any
  # variant 4 chapter with an open-text variable stopped with "no applicable
  # method for 'group_vars' applied to an object of class "character"". The
  # template had not rendered in any version, and nothing rendered a mesos
  # variant, so nothing said so.
  skip_unless_renderable()

  # The answers to the open question, and who gave them.
  ex <- saros.base::ex_survey
  answered <- !is.na(ex$open_comments)
  answer_ids <- sub("^.*(symbols #[0-9]+)$", "\\1", ex$open_comments[answered])
  from_group <- ex$f_uni[answered] == mesos_group
  # Positive control on the data: the group and the others both have answers,
  # and each answer has an ending that tells it from the rest.
  testthat::expect_gt(sum(from_group), 0L)
  testthat::expect_gt(sum(!from_group), 0L)
  testthat::expect_identical(anyDuplicated(answer_ids), 0L)
  testthat::expect_true(all(grepl("^symbols #[0-9]+$", answer_ids)))

  for (variant in c(2, 3, 4)) {
    label <- paste("variant", variant)
    path <- withr::local_tempdir()
    chapter <- draft_mesos(path, variant)

    # Positive control on the fixture: the chapter has a block for every
    # template the store lists for this variant. A render that passed because
    # a template was never reached would say nothing about that template.
    qmd <- readLines(chapter, warn = FALSE)
    div_ids <- sub(
      "^::: [{]#([^}]*)[}].*$", "\\1",
      grep("^::: [{]#(fig|tbl)-", qmd, value = TRUE)
    )
    templates <- saros.base::get_chunk_template_defaults(variant)
    for (i in seq_len(nrow(templates))) {
      name_in_id <- gsub("_", "-", templates$.template_name[i], fixed = TRUE)
      has_indep <- !is.na(templates$.template_variable_type_indep[i])
      testthat::expect_true(
        any(
          grepl(name_in_id, div_ids, fixed = TRUE) &
            grepl("x1-sex", div_ids, fixed = TRUE) == has_indep
        ),
        info = paste0(
          label, ": no block for ", templates$.template_name[i],
          if (has_indep) " by x1_sex"
        )
      )
    }

    # `expect_no_error()` takes no `info`, so the error is caught and shown
    # with the variant it belongs to.
    rendered <- tryCatch(
      {
        withr::with_dir(path, quarto::quarto_render(input = "1_Ch1.qmd", quiet = TRUE))
        "rendered"
      },
      error = function(e) conditionMessage(e)
    )
    testthat::expect_identical(rendered, "rendered", info = label)
    html_file <- fs::path(path, "1_Ch1.html")
    testthat::expect_true(fs::file_exists(html_file), info = label)
    if (!fs::file_exists(html_file)) next

    # Positive control on the output: figures and tables are there, and the
    # table of open answers lists those of the target group and no others.
    html <- paste(readLines(html_file, warn = FALSE), collapse = "\n")
    testthat::expect_match(html, "id=\"fig-", fixed = TRUE, info = label)
    testthat::expect_match(html, "gt_table", fixed = TRUE, info = label)
    shown <- vapply(
      answer_ids,
      function(id) grepl(paste0(id, "(?![0-9])"), html, perl = TRUE),
      logical(1),
      USE.NAMES = FALSE
    )
    testthat::expect_identical(shown, from_group, info = label)
  }
})

testthat::test_that("a mesos chapter of variants 2 and 4 shows the crowd that is left when the other is hidden", {
  # Guards #295. `saros::makeme()` leaves out a crowd that a
  # `hide_for_crowd_if_*` rule hides, and returns the crowd that is left on
  # its own unless `simplify_output = FALSE`. The templates of variants 2 and
  # 4 asked for both crowds without it and then treated the result as a list
  # of crowds. With the others hidden, the figures of variant 4 stopped the
  # chapter in `saros::crowd_plots_as_tabset()`, the tables of both variants
  # stopped it in `gt::gt()`, and the figures of variant 2 were left out
  # without a message.
  #
  # Variant 3 asks for one crowd per chunk and has the next test.
  #
  # On the 2.x line this test also reads the lines that give N. It does not
  # here: in 1.x the tables count N on the whole data set (#280), which is
  # left as it is on this line.
  skip_unless_renderable()

  # The target is the larger group, so a threshold between the two sizes
  # hides the others and keeps the target. With the smaller group as the
  # target, a saros that hides the others along with the target (1.6.3 and
  # later) would leave nothing to show.
  ex <- saros.base::ex_survey
  ex$size <- factor(ifelse(seq_len(nrow(ex)) <= 200, "Large", "Small"))
  threshold <- 150
  setup <- paste0(
    "saros::global_settings_set(new = list(hide_for_crowd_if_valid_n_below = ",
    threshold, "), fn_name = \"makeme\", quiet = TRUE)"
  )

  # Positive control on the fixture: with this threshold one crowd is left,
  # and without it there are two. saros is not in DESCRIPTION, and
  # `R CMD check` warns about a `saros::` call in test code, so the function
  # is fetched by name.
  makeme <- getExportedValue("saros", "makeme")
  crowds_left <- function(...) {
    names(makeme(
      data = ex, dep = b_1, type = "cat_table_html",
      crowd = c("target", "others"), simplify_output = FALSE,
      mesos_var = "size", mesos_group = "Large", ...
    ))
  }
  testthat::expect_identical(crowds_left(), c("Target", "Others"))
  testthat::expect_identical(
    crowds_left(hide_for_crowd_if_valid_n_below = threshold), "Target"
  )

  n_matches <- function(pattern, x, ...) {
    sum(gregexpr(pattern, x, ...)[[1]] > 0L)
  }

  for (variant in c(2, 4)) {
    label <- paste("variant", variant)
    path <- withr::local_tempdir()
    chapter <- draft_mesos(
      path, variant,
      data = ex, mesos_var = "size", group = "Large", setup = setup
    )

    # Positive control on the fixture: the threshold is in the chapter, and
    # so are the six calls for both crowds, a figure and a table for the
    # factor and a figure for the number, each with and without `x1_sex`.
    qmd <- paste(readLines(chapter, warn = FALSE), collapse = "\n")
    testthat::expect_match(qmd, setup, fixed = TRUE, info = label)
    testthat::expect_identical(
      n_matches("crowd ?= ?c\\('target', 'others'\\)", qmd), 6L,
      info = label
    )

    rendered <- tryCatch(
      {
        withr::with_dir(path, quarto::quarto_render(input = "1_Ch1.qmd", quiet = TRUE))
        "rendered"
      },
      error = function(e) conditionMessage(e)
    )
    testthat::expect_identical(rendered, "rendered", info = label)
    html_file <- fs::path(path, "1_Ch1.html")
    testthat::expect_true(fs::file_exists(html_file), info = label)
    if (!fs::file_exists(html_file)) next

    # Each of the six tabsets has a tab for the target and none for the
    # others, and the tabs hold the four figures and the two tables. The
    # third table is the one of open answers, which has no tabs.
    html <- paste(readLines(html_file, warn = FALSE), collapse = "\n")
    testthat::expect_identical(
      n_matches("role=\"tab\"[^>]*>Target</a>", html), 6L,
      info = label
    )
    testthat::expect_identical(
      n_matches("role=\"tab\"[^>]*>Others</a>", html), 0L,
      info = label
    )
    testthat::expect_identical(
      n_matches("class=\"girafe html-widget", html, fixed = TRUE), 4L,
      info = label
    )
    testthat::expect_identical(
      n_matches("<table class=\"gt_table", html, fixed = TRUE), 3L,
      info = label
    )
  }
})

testthat::test_that("a mesos chapter renders, and shows nothing of the others, when the target group is hidden", {
  # Guards #295. A crowd below `hide_for_crowd_if_valid_n_below` comes back
  # from `saros::makeme()` as an empty data frame, or is missing from the
  # list when both crowds are asked for. Variant 3's `cat_plot_html` handed
  # the empty data frame to `saros::n_range2()`, which takes only a plot, and
  # the chapter stopped.
  #
  # Once the chapters rendered, saros 1.6.2, which filters each crowd on its
  # own, had all three variants show the figures and tables of the others
  # next to a hidden target. Next to the results for all respondents, those
  # give the target's hidden result away by subtraction. The templates now
  # leave out the others when the target is hidden.
  #
  # Which saros makes this test fail without that check: for variants 2 and
  # 4, only saros 1.6.2; later versions leave out the others themselves when
  # both crowds are asked for in one call. Variant 3 asks for one crowd per
  # call and fails under either.
  skip_unless_renderable()

  # Positive control on the data: the threshold lies between the two crowds,
  # so the target is hidden and the others are not.
  threshold <- 100L
  ex <- saros.base::ex_survey
  valid <- !is.na(ex$b_1)
  testthat::expect_lt(sum(valid & ex$f_uni == mesos_group), threshold)
  testthat::expect_gte(sum(valid & ex$f_uni != mesos_group), threshold)

  # Positive control on saros: asked for alone, the others have a figure to
  # leave out. saros is not in DESCRIPTION, and `R CMD check` warns about a
  # `saros::` call in test code, so the function is fetched by name.
  makeme <- getExportedValue("saros", "makeme")
  testthat::expect_s3_class(
    makeme(
      data = ex, dep = b_1, type = "cat_plot_html", crowd = "others",
      mesos_var = "f_uni", mesos_group = mesos_group,
      hide_for_crowd_if_valid_n_below = threshold
    ),
    "ggplot"
  )

  # The categories of `b_1` are what a figure or table of the others would
  # put on the page. Positive control: no open answer contains one, and
  # variants 2 and 4 list the target's open answers whatever the threshold.
  categories <- levels(ex$b_1)
  testthat::expect_length(categories, 3L)
  testthat::expect_false(any(vapply(
    categories,
    function(x) any(grepl(x, ex$open_comments, fixed = TRUE)),
    logical(1)
  )))

  n_matches <- function(pattern, x, ...) {
    sum(gregexpr(pattern, x, ...)[[1]] > 0L)
  }

  for (variant in c(2, 3, 4)) {
    label <- paste("variant", variant)
    # A project sets the threshold once, before its chapters. Here it goes in
    # a chunk of its own after the YAML.
    path <- withr::local_tempdir()
    chapter <- draft_mesos(
      path, variant,
      setup = paste0(
        "saros::global_settings_set(new = list(hide_for_crowd_if_valid_n_below = ",
        threshold, "), fn_name = 'makeme', quiet = TRUE)"
      )
    )
    qmd <- paste(readLines(chapter, warn = FALSE), collapse = "\n")

    # Positive control on the fixture: the chapter asks for the others, in
    # six calls for both crowds in variants 2 and 4, and in four chunks of
    # their own in variant 3.
    testthat::expect_identical(
      n_matches("crowd ?= ?(c\\('target', 'others'\\)|'others')", qmd),
      if (variant == 3) 4L else 6L,
      info = label
    )

    rendered <- tryCatch(
      {
        withr::with_dir(path, quarto::quarto_render(input = "1_Ch1.qmd", quiet = TRUE))
        "rendered"
      },
      error = function(e) conditionMessage(e)
    )
    testthat::expect_identical(rendered, "rendered", info = label)
    html_file <- fs::path(path, "1_Ch1.html")
    testthat::expect_true(fs::file_exists(html_file), info = label)
    if (!fs::file_exists(html_file)) next
    html <- paste(readLines(html_file, warn = FALSE), collapse = "\n")

    # No figure and no category: neither crowd is shown.
    testthat::expect_identical(
      n_matches("class=\"girafe html-widget", html, fixed = TRUE), 0L,
      info = label
    )
    testthat::expect_identical(
      categories[vapply(categories, grepl, logical(1), x = html, fixed = TRUE)],
      character(),
      info = label
    )
    # Variants 2 and 4 give a crowd a tab only when it is shown. Variant 3
    # keeps its four pairs of tabs, empty.
    testthat::expect_identical(
      n_matches("role=\"tab\"[^>]*>Others</a>", html),
      if (variant == 3) 4L else 0L,
      info = label
    )
  }
})

testthat::test_that("the pages of a mesos project render, each with its own group (#275, #276, #324)", {
  # The whole way: draft_report(), setup_mesos(), Quarto. Each step had tests
  # of its own, and no page came out at the end. The include paths went in
  # circles (#276), `params` was in `_metadata.yml`, which knitr does not read
  # (#275), and a second run of setup_mesos() moved the data path (#324).
  skip_unless_renderable()

  ex <- saros.base::ex_survey
  answered <- !is.na(ex$open_comments)
  answer_ids <- sub("^.*(symbols #[0-9]+)$", "\\1", ex$open_comments[answered])
  answer_group <- as.character(ex$f_uni[answered])
  groups <- c("Uni of A", "Uni of B")
  # Positive control on the data: both groups have answers to tell them apart.
  testthat::expect_true(all(groups %in% answer_group))
  testthat::expect_identical(anyDuplicated(answer_ids), 0L)

  for (variant in c(2, 3, 4)) {
    main <- withr::local_tempdir()
    chapter <- draft_mesos(main, variant)
    # Without the `params` that the fixture writes in the chapter's YAML.
    qmd <- readLines(chapter, warn = FALSE)
    own_params <- grep("^(params:|  mesos_(var|group): )", qmd)
    testthat::expect_length(own_params, 3)
    source_file <- fs::path(main, "_1_Ch1.qmd")
    writeLines(qmd[-own_params], source_file)
    fs::file_delete(fs::dir_ls(main, type = "file", regexp = "/[^_/][^/]*[.]qmd$"))
    cat("project:\n  type: website\n", file = fs::path(main, "_quarto.yml"))

    for (run in 1:2) {
      suppressMessages(saros.base::setup_mesos(
        main_directory = main,
        files_to_process = source_file,
        mesos_df = list(data.frame(f_uni = groups))
      ))
    }

    rendered <- tryCatch(
      {
        withr::with_dir(main, quarto::quarto_render(as_job = FALSE, quiet = TRUE))
        "rendered"
      },
      error = function(e) conditionMessage(e)
    )
    testthat::expect_identical(rendered, "rendered", info = paste("variant", variant))

    for (group in groups) {
      info <- paste0("variant ", variant, ", ", group)
      html_file <- fs::path(
        main, "_site", "f_uni", gsub(" ", "_", group, fixed = TRUE), "1_Ch1.html"
      )
      testthat::expect_true(fs::file_exists(html_file), info = info)
      if (!fs::file_exists(html_file)) next
      html <- paste(readLines(html_file, warn = FALSE), collapse = "\n")
      testthat::expect_match(html, "id=\"fig-", fixed = TRUE, info = info)
      shown <- vapply(
        answer_ids,
        function(id) grepl(paste0(id, "(?![0-9])"), html, perl = TRUE),
        logical(1),
        USE.NAMES = FALSE
      )
      testthat::expect_identical(shown, answer_group == group, info = info)
    }
  }
})

testthat::test_that("the pages of a mesos project find their data in every layout, from both functions (#329, #330, #331)", {
  # The test above has the pages two folders down, where `../../` is right. With
  # a subfolder they are three down, and setup_mesos_structure() did not write
  # any `../` at all. In the last two cases the chapters are not in
  # `main_directory`, and no include led there.
  skip_unless_renderable()

  groups <- c("Uni of A", "Uni of B")
  cases <- list(
    list(fn = "setup_mesos", sub = "Rapport", main = "."),
    list(fn = "setup_mesos_structure", sub = character(), main = "."),
    list(fn = "setup_mesos_structure", sub = "Rapport/Del1", main = "."),
    list(fn = "setup_mesos", sub = character(), main = "out"),
    list(fn = "setup_mesos_structure", sub = "Rapport", main = "reports/2024")
  )
  for (case in cases) {
    info <- paste(case$fn, case$sub, case$main)
    root <- withr::local_tempdir()
    main <- fs::path_norm(fs::path(root, case$main))
    draft_minimal(root)
    source_file <- fs::path(root, "_1_Ch1.qmd")
    fs::file_move(fs::path(root, "1_Ch1.qmd"), source_file)
    fs::file_delete(fs::dir_ls(root, type = "file", regexp = "/[^_/][^/]*[.]qmd$"))
    cat("project:\n  type: website\n", file = fs::path(root, "_quarto.yml"))

    for (run in 1:2) {
      suppressMessages(
        if (case$fn == "setup_mesos") {
          saros.base::setup_mesos(
            main_directory = main, files_to_process = source_file,
            mesos_var_subfolder = case$sub, mesos_df = list(data.frame(f_uni = groups))
          )
        } else {
          saros.base::setup_mesos_structure(
            main_directory = main, files_to_process = source_file,
            mesos_var_subfolder = case$sub, mesos_groups = list(f_uni = groups)
          )
        }
      )
    }

    rendered <- tryCatch(
      {
        withr::with_dir(root, quarto::quarto_render(as_job = FALSE, quiet = TRUE))
        "rendered"
      },
      error = function(e) conditionMessage(e)
    )
    testthat::expect_identical(rendered, "rendered", info = info)
    for (group in c("Uni_of_A", "Uni_of_B")) {
      html_file <- fs::path_norm(fs::path_join(
        c(root, "_site", case$main, "f_uni", case$sub, group, "1_Ch1.html")
      ))
      testthat::expect_true(fs::file_exists(html_file), info = info)
      if (!fs::file_exists(html_file)) next
      html <- paste(readLines(html_file, warn = FALSE), collapse = "\n")
      # A figure, so that the data were read and used.
      testthat::expect_match(html, "id=\"fig-", fixed = TRUE, info = info)
    }
  }
})
