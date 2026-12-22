# mesos_df_from_data(), and the groups setup_mesos() and
# setup_mesos_structure() leave out (#211).

# The messages, each on one line: cli wraps them at the width of the console.
left_out_messages <- function(expr) {
  msgs <- testthat::capture_messages(expr)
  gsub("\\s+", " ", trimws(msgs))
}

survey_data <- function() {
  d <- data.frame(
    school = factor(
      c("Ashby", "Ashby", "Ashby", "Brook", NA, "", "Cole", "Cole"),
      levels = c("Ashby", "Brook", "Cole", "Dale", "")
    ),
    school_abbr = c("ASH", "ASH", "ASH", "BRK", NA, "", "COL", "COL"),
    region = c("North", "North", "South", "South", "South", NA, "West", "North"),
    stringsAsFactors = FALSE
  )
  attr(d$school, "label") <- "School name"
  d
}

testthat::test_that("mesos_df_from_data() keeps the groups with at least min_n respondents", {
  res <- suppressMessages(
    saros.base::mesos_df_from_data(survey_data(), c("school", "region"), min_n = 2)
  )
  testthat::expect_named(res, c("mesos_df", "left_out", "groups"))
  testthat::expect_named(res$mesos_df, c("school", "region"))
  # The groups in the order of the factor levels, or of first appearance.
  testthat::expect_identical(as.vector(res$mesos_df$school$school), c("Ashby", "Cole"))
  testthat::expect_identical(res$mesos_df$region$region, c("North", "South"))
  testthat::expect_identical(attr(res$mesos_df$school$school, "label"), "School name")
  testthat::expect_null(attr(res$mesos_df$region$region, "label"))

  testthat::expect_identical(res$left_out, data.frame(
    mesos_var = c("school", "school", "school", "region", "region"),
    group = c("Brook", "Dale", NA, "West", NA),
    n = c(1L, 0L, 2L, 1L, 1L),
    reason = c(
      "fewer than 2 respondents", "fewer than 2 respondents", "no group name (NA or empty)",
      "fewer than 2 respondents", "no group name (NA or empty)"
    ),
    stringsAsFactors = FALSE
  ))
})

testthat::test_that("mesos_df_from_data() says which groups it leaves out, and why", {
  msgs <- left_out_messages(
    saros.base::mesos_df_from_data(survey_data(), c("school", "region"), min_n = 2)
  )
  testthat::expect_identical(msgs, c(
    "Left out 2 groups of `school` with fewer than 2 respondents: Brook (1) and Dale (0).",
    "Left out 2 respondents with no group name (NA or empty) in `school`.",
    "Left out 1 group of `region` with fewer than 2 respondents: West (1).",
    "Left out 1 respondent with no group name (NA or empty) in `region`."
  ))

  # With min_n = 1, only the groups no one has, and the rows with no group.
  res <- NULL
  msgs <- left_out_messages(
    res <- saros.base::mesos_df_from_data(survey_data(), c("school", "region"))
  )
  testthat::expect_identical(as.vector(res$mesos_df$school$school), c("Ashby", "Brook", "Cole"))
  testthat::expect_identical(res$mesos_df$region$region, c("North", "South", "West"))
  testthat::expect_identical(msgs, c(
    "Left out 1 group of `school` with no respondents: Dale (0).",
    "Left out 2 respondents with no group name (NA or empty) in `school`.",
    "Left out 1 respondent with no group name (NA or empty) in `region`."
  ))

  # Nothing to leave out: no message, and a left_out with no rows but the
  # same columns.
  d <- data.frame(region = c("North", "South"))
  testthat::expect_silent(res <- saros.base::mesos_df_from_data(d, "region"))
  testthat::expect_identical(nrow(res$left_out), 0L)
  testthat::expect_named(res$left_out, c("mesos_var", "group", "n", "reason"))
})

