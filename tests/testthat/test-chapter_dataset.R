# GH #394. By default every chapter loads the whole dataset, saved once in the
# report folder. With a dataset for each chapter, holding only the columns of
# that chapter, a setting that names a variable of another chapter stopped the
# chapter in saros. The dataset for each chapter stays, with
# `chapter_dataset = "chapter"`.

draft_two_chapters <- function(path, ...) {
  chapter_structure <- suppressMessages(suppressWarnings(
    saros.base::refine_chapter_overview(
      chapter_overview = data.frame(
        chapter = c("Ch1", "Ch2"), dep = c("a_1", "b_1"), indep = ""
      ),
      data = saros.base::ex_survey,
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

# The chapter files, without the index and the combined report.
chapter_names <- function(path) {
  qmd <- list.files(path, pattern = "[.]qmd$")
  sub("[.]qmd$", "", setdiff(qmd, c("index.qmd", "report.qmd")))
}

# The lines of all the .qmd files that read data.
data_reads <- function(path) {
  qmd <- list.files(path, pattern = "[.]qmd$", full.names = TRUE)
  unlist(lapply(qmd, function(f) {
    grep("readRDS(", readLines(f, warn = FALSE), fixed = TRUE, value = TRUE)
  }))
}

# The data a chapter loads, by running its own line in the report folder.
load_chapter_data <- function(path, chapter) {
  line <- grep(paste0("^data_", chapter, " <- "), data_reads(path), value = TRUE)
  testthat::expect_length(line, 1L)
  env <- new.env()
  withr::with_dir(path, eval(parse(text = line), envir = env))
  get(paste0("data_", chapter), envir = env)
}

testthat::test_that("by default every chapter loads the whole dataset, saved once (#394)", {
  path <- withr::local_tempdir()
  draft_two_chapters(path)
  chapters <- chapter_names(path)
  testthat::expect_length(chapters, 2L)

  testthat::expect_identical(
    list.files(path, pattern = "[.]rds$", recursive = TRUE),
    "data_report.rds"
  )
  testthat::expect_identical(readRDS(file.path(path, "data_report.rds")), saros.base::ex_survey)
  testthat::expect_setequal(
    data_reads(path),
    paste0("data_", chapters, " <- readRDS('data_report.rds')")
  )
  for (chapter in chapters) {
    testthat::expect_identical(load_chapter_data(path, chapter), saros.base::ex_survey)
  }
})

testthat::test_that("with chapter_dataset = \"chapter\", each chapter loads its own columns, as before (#394)", {
  path <- withr::local_tempdir()
  draft_two_chapters(path, chapter_dataset = "chapter")
  chapters <- chapter_names(path)
  testthat::expect_length(chapters, 2L)

  files <- file.path(chapters, paste0("data_", chapters, ".rds"))
  testthat::expect_setequal(list.files(path, pattern = "[.]rds$", recursive = TRUE), files)
  testthat::expect_setequal(
    data_reads(path),
    paste0("data_", chapters, " <- readRDS('", files, "')")
  )
  first <- load_chapter_data(path, chapters[1])
  second <- load_chapter_data(path, chapters[2])
  testthat::expect_true("a_1" %in% names(first))
  testthat::expect_false("b_1" %in% names(first))
  testthat::expect_true("b_1" %in% names(second))
  testthat::expect_false("a_1" %in% names(second))
})

testthat::test_that("auxiliary_variables are added to the dataset of each chapter (#394)", {
  path <- withr::local_tempdir()
  draft_two_chapters(path, chapter_dataset = "chapter", auxiliary_variables = "f_uni")
  for (chapter in chapter_names(path)) {
    testthat::expect_true("f_uni" %in% names(load_chapter_data(path, chapter)))
  }
})

testthat::test_that("without attach_chapter_dataset, no data are saved or loaded, whatever chapter_dataset is (#394)", {
  for (mode in c("whole", "chapter")) {
    path <- withr::local_tempdir()
    draft_two_chapters(path, attach_chapter_dataset = FALSE, chapter_dataset = mode)
    testthat::expect_length(chapter_names(path), 2L)
    testthat::expect_length(list.files(path, pattern = "[.]rds$", recursive = TRUE), 0L)
    testthat::expect_length(data_reads(path), 0L)
  }
})

testthat::test_that("an unknown chapter_dataset stops before anything is written (#394)", {
  path <- withr::local_tempdir()
  testthat::expect_error(
    draft_two_chapters(path, chapter_dataset = "all"),
    regexp = "chapter_dataset"
  )
  testthat::expect_length(list.files(path, recursive = TRUE, all.files = TRUE), 0L)
})

# The reason for the change, with the saros that has thresholds named by
# variable (saros#662). saros checks the names against the columns of `data`,
# also when the threshold comes from global_settings_set().
skip_unless_saros_thresholds_by_variable <- function() {
  testthat::skip_if_not_installed("saros")
  makeme <- getExportedValue("saros", "makeme")
  # Two values, a name and a default, as in the test: saros 1.6.3 takes a
  # single named number, and stops on two.
  takes_them <- tryCatch(
    {
      makeme(
        data = saros.base::ex_survey, dep = "a_1", type = "cat_table_html",
        hide_for_crowd_if_valid_n_below = c(a_1 = 1, 0)
      )
      TRUE
    },
    error = function(e) FALSE
  )
  if (!takes_them) {
    testthat::skip("The installed saros cannot take thresholds named by variable (saros#662).")
  }
}

testthat::test_that("a threshold named by a variable of another chapter stops only a chapter with its own dataset (#394)", {
  skip_unless_saros_thresholds_by_variable()
  makeme <- getExportedValue("saros", "makeme")
  settings_set <- getExportedValue("saros", "global_settings_set")
  settings_reset <- getExportedValue("saros", "global_settings_reset")
  withr::defer(suppressMessages(settings_reset(fn_name = "makeme")))

  first_chapter <- function(mode) {
    # Removed when this returns; the data are read by then.
    path <- withr::local_tempdir()
    draft_two_chapters(path, chapter_dataset = mode)
    load_chapter_data(path, chapter_names(path)[1])
  }
  table_of <- function(data) {
    tryCatch(
      {
        makeme(data = data, dep = "a_1", type = "cat_table_html")
        "ran"
      },
      error = function(e) gsub("[[:space:]]+", " ", conditionMessage(e))
    )
  }
  whole <- first_chapter("whole")
  own <- first_chapter("chapter")
  testthat::expect_false("b_1" %in% names(own))

  # Without the setting, both run: what follows is the setting's doing.
  testthat::expect_identical(table_of(whole), "ran")
  testthat::expect_identical(table_of(own), "ran")

  # b_1 is a question of the second chapter.
  suppressMessages(settings_set(
    new = list(hide_for_crowd_if_valid_n_below = c(b_1 = 1, 0)),
    fn_name = "makeme", quiet = TRUE
  ))
  testthat::expect_identical(table_of(whole), "ran")
  testthat::expect_match(table_of(own), "names a variable that is not in `data`: `b_1`", fixed = TRUE)
})
