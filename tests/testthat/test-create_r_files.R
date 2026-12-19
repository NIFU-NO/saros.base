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