testthat::test_that("mesos_df_from_data() takes the abbreviation of each group from abbreviation_vars", {
  res <- suppressMessages(saros.base::mesos_df_from_data(
    survey_data(), c("school", "region"),
    abbreviation_vars = c(school = "school_abbr"), min_n = 2
  ))
  testthat::expect_identical(names(res$mesos_df$school), c("school", "school_abbr"))
  testthat::expect_identical(res$mesos_df$school$school_abbr, c("ASH", "COL"))
  testthat::expect_identical(names(res$mesos_df$region), "region")

  # A group with two abbreviations stops, naming the group.
  d <- survey_data()
  d$school_abbr[2] <- "ASB"
  err <- testthat::expect_error(saros.base::mesos_df_from_data(
    d, "school", abbreviation_vars = c(school = "school_abbr"), min_n = 2
  ), "one abbreviation")
  testthat::expect_match(conditionMessage(err), "Ashby", fixed = TRUE)

  # Positive control: the same data without the second abbreviation goes through.
  testthat::expect_no_error(suppressMessages(saros.base::mesos_df_from_data(
    survey_data(), "school", abbreviation_vars = c(school = "school_abbr"), min_n = 2
  )))
})

testthat::test_that("mesos_df_from_data() stops on arguments it cannot use", {
  d <- survey_data()
  testthat::expect_error(saros.base::mesos_df_from_data(list(a = 1), "a"), "must be a data frame")
  testthat::expect_error(saros.base::mesos_df_from_data(d, "unit"), "has no column")
  testthat::expect_error(saros.base::mesos_df_from_data(d, c("school", "school")), "each once")
  testthat::expect_error(saros.base::mesos_df_from_data(d, character()), "one or more columns")
  for (min_n in list(0, 1.5, NA, "2", c(1, 2), Inf)) {
    testthat::expect_error(saros.base::mesos_df_from_data(d, "school", min_n = min_n), "whole number", info = deparse(min_n))
  }
  testthat::expect_error(
    saros.base::mesos_df_from_data(d, "school", abbreviation_vars = c(region = "school_abbr")),
    "not in `mesos_vars`"
  )
  testthat::expect_error(
    saros.base::mesos_df_from_data(d, "school", abbreviation_vars = c(school = "abbr")),
    "has no column"
  )
  testthat::expect_error(
    saros.base::mesos_df_from_data(d, "school", abbreviation_vars = "school_abbr"),
    "named character vector"
  )

  # Codes with value labels would name the groups by the codes.
  d$coded <- structure(c(1, 1, 1, 2, 2, 2, 3, 3), labels = c(A = 1, B = 2, C = 3),
                       class = c("haven_labelled", "vctrs_vctr", "double"))
  testthat::expect_error(saros.base::mesos_df_from_data(d, "coded"), "as_factor")
  d$number <- 1:8
  testthat::expect_error(saros.base::mesos_df_from_data(d, "number"), "character or factor")

  # No group large enough stops, rather than giving a mesos variable with no
  # groups.
  testthat::expect_error(saros.base::mesos_df_from_data(d, "region", min_n = 10), "No group of `region`")
})

testthat::test_that("the groups from mesos_df_from_data() get folders in setup_mesos(), the others none", {
  path <- withr::local_tempdir()
  writeLines(c("---", "title: Chapter", "---"), fs::path(path, "_1_chapter.qmd"))
  groups <- suppressMessages(saros.base::mesos_df_from_data(
    survey_data(), c("school", "region"),
    abbreviation_vars = c(school = "school_abbr"), min_n = 2
  ))
  msgs <- withr::with_dir(path, left_out_messages(
    out <- saros.base::setup_mesos(
      main_directory = character(),
      files_to_process = "_1_chapter.qmd",
      mesos_df = groups$mesos_df,
      read_syntax_pattern = NULL,
      read_syntax_replacement = NULL
    )
  ))
  testthat::expect_identical(sort(list.dirs(fs::path(path, "school"), recursive = FALSE, full.names = FALSE)), c("ASH", "COL"))
  testthat::expect_identical(sort(list.dirs(fs::path(path, "region"), recursive = FALSE, full.names = FALSE)), c("North", "South"))
  # setup_mesos() has nothing more to leave out.
  testthat::expect_identical(msgs, character())
  testthat::expect_identical(nrow(out$left_out), 0L)
})

