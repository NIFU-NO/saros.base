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

# The table templates of the mesos variants call `saros::n_range(crowd = )`
# since #280. A saros without that argument stops their chapters with "unused
# argument", which says something about the installed saros and nothing about
# the templates. Call this after `skip_unless_renderable()`.
#
# The function is fetched by name: saros is not in DESCRIPTION, and R CMD check
# warns about a `saros::` call in the tests ("import not declared").
skip_unless_saros_counts_crowds <- function() {
  testthat::skip_if_not(
    "n_range" %in% getNamespaceExports("saros") &&
      "crowd" %in% names(formals(getExportedValue("saros", "n_range"))),
    "The installed saros has no `n_range(crowd = )`, which the mesos templates need"
  )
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
# Their templates read `params$mesos_var` and `params$mesos_group`. The
# chapter's own YAML is the one place from which `params` is known to reach R
# (#275), so the fixture writes them there. That makes this a test of the
# templates given `params`. How a mesos project hands `params` to a chapter is
# the open question of #275 and is not tested here.
#
# The mesos variable is not a chapter variable, so `auxiliary_variables` has to
# keep it in the chapter's data.

mesos_group <- "Uni of A"

# One chapter with a factor, a numeric and an open-text variable, each with
# and without an independent variable where the variant has a template for it.
draft_mesos <- function(path, variant) {
  chapter_structure <- suppressMessages(suppressWarnings(
    saros.base::refine_chapter_overview(
      chapter_overview = data.frame(
        chapter = "Ch1", dep = "b_1, c_1, open_comments", indep = "x1_sex"
      ),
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
    auxiliary_variables = "f_uni"
  )))
  chapter <- fs::path(path, "1_Ch1.qmd")
  qmd <- readLines(chapter, warn = FALSE)
  stopifnot(identical(qmd[1], "---"))
  writeLines(
    append(
      qmd,
      c("params:", "  mesos_var: f_uni", paste0("  mesos_group: ", mesos_group)),
      after = 1
    ),
    chapter
  )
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
  skip_unless_saros_counts_crowds()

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

testthat::test_that("a variant 3 chapter renders when the target group is hidden", {
  # Guards #295. A crowd below `hide_for_crowd_if_valid_n_below` comes back
  # from `saros::makeme()` as an empty data frame. Variant 3's `cat_plot_html`
  # handed that to `saros::n_range2()`, which takes only a plot, and the
  # chapter stopped.
  #
  # Variant 3 only. Whether variants 2 and 4 survive a hidden target depends
  # on the saros version: with saros 1.6.2 `makeme()` returns the others'
  # result alone where the templates expect a list of crowds, and several of
  # them stop. That part of #295 cannot be asserted for whichever saros
  # happens to be installed.
  skip_unless_renderable()
  skip_unless_saros_counts_crowds()

  # Positive control on the data: the threshold lies between the two crowds,
  # so the target is hidden and the others are not.
  threshold <- 100L
  ex <- saros.base::ex_survey
  valid <- !is.na(ex$b_1)
  testthat::expect_lt(sum(valid & ex$f_uni == mesos_group), threshold)
  testthat::expect_gte(sum(valid & ex$f_uni != mesos_group), threshold)

  path <- withr::local_tempdir()
  chapter <- draft_mesos(path, 3)
  qmd <- readLines(chapter, warn = FALSE)
  # A project sets the threshold once, before its chapters. Here it goes in
  # a chunk of its own after the YAML.
  qmd <- append(
    qmd,
    c(
      "```{r}",
      "#| include: false",
      paste0(
        "saros::global_settings_set(new = list(hide_for_crowd_if_valid_n_below = ",
        threshold, "), fn_name = 'makeme', quiet = TRUE)"
      ),
      "```"
    ),
    after = which(qmd == "---")[2]
  )
  writeLines(qmd, chapter)

  # Positive control on the fixture: the chapter has plot blocks for both
  # crowds, so there is a hidden plot to survive and a shown one to find.
  target_plots <- sum(grepl("^::: [{]#fig-.*-target[}]", qmd))
  others_plots <- sum(grepl("^::: [{]#fig-.*-others[}]", qmd))
  testthat::expect_gt(target_plots, 0L)
  testthat::expect_gt(others_plots, 0L)

  rendered <- tryCatch(
    {
      withr::with_dir(path, quarto::quarto_render(input = "1_Ch1.qmd", quiet = TRUE))
      "rendered"
    },
    error = function(e) conditionMessage(e)
  )
  testthat::expect_identical(rendered, "rendered")
  html_file <- fs::path(path, "1_Ch1.html")
  testthat::expect_true(fs::file_exists(html_file))
  testthat::skip_if_not(fs::file_exists(html_file), "The chapter did not render.")

  # The others' plots are drawn and the target's are not: one widget for each
  # block of the others, where a chapter with nothing hidden has one for
  # every block.
  html <- paste(readLines(html_file, warn = FALSE), collapse = "\n")
  widgets <- lengths(regmatches(html, gregexpr("girafe html-widget", html, fixed = TRUE)))
  testthat::expect_identical(widgets, others_plots)
})

testthat::test_that("a mesos table caption gives the N of its own crowd", {
  # Guards #280. The `cat_table_html` templates of the mesos variants counted
  # N on the whole chapter data, so the table of the target group and the
  # table of the others both said 300.
  #
  # The instrument is the markdown Quarto keeps with `keep-md`, where a tab
  # heading and the line under its table are plain lines. In the HTML the two
  # are far apart in markup, and a scan of the template cannot say what saros
  # counts.
  #
  # The chapter has the table templates only, so every line that gives N is
  # one of theirs. The crowds get labels that differ from their names: the
  # tabs of variants 2 and 4 are named by the label, and a caption that found
  # its crowd by a label written into the template would not find it here.
  skip_unless_renderable()
  skip_unless_saros_counts_crowds()

  ex <- saros.base::ex_survey
  in_group <- ex$f_uni == mesos_group
  answered <- list(
    alone = !is.na(ex$b_1),
    by_sex = !is.na(ex$b_1) & !is.na(ex$x1_sex)
  )
  # Positive control on the data: the group, the others and everyone are
  # three different numbers, so no caption is right by coincidence.
  for (rows in answered) {
    testthat::expect_identical(
      anyDuplicated(c(sum(rows & in_group), sum(rows & !in_group), sum(rows))),
      0L
    )
  }

  labels <- c(target = "Own group", others = "Everyone else")
  crowd_of_heading <- c(
    stats::setNames(names(labels), labels),
    Target = "target", Others = "others"
  )

  for (variant in c(2, 3, 4)) {
    label <- paste("variant", variant)
    path <- withr::local_tempdir()
    templates <- saros.base::get_chunk_template_defaults(variant)
    chapter_structure <- suppressMessages(suppressWarnings(
      saros.base::refine_chapter_overview(
        chapter_overview = data.frame(chapter = "Ch1", dep = "b_1", indep = "x1_sex"),
        data = ex,
        label_separator = " - ",
        progress = FALSE,
        chunk_templates = templates[templates$.template_name == "cat_table_html", ]
      )
    ))
    suppressMessages(suppressWarnings(saros.base::draft_report(
      data = ex,
      chapter_structure = chapter_structure,
      path = path,
      auxiliary_variables = "f_uni"
    )))
    chapter <- fs::path(path, "1_Ch1.qmd")
    qmd <- readLines(chapter, warn = FALSE)
    stopifnot(identical(qmd[1], "---"))
    qmd <- append(
      qmd,
      c(
        "```{r}",
        "#| include: false",
        paste0(
          "saros::global_settings_set(new = list(translations = list(",
          "crowd_target = '", labels[["target"]], "', ",
          "crowd_others = '", labels[["others"]], "')), ",
          "fn_name = 'makeme', quiet = TRUE)"
        ),
        "```"
      ),
      after = which(qmd == "---")[2]
    )
    qmd <- append(
      qmd,
      c("params:", "  mesos_var: f_uni", paste0("  mesos_group: ", mesos_group)),
      after = 1
    )
    writeLines(qmd, chapter)

    rendered <- tryCatch(
      {
        withr::with_dir(path, quarto::quarto_render(
          input = "1_Ch1.qmd", quiet = TRUE, metadata = list("keep-md" = TRUE)
        ))
        "rendered"
      },
      error = function(e) conditionMessage(e)
    )
    testthat::expect_identical(rendered, "rendered", info = label)
    md_file <- fs::path(path, "1_Ch1.html.md")
    testthat::expect_true(fs::file_exists(md_file), info = label)
    if (!fs::file_exists(md_file)) next

    # Every line that gives N, with the table block and the tab it is in.
    captions <- list()
    block <- NA_character_
    heading <- NA_character_
    for (line in readLines(md_file, warn = FALSE)) {
      if (grepl("^:::+ *[{]#tbl-", line)) {
        block <- sub("^:::+ *[{]#([^} ]*).*$", "\\1", line)
      } else if (startsWith(line, "##### ")) {
        heading <- sub("^##### ", "", line)
      } else if (grepl("^(N = )?[0-9]+, \\[", line)) {
        captions[[length(captions) + 1L]] <- data.frame(
          by_sex = grepl("x1-sex", block, fixed = TRUE),
          heading = heading,
          n = as.integer(sub("^(N = )?([0-9]+), .*$", "\\2", line))
        )
      }
    }
    # Positive control on the output: a table with and one without the
    # independent variable, each for two crowds.
    testthat::expect_length(captions, 4L)
    if (length(captions) == 0L) next
    captions <- do.call(rbind, captions)
    testthat::expect_identical(sum(captions$by_sex), 2L, info = label)
    if (variant != 3) {
      # Variant 3 writes its tab headings into the template.
      testthat::expect_true(all(captions$heading %in% labels), info = label)
    }

    for (i in seq_len(nrow(captions))) {
      crowd <- crowd_of_heading[[captions$heading[i]]]
      rows <- if (captions$by_sex[i]) answered$by_sex else answered$alone
      testthat::expect_identical(
        captions$n[i],
        sum(rows & (in_group == (crowd == "target"))),
        info = paste0(label, ", ", crowd, if (captions$by_sex[i]) " by x1_sex")
      )
    }
  }
})
