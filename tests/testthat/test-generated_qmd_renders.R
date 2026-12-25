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
  local_package_under_test(envir = parent.frame())
}

# The table templates of the mesos variants call `saros::n_range(crowd = )`
# since #280, and every template of theirs calls `saros::hidden_note()` since
# #339. A saros without them stops their chapters with "unused argument" or
# with the check chunk, which says something about the installed saros and
# nothing about the templates. Call this after `skip_unless_renderable()`.
#
# The functions are fetched by name: saros is not in DESCRIPTION, and R CMD
# check warns about a `saros::` call in the tests ("import not declared").
skip_unless_saros_fits_mesos_templates <- function() {
  exports <- getNamespaceExports("saros")
  testthat::skip_if_not(
    "n_range" %in% exports &&
      "crowd" %in% names(formals(getExportedValue("saros", "n_range"))) &&
      "hidden_note" %in% exports,
    "The installed saros has no `n_range(crowd = )` or no `hidden_note()`, which the mesos templates need"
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
                        setup = character(),
                        dep = "b_1, c_1, open_comments",
                        chunk_templates = saros.base::get_chunk_template_defaults(variant),
                        ...) {
  chapter_structure <- suppressMessages(suppressWarnings(
    saros.base::refine_chapter_overview(
      chapter_overview = data.frame(
        chapter = "Ch1", dep = dep, indep = "x1_sex"
      ),
      data = data,
      label_separator = " - ",
      progress = FALSE,
      chunk_templates = chunk_templates
    )
  ))
  suppressMessages(suppressWarnings(saros.base::draft_report(
    data = data,
    chapter_structure = chapter_structure,
    path = path,
    auxiliary_variables = mesos_var,
    ...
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

# The ids of the figure and table blocks of a drafted chapter.
float_ids <- function(chapter) {
  qmd <- readLines(chapter, warn = FALSE)
  sub("^::: [{]#([^}]*)[}].*$", "\\1", grep("^::: [{]#(fig|tbl)-", qmd, value = TRUE))
}

# Renders the chapter of `draft_mesos()`, and gives "rendered" or the error.
render_chapter <- function(path, format = "html") {
  tryCatch(
    {
      withr::with_dir(path, quarto::quarto_render(
        input = "1_Ch1.qmd", output_format = format, quiet = TRUE
      ))
      "rendered"
    },
    error = function(e) conditionMessage(e)
  )
}

# How often `pattern` occurs in `x`, as fixed text.
count_fixed <- function(pattern, x) {
  sum(gregexpr(pattern, x, fixed = TRUE)[[1]] > 0L)
}

# The HTML of one figure or table: Quarto puts each in a `<figure>` of its
# own, with the caption above a table and below a figure. NA when the page has
# no float with that id.
float_html <- function(html, id) {
  start <- regexpr(paste0("id=\"", id, "\""), html, fixed = TRUE)
  if (start < 0L) {
    return(NA_character_)
  }
  rest <- substring(html, start)
  end <- regexpr("</figure>", rest, fixed = TRUE)
  if (end < 0L) NA_character_ else substring(rest, 1L, end - 1L)
}

# The caption of a float after `Figure 1:` or `Table 1:`, with its markup.
float_caption <- function(float) {
  caption <- regmatches(
    float,
    regexpr("(?s)<figcaption[^>]*>.*?</figcaption>", float, perl = TRUE)
  )
  if (length(caption) == 0L) {
    return(NA_character_)
  }
  caption <- sub("</figcaption>$", "", sub("^<figcaption[^>]*>", "", caption))
  trimws(sub("(?s)^.*?(Figure|Table)&nbsp;[0-9]+:", "", caption, perl = TRUE))
}

# The note `saros::hidden_note()` gives when nothing of a figure or table is
# shown. saros is not in DESCRIPTION, so the function is fetched by name.
hidden_note_all <- function() {
  getExportedValue("saros", "global_settings_get")(
    fn_name = "makeme"
  )$translations$hidden_note
}

testthat::test_that("a mesos chapter renders with every template of its variant", {
  # Guards #296. Variant 4's `chr_table` looped over the result of a `makeme()`
  # call for one crowd, which is a data frame and not a list of crowds, so any
  # variant 4 chapter with an open-text variable stopped with "no applicable
  # method for 'group_vars' applied to an object of class "character"". The
  # template had not rendered in any version, and nothing rendered a mesos
  # variant, so nothing said so.
  skip_unless_renderable()
  skip_unless_saros_fits_mesos_templates()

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

    # Nothing in this chapter is hidden, so no note says otherwise (#339).
    # The partial note begins with the text of the full one, less its stop.
    note <- hidden_note_all()
    testthat::expect_true(nzchar(note))
    testthat::expect_false(
      grepl(sub("[.]$", "", note), html, fixed = TRUE),
      info = label
    )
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
  skip_unless_renderable()
  skip_unless_saros_fits_mesos_templates()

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

  # Positive control on the data: everyone in the target answered each
  # variable, so every line that gives N for the target reads the same, and
  # that number is not the N of the others or of everyone.
  in_target <- ex$size == "Large"
  n_target <- sum(in_target)
  for (variable in c("b_1", "c_1", "x1_sex")) {
    testthat::expect_identical(sum(!is.na(ex[[variable]]) & in_target), n_target)
  }
  testthat::expect_false(n_target %in% c(sum(!in_target), nrow(ex)))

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
        withr::with_dir(path, quarto::quarto_render(
          input = "1_Ch1.qmd", quiet = TRUE, metadata = list("keep-md" = TRUE)
        ))
        "rendered"
      },
      error = function(e) conditionMessage(e)
    )
    testthat::expect_identical(rendered, "rendered", info = label)
    html_file <- fs::path(path, "1_Ch1.html")
    testthat::expect_true(fs::file_exists(html_file), info = label)
    if (!fs::file_exists(html_file)) next

    # The lines that give N are those of the target. The tables find the
    # crowd of a tab by its label (#280), and with one crowd left there is
    # one label to find it by. In the markdown Quarto keeps with `keep-md`
    # such a line stands on its own. Variant 2 has four, for the figures and
    # tables of the factor, and variant 4 two more, for the figures of the
    # number.
    md_file <- fs::path(path, "1_Ch1.html.md")
    testthat::expect_true(fs::file_exists(md_file), info = label)
    if (fs::file_exists(md_file)) {
      n_lines <- grep("^N = ", readLines(md_file, warn = FALSE), value = TRUE)
      testthat::expect_gte(length(n_lines), 4L)
      testthat::expect_identical(
        sub("^N = ([0-9]+).*$", "\\1", n_lines),
        rep(as.character(n_target), length(n_lines)),
        info = label
      )
    }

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

testthat::test_that("a mesos chapter shows a note for both crowds when the target group is hidden (#295, #312, #339)", {
  # Guards #295. A crowd below `hide_for_crowd_if_valid_n_below` comes back
  # from `saros::makeme()` as an empty data frame. Variant 3's `cat_plot_html`
  # handed that to `saros::n_range2()`, which takes only a plot, and the
  # chapter stopped.
  #
  # Next to an output for everyone, the others give away a hidden result of
  # the target by subtraction, so saros leaves them out as well: in a call for
  # both crowds, as variants 2 and 4 make, since saros#622, and in a call for
  # the others alone, as variant 3 makes, since saros#649 (#312). Each block
  # then holds the note of #339 and no figure or table.
  skip_unless_renderable()
  skip_unless_saros_fits_mesos_templates()

  # Positive control on the data: the threshold lies between the two crowds,
  # so the target is hidden and the others are not.
  threshold <- 100L
  ex <- saros.base::ex_survey
  valid <- !is.na(ex$b_1)
  testthat::expect_lt(sum(valid & ex$f_uni == mesos_group), threshold)
  testthat::expect_gte(sum(valid & ex$f_uni != mesos_group), threshold)

  # A build of saros 2.0.0.9000 from before saros#649 shows the others in
  # variant 3, under the same version number, so saros is asked.
  makeme <- getExportedValue("saros", "makeme")
  others_follow_target <- !inherits(
    makeme(
      data = ex, dep = b_1, type = "cat_plot_html", crowd = "others",
      mesos_var = "f_uni", mesos_group = mesos_group,
      hide_for_crowd_if_valid_n_below = threshold
    ),
    "ggplot"
  )
  note <- hidden_note_all()

  # A project sets the threshold once, before its chapters. Here it goes in
  # a chunk of its own after the YAML.
  setup <- paste0(
    "saros::global_settings_set(new = list(hide_for_crowd_if_valid_n_below = ",
    threshold, "), fn_name = 'makeme', quiet = TRUE)"
  )

  # Variant 3 last: with a saros from before saros#649 the test stops there.
  for (variant in c(2, 4, 3)) {
    label <- paste("variant", variant)
    path <- withr::local_tempdir()
    chapter <- draft_mesos(path, variant, setup = setup)
    ids <- float_ids(chapter)

    # Positive control on the fixture: figures and tables, and in variant 3
    # blocks of both crowds.
    testthat::expect_gte(length(ids), 5L)
    if (variant == 3) {
      testthat::expect_gt(sum(endsWith(ids, "-target")), 0L)
      testthat::expect_gt(sum(endsWith(ids, "-others")), 0L)
    }

    testthat::expect_identical(render_chapter(path), "rendered", info = label)
    html_file <- fs::path(path, "1_Ch1.html")
    testthat::expect_true(fs::file_exists(html_file), info = label)
    if (!fs::file_exists(html_file)) next
    html <- paste(readLines(html_file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")

    if (variant == 3) {
      testthat::skip_if_not(
        others_follow_target,
        "The installed saros shows the others next to a hidden target: it is older than saros#649"
      )
    }
    for (id in ids) {
      float <- float_html(html, id)
      info <- paste0(label, ", ", id)
      testthat::expect_false(is.na(float), info = info)
      if (is.na(float)) next
      testthat::expect_identical(count_fixed(note, float), 1L, info = info)
    }
    testthat::expect_identical(count_fixed("girafe html-widget", html), 0L, info = label)
    testthat::expect_identical(count_fixed("gt_table", html), 0L, info = label)
  }
})

testthat::test_that("the open answers of the target group are shown when the group is large enough (#311)", {
  # The threshold is compared with the respondents of the group, not with its
  # answers. Variants 2 and 4 listed the answers whatever the threshold was,
  # next to figures that were hidden because the group was too small. Variant 3
  # hid them at any threshold above the number of answers.
  skip_unless_renderable()
  skip_unless_saros_fits_mesos_templates()

  ex <- saros.base::ex_survey
  answered <- !is.na(ex$open_comments)
  answer_ids <- sub("^.*(symbols #[0-9]+)$", "\\1", ex$open_comments[answered])
  from_group <- ex$f_uni[answered] == mesos_group
  size <- sum(ex$f_uni == mesos_group, na.rm = TRUE)
  # Positive control on the data: far fewer answers than respondents, so the
  # two ways to count part at these thresholds.
  testthat::expect_gt(sum(from_group), 1L)
  testthat::expect_lt(sum(from_group), size / 2)

  for (variant in c(2, 3, 4)) {
    # As many respondents as the threshold asks for, and one too few.
    for (threshold in c(size, size + 1L)) {
      info <- paste0("variant ", variant, ", threshold ", threshold)
      path <- withr::local_tempdir()
      chapter <- draft_mesos(
        path, variant,
        dep = "open_comments",
        setup = paste0(
          "saros::global_settings_set(new = list(hide_for_crowd_if_valid_n_below = ",
          threshold, "), fn_name = 'makeme', quiet = TRUE)"
        )
      )
      ids <- float_ids(chapter)
      testthat::expect_length(ids, 1L)
      testthat::expect_identical(render_chapter(path), "rendered", info = info)
      html_file <- fs::path(path, "1_Ch1.html")
      testthat::expect_true(fs::file_exists(html_file), info = info)
      if (!fs::file_exists(html_file)) next
      html <- paste(readLines(html_file, warn = FALSE), collapse = "\n")
      # Positive control: the block of the table is on the page either way.
      # It holds the table when the group is large enough, and the note of
      # #339 in its place when it is not.
      float <- float_html(html, ids[1])
      testthat::expect_false(is.na(float), info = info)
      if (is.na(float)) next
      testthat::expect_identical(
        count_fixed(hidden_note_all(), float), as.integer(threshold > size),
        info = info
      )
      testthat::expect_identical(
        count_fixed("gt_table", float) > 0L, threshold <= size,
        info = info
      )
      shown <- vapply(
        answer_ids,
        function(id) grepl(paste0(id, "(?![0-9])"), html, perl = TRUE),
        logical(1),
        USE.NAMES = FALSE
      )
      testthat::expect_identical(shown, from_group & threshold <= size, info = info)
    }
  }
})

testthat::test_that("a hidden question gets a note in place of its figure or table (#339)", {
  # `saros::makeme()` leaves out what a `hide_for_crowd_if_*` rule hides. A
  # float whose questions were all hidden kept its caption and showed nothing
  # else, so a reader could not tell a hidden result from a broken page. The
  # templates now ask `saros::hidden_note()` what was left out and put its
  # note where the figure or table would have been.
  #
  # The instrument is the HTML of each float, its `<figure>`. A count over the
  # whole page would also pass with every note in one float and none in the
  # others.
  skip_unless_renderable()
  skip_unless_saros_fits_mesos_templates()

  # The text comes from saros, as the templates take it from there. saros is
  # not in DESCRIPTION, so the function is fetched by name.
  settings_get <- getExportedValue("saros", "global_settings_get")
  translations <- settings_get(fn_name = "makeme")$translations
  note_all <- translations$hidden_note
  ex <- saros.base::ex_survey
  label_b_1 <- sub("^.* - ", "", attr(ex$b_1, "label"))
  note_some <- paste0(
    translations$hidden_note_some_prefix, label_b_1,
    translations$hidden_note_some_suffix
  )
  # Positive control on the texts: both are there, and neither holds the
  # other, so a count of one cannot be a count of the other.
  testthat::expect_true(nzchar(note_all) && nzchar(label_b_1))
  testthat::expect_false(grepl(note_all, note_some, fixed = TRUE))
  testthat::expect_false(grepl(note_some, note_all, fixed = TRUE))

  # Everything hidden: a threshold above the size of the whole survey.
  threshold <- nrow(ex) + 1L
  setup_all <- paste0(
    "saros::global_settings_set(new = list(hide_for_crowd_if_valid_n_below = ",
    threshold, "), fn_name = 'makeme', quiet = TRUE)"
  )
  # One question hidden: nobody in the group answered `b_1`, while `b_2` and
  # `b_3` keep their answers.
  ex_some <- ex
  in_group <- ex_some$f_uni == mesos_group
  ex_some$b_1[in_group] <- NA
  testthat::expect_gt(sum(!is.na(ex$b_1[in_group])), 0L)
  testthat::expect_gt(sum(!is.na(ex_some$b_2[in_group])), 0L)
  testthat::expect_gt(sum(!is.na(ex_some$b_3[in_group])), 0L)

  for (variant in c(2, 3, 4)) {
    # All hidden: one note in every float, no figure and no table anywhere,
    # and no N or link to data. Every caption keeps the label of its question,
    # set in italics as the templates write it.
    label <- paste0("variant ", variant, ", all hidden")
    path <- withr::local_tempdir()
    chapter <- draft_mesos(path, variant, setup = setup_all)
    ids <- float_ids(chapter)
    # Positive control on the fixture: figures and tables, with and without
    # an independent variable, and the open answers.
    testthat::expect_gte(length(ids), 7L)
    testthat::expect_identical(render_chapter(path), "rendered", info = label)
    html_file <- fs::path(path, "1_Ch1.html")
    testthat::expect_true(fs::file_exists(html_file), info = label)
    if (fs::file_exists(html_file)) {
      html <- paste(readLines(html_file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
      for (id in ids) {
        float <- float_html(html, id)
        info <- paste0(label, ", ", id)
        testthat::expect_false(is.na(float), info = info)
        if (is.na(float)) next
        testthat::expect_identical(count_fixed(note_all, float), 1L, info = info)
        testthat::expect_match(float_caption(float), "<em>[^<]+</em>", info = info)
        testthat::expect_identical(count_fixed("N = ", float), 0L, info = info)
        testthat::expect_identical(count_fixed(".csv", float), 0L, info = info)
      }
      testthat::expect_identical(count_fixed("gt_table", html), 0L, info = label)
      testthat::expect_identical(count_fixed("girafe html-widget", html), 0L, info = label)
    }

    # One question hidden: the note names it, and the floats still show the
    # other two. In variant 3 only the floats of the target are checked: it
    # asks for each crowd on its own, and what the others show next to a
    # target that is hidden is the subject of the test of a hidden target.
    label <- paste0("variant ", variant, ", one question hidden")
    path <- withr::local_tempdir()
    chapter <- draft_mesos(path, variant, data = ex_some, dep = "b_1, b_2, b_3")
    ids <- float_ids(chapter)
    if (variant == 3) ids <- grep("-target$", ids, value = TRUE)
    testthat::expect_gte(length(ids), 4L)
    testthat::expect_identical(render_chapter(path), "rendered", info = label)
    html_file <- fs::path(path, "1_Ch1.html")
    testthat::expect_true(fs::file_exists(html_file), info = label)
    if (fs::file_exists(html_file)) {
      html <- paste(readLines(html_file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
      testthat::expect_identical(count_fixed(note_all, html), 0L, info = label)
      for (id in ids) {
        float <- float_html(html, id)
        info <- paste0(label, ", ", id)
        testthat::expect_false(is.na(float), info = info)
        if (is.na(float)) next
        testthat::expect_identical(count_fixed(note_some, float), 1L, info = info)
        shown <- if (startsWith(id, "fig-")) "girafe html-widget" else "gt_table"
        testthat::expect_true(count_fixed(shown, float) >= 1L, info = info)
      }
    }
  }

  # In Word, Quarto leaves out a float whose caption is empty, note and all.
  # The captions of variant 3 are made in its chunks, so they are the ones
  # that could come out empty; with everything hidden each float still has
  # its note.
  path <- withr::local_tempdir()
  chapter <- draft_mesos(path, 3, setup = setup_all)
  n_floats <- length(float_ids(chapter))
  testthat::expect_gte(n_floats, 7L)
  testthat::expect_identical(render_chapter(path, "docx"), "rendered")
  docx_file <- fs::path(path, "1_Ch1.docx")
  testthat::expect_true(fs::file_exists(docx_file))
  testthat::skip_if_not(fs::file_exists(docx_file), "The chapter did not render to Word.")
  xml_file <- utils::unzip(docx_file, "word/document.xml", exdir = withr::local_tempdir())
  docx <- paste(readLines(xml_file, warn = FALSE, encoding = "UTF-8"), collapse = "")
  testthat::expect_identical(count_fixed(note_all, docx), n_floats)
})

testthat::test_that("no table cell of a Word chapter ends with a table (#391)", {
  # In Word, Quarto puts each table float in a one-cell table, with the data
  # table nested in that cell. gt writes its Word table as raw XML, and Pandoc
  # adds no paragraph after a raw table as it does after a table of its own.
  # The cell then ended with the table, `</w:tbl><w:bookmarkEnd .../></w:tc>`,
  # where Word requires a paragraph, and Word offered to repair every report
  # with a table. The templates print their tables with `knitr::kable()` in
  # Word now, which Pandoc writes itself.
  #
  # The instrument is the XML of the document: a table followed by nothing
  # but empty elements other than a paragraph before its cell closes. With the
  # gt templates it found such cells in every variant.
  skip_unless_renderable()
  skip_unless_saros_fits_mesos_templates()

  ends_with_table <- "</w:tbl>(<(?!w:p[\\s/>])[^>]*/>)*</w:tc>"
  holds_table <- "<w:tc[ >](?:(?!</w:tc>).)*?<w:tbl[ >]"
  count_perl <- function(pattern, x) {
    sum(gregexpr(pattern, x, perl = TRUE)[[1]] > 0L)
  }

  # Variants 6 and 7 have no tables, only one index figure per instrument.
  for (variant in setdiff(chunk_template_variants(), 6:7)) {
    info <- paste("variant", variant)
    path <- withr::local_tempdir()
    # `params` are only read by the mesos variants; the others ignore them.
    chapter <- draft_mesos(path, variant)
    n_tables <- sum(startsWith(float_ids(chapter), "tbl-"))
    # Positive control on the fixture: every variant has table templates for
    # the factor, the numeric and the open-text variable.
    testthat::expect_gte(n_tables, 2L)
    testthat::expect_identical(render_chapter(path, "docx"), "rendered", info = info)
    docx_file <- fs::path(path, "1_Ch1.docx")
    testthat::expect_true(fs::file_exists(docx_file), info = info)
    if (!fs::file_exists(docx_file)) next
    xml_file <- utils::unzip(docx_file, "word/document.xml", exdir = withr::local_tempdir())
    docx <- paste(readLines(xml_file, warn = FALSE, encoding = "UTF-8"), collapse = "")
    # Positive control on the instrument: each table float is a cell that
    # holds a table, so the cells the check below looks at are there.
    testthat::expect_identical(count_perl(holds_table, docx), n_tables, info = info)
    testthat::expect_identical(count_perl(ends_with_table, docx), 0L, info = info)
  }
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
  # tabs are named by the label, and a caption that found its crowd by a label
  # written into the template would not find it here.
  #
  # Guards #304 and #305 as well, both of them faults of variant 3 that this
  # test used to step around. Its tabs were named `Target` and `Others`
  # whatever the labels were set to, and the line under its tables began with
  # a bare number. Every tab now has to carry one of the two labels set here,
  # and a line counts as a caption only when it begins with `N = `.
  skip_unless_renderable()
  skip_unless_saros_fits_mesos_templates()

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
  crowd_of_heading <- stats::setNames(names(labels), labels)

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
      } else if (grepl("^N = [0-9]+, \\[", line)) {
        captions[[length(captions) + 1L]] <- data.frame(
          by_sex = grepl("x1-sex", block, fixed = TRUE),
          heading = heading,
          n = as.integer(sub("^N = ([0-9]+), .*$", "\\1", line))
        )
      }
    }
    # Positive control on the output: a table with and one without the
    # independent variable, each for two crowds.
    testthat::expect_length(captions, 4L)
    if (length(captions) == 0L) next
    captions <- do.call(rbind, captions)
    testthat::expect_identical(sum(captions$by_sex), 2L, info = label)
    # Each label names the tab of two tables, in every variant.
    testthat::expect_identical(
      sort(captions$heading), sort(rep(unname(labels), 2L)),
      info = label
    )

    for (i in seq_len(nrow(captions))) {
      if (!captions$heading[i] %in% labels) next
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

testthat::test_that("the pages of a mesos project render, each with its own group (#275, #276, #324)", {
  # The whole way: draft_report(), setup_mesos(), Quarto. Each step had tests
  # of its own, and no page came out at the end. The include paths went in
  # circles (#276), `params` was in `_metadata.yml`, which knitr does not read
  # (#275), and a second run of setup_mesos() moved the data path (#324).
  skip_unless_renderable()
  skip_unless_saros_fits_mesos_templates()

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

## Display rules (#335) --------------------------------------------------------

# An end section for the chapter that prints, at the end of the render, the
# threshold saros holds for makeme() and the number of rows of a table of a_1
# and a_2. It goes through glue, hence `{{r}}`.
display_rules_probe <- function(envir = parent.frame()) {
  file <- withr::local_tempfile(fileext = ".qmd", .local_envir = envir)
  writeLines(c(
    "```{{r}}",
    "#| label: probe-display-rules",
    "#| results: asis",
    "probe_s <- saros::global_settings_get(fn_name = 'makeme')$hide_for_crowd_if_valid_n_below",
    "probe_rows <- nrow(saros::makeme(data = data_1_Ch1, dep = c(a_1, a_2), type = 'cat_table_html'))",
    "cat('PROBE-',",
    "  if (is.null(probe_s)) 'none' else paste0(names(probe_s), '=', format(probe_s, scientific = FALSE, trim = TRUE), collapse = ','),",
    "  '-ROWS-', probe_rows, '-END', sep = '')",
    "```"
  ), file)
  file
}

# What the probe printed: the threshold and the rows, or NA when the page has
# no probe.
probe_result <- function(html_file) {
  html <- paste(readLines(html_file, warn = FALSE), collapse = "\n")
  found <- regmatches(html, regexec("PROBE-([^<]*?)-ROWS-([0-9]+)-END", html))[[1]]
  if (length(found) < 3) {
    return(list(threshold = NA_character_, rows = NA_integer_))
  }
  list(threshold = found[2], rows = as.integer(found[3]))
}

hide_a_1_lines <- c(
  "makeme:",
  "  hide_for_crowd_if_valid_n_below:",
  "    default: 0",
  "    variables:",
  "      a_1: 100000",
  "profiles:",
  "  internal:",
  "    makeme:",
  "      hide_for_crowd_if_valid_n_below: 1"
)

testthat::test_that("a chapter follows the display rules file when it renders: the file as it is then, and the Quarto profile (#335)", {
  skip_unless_renderable()
  skip_unless_saros_thresholds_by_variable()
  withr::local_envvar(QUARTO_PROFILE = NA, QUARTO_PROJECT_DIR = NA)
  probe <- display_rules_probe()
  render <- function(path) {
    withr::with_dir(path, quarto::quarto_render(input = "1_Ch1.qmd", quiet = TRUE))
    probe_result(fs::path(path, "1_Ch1.html"))
  }

  # Positive control: a chapter without the file shows both questions, with the
  # threshold saros starts with. The values below differ from it, so that each
  # shows the file was read.
  plain <- withr::local_tempdir()
  draft_minimal(plain, chapter_qmd_end_section_filepath = probe)
  shown <- render(plain)
  testthat::expect_identical(shown$threshold, "=0")
  testthat::expect_gte(shown$rows, 2L)

  path <- withr::local_tempdir()
  rules <- fs::path(path, "display_rules.yaml")
  writeLines(hide_a_1_lines, rules)
  draft_minimal(path, display_rules = rules, chapter_qmd_end_section_filepath = probe)
  hidden <- render(path)
  testthat::expect_identical(hidden$threshold, "a_1=100000,=0")
  testthat::expect_lt(hidden$rows, shown$rows)
  # The chapter still shows a_2.
  html <- paste(readLines(fs::path(path, "1_Ch1.html"), warn = FALSE), collapse = "\n")
  testthat::expect_match(html, "id=\"fig-", fixed = TRUE)

  # A change to the file reaches the chapter without drafting it again.
  writeLines(c("makeme:", "  hide_for_crowd_if_valid_n_below: 2"), rules)
  changed <- render(path)
  testthat::expect_identical(changed$threshold, "=2")
  testthat::expect_identical(changed$rows, shown$rows)

  # The profile of the render replaces the threshold.
  writeLines(hide_a_1_lines, rules)
  internal <- withr::with_envvar(c(QUARTO_PROFILE = "internal"), render(path))
  testthat::expect_identical(internal$threshold, "=1")
  testthat::expect_identical(internal$rows, shown$rows)
})

testthat::test_that("the pages of a mesos project find the display rules file from the project root (#335)", {
  # The pages are three folders below the chapter, so a path taken from the
  # folder of the page would not find the file.
  skip_unless_renderable()
  skip_unless_saros_thresholds_by_variable()
  withr::local_envvar(QUARTO_PROFILE = NA, QUARTO_PROJECT_DIR = NA)

  groups <- c("Uni of A", "Uni of B")
  root <- withr::local_tempdir()
  cat("project:\n  type: website\n", file = fs::path(root, "_quarto.yml"))
  fs::dir_create(fs::path(root, "settings"))
  rules <- fs::path(root, "settings", "display_rules.yaml")
  writeLines(hide_a_1_lines, rules)
  draft_minimal(root, display_rules = rules, chapter_qmd_end_section_filepath = display_rules_probe())

  source_file <- fs::path(root, "_1_Ch1.qmd")
  fs::file_move(fs::path(root, "1_Ch1.qmd"), source_file)
  testthat::expect_true(any(grepl("read_display_rules('settings/display_rules.yaml',", readLines(source_file, warn = FALSE), fixed = TRUE)))
  fs::file_delete(fs::dir_ls(root, type = "file", regexp = "/[^_/][^/]*[.]qmd$"))
  suppressMessages(saros.base::setup_mesos(
    main_directory = root, files_to_process = source_file,
    mesos_var_subfolder = "Rapport", mesos_df = list(data.frame(f_uni = groups))
  ))

  rendered <- tryCatch(
    {
      withr::with_dir(root, quarto::quarto_render(as_job = FALSE, quiet = TRUE))
      "rendered"
    },
    error = function(e) conditionMessage(e)
  )
  testthat::expect_identical(rendered, "rendered")
  for (group in c("Uni_of_A", "Uni_of_B")) {
    html_file <- fs::path(root, "_site", "f_uni", "Rapport", group, "1_Ch1.html")
    testthat::expect_true(fs::file_exists(html_file), info = group)
    if (!fs::file_exists(html_file)) next
    testthat::expect_identical(probe_result(html_file)$threshold, "a_1=100000,=0", info = group)
  }
})

testthat::test_that("a page gets 96 dpi in HTML and 800 in Word from the same front matter (#408)", {
  testthat::skip_on_cran()
  testthat::skip_if_not_installed("quarto")
  quarto <- tryCatch(quarto::quarto_path(), error = function(e) NULL)
  testthat::skip_if(is.null(quarto) || !nzchar(quarto), "Quarto CLI not found")
  local_package_under_test()
  withr::local_envvar(QUARTO_PROFILE = NA, QUARTO_PROJECT_DIR = NA)

  # Quarto decides which of the two values goes before the other, so the page
  # writes down the one that knitr got.
  path <- withr::local_tempdir()
  writeLines(
    c(
      saros.base:::process_yaml(title = "T"),
      "```{r}",
      'writeLines(as.character(knitr::opts_chunk$get("dpi")), paste0(knitr::pandoc_to(), ".txt"))',
      "```"
    ),
    fs::path(path, "page.qmd")
  )
  for (format in c("html", "docx")) {
    withr::with_dir(path, quarto::quarto_render(
      input = "page.qmd", output_format = format, quiet = TRUE
    ))
  }
  testthat::expect_identical(readLines(fs::path(path, "html.txt")), "96")
  testthat::expect_identical(readLines(fs::path(path, "docx.txt")), "800")
})

################################################################################

################################################################################
# Sections as tabs, and collapsible sections (#50, #72)

# What each section, tab and collapsible section of a page is in: a table with
# `what` and `within`.
page_nesting <- function(html) {
  html <- gsub("(?s)<(script|style)\\b.*?</\\1>", "", html, perl = TRUE)
  tags <- regmatches(html, gregexpr("</?(section|div|details|main)\\b[^>]*>", html, perl = TRUE))[[1]]
  kinds <- "\\b(level[0-9]|tab-pane|panel-tabset|saros-collapsible(?!-))\\b"
  open <- character()
  what <- within <- character()
  for (tag in tags) {
    if (startsWith(tag, "</")) {
      open <- utils::head(open, -1)
      next
    }
    kind <- if (startsWith(tag, "<main")) "main" else regmatches(tag, regexpr(kinds, tag, perl = TRUE))
    if (length(kind) > 0) {
      what <- c(what, kind)
      within <- c(within, utils::tail(c("", open[nzchar(open)]), 1))
    }
    open <- c(open, if (length(kind) > 0) kind else "")
  }
  data.frame(what = what, within = within)
}
tab_texts <- function(html) {
  tabs <- regmatches(html, gregexpr("(?s)<a [^>]*role=\"tab\"[^>]*>.*?</a>", html, perl = TRUE))[[1]]
  trimws(gsub("<[^>]+>", "", tabs))
}

testthat::test_that("tabs and collapsible sections hold all figures and tables of a chapter (#50, #72)", {
  skip_unless_renderable()
  path <- withr::local_tempdir()
  chapter <- draft_mesos(
    path, 1,
    dep = "b_1, open_comments",
    tabset_heading_for_group = ".variable_label_prefix_dep",
    collapsible_heading_for_group = ".variable_name_indep"
  )
  floats <- float_ids(chapter)
  testthat::expect_length(floats, 5L)
  testthat::expect_identical(render_chapter(path), "rendered")
  html <- paste(readLines(fs::path(path, "1_Ch1.html"), warn = FALSE, encoding = "UTF-8"), collapse = "\n")

  for (id in floats) testthat::expect_false(is.na(float_html(html, id)), info = id)
  testthat::expect_identical(
    tab_texts(html), c("How much do you like living in", "Do you have any comments to the survey?")
  )
  # Results without an independent variable have no heading, so their
  # collapsible section is in the tab itself
  nesting <- page_nesting(html)
  testthat::expect_identical(nesting$within[nesting$what == "tab-pane"], rep("panel-tabset", 2))
  testthat::expect_setequal(nesting$within[nesting$what == "saros-collapsible"], c("tab-pane", "level3"))
  testthat::expect_identical(sum(nesting$what == "saros-collapsible"), 3L)
})

testthat::test_that("a chapter stays in one piece when its collapsible sections have sub-headings (#72)", {
  skip_unless_renderable()
  path <- withr::local_tempdir()
  draft_mesos(
    path, 1,
    dep = "b_1, c_1, open_comments",
    collapsible_heading_for_group = ".variable_label_prefix_dep"
  )
  testthat::expect_identical(render_chapter(path), "rendered")
  html <- paste(readLines(fs::path(path, "1_Ch1.html"), warn = FALSE), collapse = "\n")
  # Without a div of its own for the content, `</details>` ended the element of
  # the chapter too, and the second and third question stood outside it
  nesting <- page_nesting(html)
  testthat::expect_identical(nesting$within[nesting$what == "level2"], rep("level1", 3))
  testthat::expect_identical(nesting$within[nesting$what == "level3"], rep("saros-collapsible", 2))
})

testthat::test_that("the tabs of a mesos chapter can be in tabs (#50)", {
  skip_unless_renderable()
  skip_unless_saros_fits_mesos_templates()
  path <- withr::local_tempdir()
  chapter <- draft_mesos(
    path, 2,
    dep = "b_1, open_comments",
    tabset_heading_for_group = ".variable_name_indep"
  )
  testthat::expect_identical(render_chapter(path), "rendered")
  html <- paste(readLines(fs::path(path, "1_Ch1.html"), warn = FALSE), collapse = "\n")
  for (id in float_ids(chapter)) testthat::expect_false(is.na(float_html(html, id)), info = id)
  tabs <- tab_texts(html)
  testthat::expect_identical(sum(tabs %in% c("All", "Gender")), 2L)
  # A figure and a table in each of the two tabs, for two crowds each
  testthat::expect_identical(c(sum(tabs == "Target"), sum(tabs == "Others")), c(4L, 4L))
  nesting <- page_nesting(html)
  testthat::expect_identical(sum(nesting$what == "panel-tabset" & nesting$within == "tab-pane"), 4L)
})

testthat::test_that("a Word chapter shows the content of tabs and collapsible sections, and no more (#50, #72)", {
  skip_unless_renderable()
  path <- withr::local_tempdir()
  chapter <- draft_mesos(
    path, 1,
    dep = "b_1, open_comments",
    tabset_heading_for_group = ".variable_name_indep",
    collapsible_heading_for_group = c(".variable_label_prefix_dep", ".template_name")
  )
  floats <- float_ids(chapter)
  testthat::expect_identical(render_chapter(path, "docx"), "rendered")
  dir <- withr::local_tempdir()
  zip::unzip(fs::path(path, "1_Ch1.docx"), exdir = dir)
  xml <- paste(readLines(file.path(dir, "word", "document.xml"), warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  testthat::expect_identical(count_fixed("<pic:pic", xml), sum(startsWith(floats, "fig-")))
  text <- gsub("<[^>]+>", "|", xml)
  testthat::expect_match(text, "|All|", fixed = TRUE)
  testthat::expect_match(text, "|Gender|", fixed = TRUE)
  # The lines to click on
  testthat::expect_no_match(text, "Show or hide", fixed = TRUE)
  testthat::expect_no_match(text, "|Answers|", fixed = TRUE)
})

# NIFU-NO/saros.base#206. Quarto leaves out every figure with a label that is
# not a single image, and so all figures of this chapter, without an error.
testthat::test_that("a mesos chapter rendered with saros-pptx has all its figures (#206)", {
  skip_unless_renderable()
  skip_unless_saros_fits_mesos_templates()
  path <- withr::local_tempdir()
  chapter <- draft_mesos(path, variant = 4)
  write_pptx_format(path)
  # Positive control: a chapter with figures, each for two crowds
  n_figures <- sum(startsWith(float_ids(chapter), "fig-"))
  testthat::expect_gt(n_figures, 0L)

  testthat::expect_identical(render_chapter(path, "saros-pptx"), "rendered")
  slides <- slides_of(file.path(path, "1_Ch1.pptx"))
  testthat::expect_identical(sum(slides$pictures), 2L * n_figures)
  with_picture <- slides[slides$pictures > 0, ]
  testthat::expect_true(all(with_picture$pictures == 1L))
  testthat::expect_true(all(grepl("\u2013 (Target|Others)$", with_picture$title)))
})

################################################################################

testthat::test_that("the indices of variants 6 and 7 render with the mean of the questions", {
  skip_unless_renderable()
  testthat::skip_if_not(
    "add_index" %in% getNamespaceExports("saros"),
    "The installed saros has no `add_index()`, which the templates of indices need"
  )
  data <- saros.base::ex_survey
  # The index by hand: the average of p_1 and p_2 turned around, for those who
  # have answered one of them
  answers <- cbind(as.numeric(data$p_1), 5 - as.numeric(data$p_2))
  index <- rowMeans(answers, na.rm = TRUE)
  group <- data$f_uni == mesos_group
  indices <- data.frame(
    index = "Party index", variable = c("p_1", "p_2"), reverse = c(FALSE, TRUE)
  )

  for (variant in 6:7) {
    path <- withr::local_tempdir()
    structure <- suppressMessages(saros.base::refine_chapter_overview(
      data.frame(chapter = "Ch1", dep = "p_1:p_2, b_1"),
      data = data, progress = FALSE, indices = indices,
      chunk_templates = saros.base::get_chunk_template_defaults(variant)
    ))
    suppressMessages(saros.base::draft_report(
      data = data, chapter_structure = structure, path = path,
      auxiliary_variables = "f_uni"
    ))
    chapter <- fs::path(path, "1_Ch1.qmd")
    qmd <- readLines(chapter, warn = FALSE)
    writeLines(append(qmd, c(
      "params:", "  mesos_var: f_uni", paste0("  mesos_group: '", mesos_group, "'")
    ), 1L), chapter)

    testthat::expect_identical(render_chapter(path), "rendered", info = variant)
    html <- paste(readLines(fs::path(path, "1_Ch1.html"), warn = FALSE), collapse = "\n")
    shown <- if (variant == 6) {
      list(index)
    } else {
      list(index[group %in% TRUE], index[!group %in% TRUE])
    }
    for (x in shown) {
      testthat::expect_match(
        html, sprintf("Mean: %.2f", mean(x, na.rm = TRUE)),
        fixed = TRUE, info = variant
      )
    }
    # One figure, for the index and not for its questions or the single one
    testthat::expect_identical(count_fixed("<figcaption", html), 1L, info = variant)
    testthat::expect_match(
      html, "Average of 2 questions, from 1 (Strongly disagree) to 4 (Strongly agree).",
      fixed = TRUE, info = variant
    )
  }
})

# Drafts a chapter with interactive tables, and gives the ids of these.
draft_interactive <- function(path, variant) {
  chapter <- draft_mesos(
    path, variant,
    dep = "b_1, open_comments",
    chunk_templates = saros.base::make_tables_interactive(saros.base::get_chunk_template_defaults(variant))
  )
  grep("^tbl-", float_ids(chapter), value = TRUE)
}

# test-make_tables_interactive.R looks at the text of all variants. These are the
# three ways in which their chunks print a table: on its own, from
# knitr::knit_child(), and in a chunk for each tab.
for (variant in 1:3) {
  testthat::test_that(paste0("the tables of variant ", variant, " are interactive in HTML (#258)"), {
    skip_unless_renderable()
    if (variant > 1) skip_unless_saros_fits_mesos_templates()
    path <- withr::local_tempdir()
    tables <- draft_interactive(path, variant)
    testthat::expect_gt(length(tables), 0L)
    testthat::expect_identical(render_chapter(path), "rendered")
    html <- paste(readLines(fs::path(path, "1_Ch1.html"), warn = FALSE), collapse = "\n")
    for (table in tables) {
      # A widget in place of each table, and not beside it
      float <- float_html(html, table)
      testthat::expect_gt(count_fixed("reactable html-widget", float), 0L)
      testthat::expect_identical(count_fixed("<table", float), 0L, info = table)
    }
  })
}

testthat::test_that("a chapter with interactive tables renders to Typst (#258)", {
  # gt makes a widget for Typst and PowerPoint too, which stops the rendering:
  # "Functions that produce HTML output found in document targeting typst output"
  skip_unless_renderable()
  path <- withr::local_tempdir()
  testthat::expect_gt(length(draft_interactive(path, 1)), 0L)
  testthat::expect_identical(render_chapter(path, "typst"), "rendered")
})