testthat::test_that("setup_mesos() says how many rows of mesos_df it leaves out with no group name (#369)", {
  path <- withr::local_tempdir()
  writeLines(c("---", "title: Chapter", "---"), fs::path(path, "_1_chapter.qmd"))
  # NA, "" and spaces alone are no group name. setup_mesos() left out NA only,
  # and made groups `unnamed` and `unnamed_1` of the others (#369).
  mesos_df <- list(
    data.frame(region = c("North", NA, "South", NA, "", "   ")),
    data.frame(school = c("Ashby", "Brook")),
    data.frame(unit = c(NA, "U1", "\t"))
  )
  msgs <- withr::with_dir(path, left_out_messages(
    out <- saros.base::setup_mesos(
      main_directory = character(),
      files_to_process = "_1_chapter.qmd",
      mesos_df = mesos_df,
      read_syntax_pattern = NULL,
      read_syntax_replacement = NULL
    )
  ))
  testthat::expect_identical(msgs, c(
    "Left out 4 rows with no group name (NA or empty) in `region`.",
    "Left out 2 rows with no group name (NA or empty) in `unit`."
  ))
  testthat::expect_identical(out$left_out, data.frame(
    mesos_var = c("region", "unit"), group = NA_character_, n = c(4L, 2L),
    reason = "no group name (NA or empty)", stringsAsFactors = FALSE
  ))
  testthat::expect_identical(out$files_renamed, "_1_chapter.qmd")
  # Positive control: the rows kept got their folders, and only they.
  testthat::expect_identical(sort(list.dirs(fs::path(path, "region"), recursive = FALSE, full.names = FALSE)), c("North", "South"))
  testthat::expect_identical(list.dirs(fs::path(path, "unit"), recursive = FALSE, full.names = FALSE), "U1")
})

testthat::test_that("with an abbreviation column, a row with no group name goes with its abbreviation (#369)", {
  path <- withr::local_tempdir()
  writeLines(c("---", "title: Chapter", "---"), fs::path(path, "_1_chapter.qmd"))
  mesos_df <- list(data.frame(region = c("North", "", "South", "  "), abbr = c("N", "E", "S", "W")))
  msgs <- withr::with_dir(path, left_out_messages(
    out <- saros.base::setup_mesos(
      main_directory = character(),
      files_to_process = "_1_chapter.qmd",
      mesos_df = mesos_df,
      read_syntax_pattern = NULL,
      read_syntax_replacement = NULL
    )
  ))
  testthat::expect_identical(msgs, "Left out 2 rows with no group name (NA or empty) in `region`.")
  testthat::expect_identical(sort(list.dirs(fs::path(path, "region"), recursive = FALSE, full.names = FALSE)), c("N", "S"))
  # Each group kept its own abbreviation.
  meta <- yaml::read_yaml(fs::path(path, "region", "S", "_metadata.yml"))
  testthat::expect_identical(meta$params$mesos_group, "South")
})

