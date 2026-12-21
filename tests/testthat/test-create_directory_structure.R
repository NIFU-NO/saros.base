testthat::test_that("handle_naming_conventions applies correct case transformations", {
  # Test asis (no change)
  result <- saros.base:::handle_naming_conventions("Hello World", case = "asis")
  testthat::expect_equal(result, "Hello World")
  
  # Test sentence case: the first letter in upper case, the rest in lower case,
  # unlike title case (#382). The earlier test expected "Hello World", which
  # was what the code gave, not what sentence case means.
  result <- saros.base:::handle_naming_conventions("hello World", case = "sentence")
  testthat::expect_equal(result, "Hello world")
  
  # Test lower case
  result <- saros.base:::handle_naming_conventions("Hello World", case = "lower")
  testthat::expect_equal(result, "hello world")
  
  # Test upper case
  result <- saros.base:::handle_naming_conventions("Hello World", case = "upper")
  testthat::expect_equal(result, "HELLO WORLD")
  
  # Test title case
  result <- saros.base:::handle_naming_conventions("hello world", case = "title")
  testthat::expect_equal(result, "Hello World")
  
  # Test snake case (lowercase with underscores)
  result <- saros.base:::handle_naming_conventions("hello world test", case = "snake")
  testthat::expect_equal(result, "hello_world_test")
})

testthat::test_that("handle_naming_conventions applies word separators", {
  result <- saros.base:::handle_naming_conventions("Hello World",
                                                   case = "lower",
                                                   word_separator = "_")
  testthat::expect_equal(result, "hello_world")

  result <- saros.base:::handle_naming_conventions("Hello World Test",
                                                   case = "asis",
                                                   word_separator = "-")
  testthat::expect_equal(result, "Hello-World-Test")
})

testthat::test_that("handle_naming_conventions applies replacement list", {
  # Test single replacement
  replacement <- c(year = "2024")
  result <- saros.base:::handle_naming_conventions("Report {{year}}", 
                                                   case = "asis",
                                                   replacement_list = replacement)
  testthat::expect_equal(result, "Report 2024")
  
  # Test multiple replacements
  replacements <- c(year = "2024", month = "October")
  result <- saros.base:::handle_naming_conventions("{{month}} {{year}}", 
                                                   case = "asis",
                                                   replacement_list = replacements)
  testthat::expect_equal(result, "October 2024")
  
  # Test replacement AFTER case transformation
  # Case is applied first, then replacements
  replacements <- c(project = "MyProject")
  result <- saros.base:::handle_naming_conventions("Project: {{project}}", 
                                                   case = "lower",
                                                   replacement_list = replacements)
  # "Project: {{project}}" -> lowercase -> "project: {{project}}" -> replace -> "project: MyProject"
  testthat::expect_equal(result, "project: MyProject")
})

testthat::test_that("handle_numbering_inheritance formats numbering correctly", {
  # Test none prefix
  result <- saros.base:::handle_numbering_inheritance(
    counter = 5,
    numbering_prefix = "none",
    max_folder_count_digits = 2,
    parent_numbering = NA
  )
  testthat::expect_equal(result, "")
  
  # Test max_local with zero padding
  result <- saros.base:::handle_numbering_inheritance(
    counter = 5,
    numbering_prefix = "max_local",
    max_folder_count_digits = 3,
    parent_numbering = NA
  )
  testthat::expect_equal(result, "005")
  
  # Test max_global with zero padding
  result <- saros.base:::handle_numbering_inheritance(
    counter = 12,
    numbering_prefix = "max_global",
    max_folder_count_digits = 4,
    parent_numbering = NA
  )
  testthat::expect_equal(result, "0012")
  
  # Test with parent numbering
  result <- saros.base:::handle_numbering_inheritance(
    counter = 3,
    numbering_prefix = "max_local",
    max_folder_count_digits = 2,
    parent_numbering = "01",
    numbering_parent_child_separator = "_"
  )
  testthat::expect_equal(result, "01_03")
  
  # Test with custom separator
  result <- saros.base:::handle_numbering_inheritance(
    counter = 7,
    numbering_prefix = "max_local",
    max_folder_count_digits = 2,
    parent_numbering = "05",
    numbering_parent_child_separator = "."
  )
  testthat::expect_equal(result, "05.07")
})

# The numbering and naming through create_directory_structure() itself. Until
# #381 no test ran it: the tests of handle_numbering_inheritance() pass
# parent_numbering = NA, while the recursion started with "".

folders_made <- function(structure, ...) {
  yml <- withr::local_tempfile(fileext = ".yaml", .local_envir = parent.frame())
  writeLines(structure, yml)
  out <- withr::local_tempdir(.local_envir = parent.frame())
  saros.base::create_directory_structure(path = out, structure_path = yml, create = TRUE, ...)
  sort(list.dirs(out, full.names = FALSE, recursive = TRUE)[-1])
}

