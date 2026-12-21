# create_r_files() and initialize_saros_project() with the package's own
# template, inst/templates/r_files.csv (#359, #361). Until #359 no test ran the
# template, and with it the function wrote nothing.

template_rows <- function() {
  d <- utils::read.csv2(system.file("templates", "r_files.csv", package = "saros.base"))
  d[nzchar(d$folder_name) & nzchar(d$file_name), ]
}

r_files_written <- function(path) {
  sort(list.files(path, pattern = "\\.R$", recursive = TRUE))
}

testthat::test_that("create_r_files() writes each file of the template into its folder (#359)", {
  rows <- template_rows()
  out <- withr::local_tempdir()
  saros.base::create_r_files(r_files_out_path = out)

  files <- r_files_written(out)
  testthat::expect_length(files, 57)
  testthat::expect_identical(files, sort(paste0(rows$folder_name, "/", rows$file_name, ".R")))
  testthat::expect_setequal(list.dirs(out, full.names = FALSE, recursive = FALSE), unique(rows$folder_name))
  testthat::expect_true("prep_data/prepare_survey_data.R" %in% files)

  # Each file starts with the scope of its row.
  first_line <- readLines(file.path(out, "prep_data", "prepare_survey_data.R"))[1]
  testthat::expect_match(first_line, "^###\\s+Collected survey data")
})

testthat::test_that("create_r_files(r_optionals = FALSE) leaves out the optional files (#359)", {
  rows <- template_rows()
  optional <- rows$Optional %in% 1
  testthat::expect_identical(sum(optional), 28L)

  out <- withr::local_tempdir()
  saros.base::create_r_files(r_files_out_path = out, r_optionals = FALSE)
  files <- r_files_written(out)
  testthat::expect_length(files, 29)
  testthat::expect_identical(files, sort(paste0(rows$folder_name[!optional], "/", rows$file_name[!optional], ".R")))
})

testthat::test_that("create_r_files() writes the scope of each folder into its README, and leaves files that exist", {
  rows <- template_rows()
  out <- withr::local_tempdir()
  dir.create(file.path(out, "prep_data"))
  writeLines("my own code", file.path(out, "prep_data", "prepare_survey_data.R"))
  writeLines("my own notes", file.path(out, "prep_data", "README.txt"))

  saros.base::create_r_files(r_files_out_path = out, r_add_folder_scope_as_README = TRUE)

  testthat::expect_identical(readLines(file.path(out, "prep_data", "prepare_survey_data.R")), "my own code")
  testthat::expect_identical(readLines(file.path(out, "prep_data", "README.txt")), "my own notes")
  for (folder in setdiff(unique(rows$folder_name), "prep_data")) {
    readme <- paste(readLines(file.path(out, folder, "README.txt")), collapse = "\n")
    testthat::expect_identical(trimws(readme), rows$folder_scope[rows$folder_name == folder][1], label = folder)
  }
})

testthat::test_that("initialize_saros_project() writes the R files, and nothing with create = FALSE (#359, #361)", {
  project <- withr::local_tempdir()
  scripts <- file.path(project, "scripts")
  suppressMessages(saros.base::initialize_saros_project(path = project, r_files_out_path = scripts))
  testthat::expect_length(r_files_written(scripts), 57)
  # Positive control: the folders of the structure are made as well.
  testthat::expect_gt(length(list.dirs(project, recursive = TRUE)), 50)

  dry <- withr::local_tempdir()
  # The folders are listed instead of made.
  messages <- testthat::capture_messages(
    saros.base::initialize_saros_project(path = dry, r_files_out_path = file.path(dry, "scripts"), create = FALSE)
  )
  testthat::expect_gt(length(messages), 50)
  testthat::expect_identical(list.files(dry, recursive = TRUE, include.dirs = TRUE, all.files = TRUE), character(0))
})

testthat::test_that("create_r_files() stops, before writing anything, on an argument removed in 2.x (#360)", {
  removed <- list(
    word_separator = "_", case = "title", numbering_prefix = "max_local",
    numbering_inheritance = TRUE, numbering_parent_child_separator = ".",
    numbering_name_separator = " "
  )
  for (arg in names(removed)) {
    out <- withr::local_tempdir()
    testthat::expect_error(
      do.call(saros.base::create_r_files, c(list(r_files_out_path = out), removed[arg])),
      regexp = paste0("(?s)", arg, ".{0,5} was removed from .{0,5}create_r_files.*saros\\.base@v1"),
      perl = TRUE, label = arg
    )
    testthat::expect_identical(list.files(out, recursive = TRUE, all.files = TRUE, include.dirs = TRUE), character(0), label = arg)
  }

  # Any value stops, also the NULL that was the default of word_separator.
  testthat::expect_error(
    saros.base::create_r_files(r_files_out_path = withr::local_tempdir(), word_separator = NULL),
    regexp = "word_separator"
  )
  # Several are named together.
  testthat::expect_error(
    saros.base::create_r_files(r_files_out_path = withr::local_tempdir(), case = "asis", numbering_prefix = "none"),
    regexp = "(?s)case.{0,5} and .{0,5}numbering_prefix.{0,5} were removed",
    perl = TRUE
  )
  # A 1.x call that gives them by position stops on them as well.
  testthat::expect_error(
    saros.base::create_r_files(
      withr::local_tempdir(), system.file("templates", "r_files.csv", package = "saros.base"),
      TRUE, TRUE, "### ", FALSE, "_"
    ),
    regexp = "word_separator.{0,5} was removed",
    perl = TRUE
  )
})

testthat::test_that("initialize_saros_project() names the folders of the structure, and the R files as in the CSV file (#360)", {
  project <- withr::local_tempdir()
  scripts <- file.path(project, "scripts")
  suppressMessages(saros.base::initialize_saros_project(
    path = project, case = "upper", numbering_prefix = "max_local", r_files_out_path = scripts
  ))
  # Positive control: the arguments reach the folders of the structure.
  dirs <- list.dirs(project, full.names = FALSE, recursive = FALSE)
  testthat::expect_true(any(grepl("^[0-9]+ ADMINISTRATION$", dirs)))

  rows <- template_rows()
  testthat::expect_identical(r_files_written(scripts), sort(paste0(rows$folder_name, "/", rows$file_name, ".R")))
})