testthat::test_that("mesos_df_from_data(), setup_mesos() and setup_mesos_structure() agree on what is no group name (#369)", {
  names <- c("North", NA, "", "   ", "\t", "South", "North East")
  kept <- c("North", "South", "North East")

  # mesos_df_from_data(): the groups of the data, with two respondents each.
  d <- data.frame(region = rep(names, each = 2), stringsAsFactors = FALSE)
  groups <- suppressMessages(saros.base::mesos_df_from_data(d, "region", min_n = 1))
  testthat::expect_setequal(groups$mesos_df[[1]]$region, kept)

  # The groups written by the other two, read from the _metadata.yml of each
  # group folder.
  written_groups <- function(path) {
    files <- list.files(fs::path(path, "region"), pattern = "^_metadata\\.yml$", recursive = TRUE, full.names = TRUE)
    files <- files[dirname(files) != fs::path(path, "region")]
    vapply(files, function(f) yaml::read_yaml(f)$params$mesos_group, character(1), USE.NAMES = FALSE)
  }
  path <- withr::local_tempdir()
  writeLines(c("---", "title: Chapter", "---"), fs::path(path, "_1_chapter.qmd"))
  withr::with_dir(path, suppressMessages(saros.base::setup_mesos(
    main_directory = character(), files_to_process = "_1_chapter.qmd",
    mesos_df = list(data.frame(region = names)),
    read_syntax_pattern = NULL, read_syntax_replacement = NULL
  )))
  testthat::expect_setequal(written_groups(path), kept)

  for (form in list(list(region = names), list(data.frame(region = names)))) {
    path <- withr::local_tempdir()
    writeLines(c("---", "title: Chapter", "---"), fs::path(path, "_1_chapter.qmd"))
    out <- suppressMessages(saros.base::setup_mesos_structure(
      main_directory = path, files_to_process = fs::path(path, "_1_chapter.qmd"),
      mesos_groups = form, read_syntax_pattern = NULL
    ))
    testthat::expect_setequal(written_groups(path), kept)
    testthat::expect_identical(out$left_out$n, 4L)
  }
})

testthat::test_that("setup_mesos_structure() says how many group names it leaves out, whatever the form of mesos_groups", {
  run <- function(mesos_groups) {
    path <- withr::local_tempdir(.local_envir = parent.frame())
    writeLines(c("---", "title: Chapter", "---"), fs::path(path, "_1_chapter.qmd"))
    out <- NULL
    msgs <- left_out_messages(out <- saros.base::setup_mesos_structure(
      main_directory = path,
      files_to_process = fs::path(path, "_1_chapter.qmd"),
      mesos_groups = mesos_groups,
      read_syntax_pattern = NULL
    ))
    list(msgs = grep("^Left out", msgs, value = TRUE), out = out, path = path)
  }

  # A named list: the values of a vector.
  res <- run(list(region = c("North", NA, "", "South", "  "), school = "Ashby"))
  testthat::expect_identical(res$msgs, "Left out 3 values with no group name (NA or empty) in `region`.")
  testthat::expect_identical(res$out$left_out, data.frame(
    mesos_var = "region", group = NA_character_, n = 3L,
    reason = "no group name (NA or empty)", stringsAsFactors = FALSE
  ))
  testthat::expect_identical(sort(list.dirs(fs::path(res$path, "region"), recursive = FALSE, full.names = FALSE)), c("North", "South"))

  # A data frame: the values of each column.
  res <- run(data.frame(region = c("North", NA, "South"), school = c("Ashby", "Brook", "")))
  testthat::expect_identical(res$msgs, c(
    "Left out 1 value with no group name (NA or empty) in `region`.",
    "Left out 1 value with no group name (NA or empty) in `school`."
  ))
  testthat::expect_identical(res$out$left_out$n, c(1L, 1L))

  # The data frames that setup_mesos() takes: rows.
  res <- run(list(data.frame(region = c("North", NA, "South", "")), data.frame(school = "Ashby")))
  testthat::expect_identical(res$msgs, "Left out 2 rows with no group name (NA or empty) in `region`.")
  testthat::expect_identical(res$out$left_out$mesos_var, "region")

  # Nothing left out: no message, and no rows.
  res <- run(list(region = c("North", "South")))
  testthat::expect_identical(res$msgs, character())
  testthat::expect_identical(nrow(res$out$left_out), 0L)
  testthat::expect_named(res$out$left_out, c("mesos_var", "group", "n", "reason"))
})