two_levels <- c(
  "Admin:", "  Contracts:", "  Budget:",
  "Data collection:", "  Survey one:", "    Raw data:", "  Survey two:"
)

testthat::test_that("without numbering, the parent-child separator adds nothing to the names (#381)", {
  dirs <- folders_made(two_levels, word_separator = "_")
  testthat::expect_identical(dirs, sort(c(
    "Admin", "Admin/Contracts", "Admin/Budget",
    "Data_collection", "Data_collection/Survey_one", "Data_collection/Survey_one/Raw_data",
    "Data_collection/Survey_two"
  )))

  # The same with a separator given on its own, and no word separator.
  testthat::expect_identical(folders_made(two_levels, numbering_parent_child_separator = "."), sort(c(
    "Admin", "Admin/Contracts", "Admin/Budget",
    "Data collection", "Data collection/Survey one", "Data collection/Survey one/Raw data",
    "Data collection/Survey two"
  )))
})

testthat::test_that("a top folder's number does not start with the parent-child separator (#381)", {
  dirs <- folders_made(two_levels,
    numbering_prefix = "max_local", numbering_parent_child_separator = ".",
    numbering_name_separator = " "
  )
  testthat::expect_identical(dirs, sort(c(
    "1 Admin", "1 Admin/1.1 Contracts", "1 Admin/1.2 Budget",
    "2 Data collection", "2 Data collection/2.1 Survey one",
    "2 Data collection/2.1 Survey one/2.1.1 Raw data", "2 Data collection/2.2 Survey two"
  )))

  # Without inheritance each folder has its own number only.
  dirs <- folders_made(two_levels,
    numbering_prefix = "max_local", numbering_inheritance = FALSE,
    numbering_parent_child_separator = "."
  )
  testthat::expect_true(all(c("1 Admin/2 Budget", "2 Data collection/1 Survey one/1 Raw data") %in% dirs))
})

testthat::test_that("with no parent-child separator the numbers are joined as before", {
  # The call of vig_02_project_setup: max_global, separator NULL. Unchanged by #381.
  dirs <- folders_made(two_levels, numbering_prefix = "max_global", numbering_parent_child_separator = NULL)
  testthat::expect_true(all(c("1 Admin/12 Budget", "2 Data collection/21 Survey one/211 Raw data") %in% dirs))
  testthat::expect_length(dirs, 7)
})

testthat::test_that("initialize_saros_project() with a word separator writes no separators in front of the names (#381)", {
  project <- withr::local_tempdir()
  suppressMessages(saros.base::initialize_saros_project(path = project, word_separator = "_"))
  dirs <- list.dirs(project, full.names = FALSE, recursive = TRUE)[-1]
  # Positive control: the structure of the template was made.
  testthat::expect_gt(length(dirs), 50)
  testthat::expect_identical(grep("(^|/)[_ ]", dirs, value = TRUE), character(0))
  testthat::expect_true("Administration/Application/Collaboration_and_cooperation_agreements" %in% dirs)
})

testthat::test_that("case = \"sentence\" and case = \"title\" give different names (#382)", {
  structure <- c("data Collection:", "  survey One:")
  testthat::expect_identical(folders_made(structure, case = "sentence"), c("Data collection", "Data collection/Survey one"))
  testthat::expect_identical(folders_made(structure, case = "title"), c("Data Collection", "Data Collection/Survey One"))
})

testthat::test_that("count_existing_folders stops both functions before anything is made (#383)", {
  for (value in list(TRUE, FALSE)) {
    out <- withr::local_tempdir()
    testthat::expect_error(
      saros.base::create_directory_structure(
        path = out, structure_path = withr::local_tempfile(lines = two_levels, fileext = ".yaml"),
        create = TRUE, count_existing_folders = value
      ),
      regexp = "(?s)count_existing_folders.{0,5} was removed from .{0,5}create_directory_structure.*saros\\.base@v1",
      perl = TRUE
    )
    testthat::expect_identical(list.files(out, recursive = TRUE, include.dirs = TRUE), character(0))

    project <- withr::local_tempdir()
    testthat::expect_error(
      saros.base::initialize_saros_project(
        path = project, r_files_out_path = file.path(project, "scripts"), count_existing_folders = value
      ),
      regexp = "(?s)count_existing_folders.{0,5} was removed from .{0,5}initialize_saros_project.*saros\\.base@v1",
      perl = TRUE
    )
    testthat::expect_identical(list.files(project, recursive = TRUE, include.dirs = TRUE), character(0))
  }

  # A 1.x call that gives it by position, as the tenth argument, stops on it
  # rather than binding the value to `r_files_out_path`.
  testthat::expect_error(
    saros.base::initialize_saros_project(
      withr::local_tempdir(), NULL, "none", TRUE, NULL, " ", NULL, NULL, "asis", FALSE
    ),
    regexp = "count_existing_folders.{0,5} was removed",
    perl = TRUE
  )

  # Positive control: without it, the folders are made.
  testthat::expect_length(folders_made(two_levels), 7)
})
