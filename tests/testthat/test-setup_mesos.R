# Unit Tests
testthat::test_that("With no subfolders specified, returns empty tibble", {
  files <- c("_file1.md")
  result <- saros.base:::create_includes_content_path_df(files_to_process = files)
  testthat::expect_equal(result, tibble::tibble())
})

testthat::test_that("Handles mesos_var_subfolders correctly", {
  files <- c("_file1.md")
  main_dir <- "main"
  mesos_var <- "mesos"
  subfolders <- c("sub1", "sub2")
  result <- saros.base:::create_includes_content_path_df(
    files_to_process = files,
    main_directory = main_dir,
    mesos_var = mesos_var,
    mesos_var_subfolders = subfolders
  )

  # Each hop is written for the folder of the page, from which Quarto resolves
  # the whole chain, so it grows by one "../" per level (GH #276).
  #
  # GH #212: no stub is emitted into main_directory itself -- that level holds
  # the authored sources and is the terminus of the chain. Previously this
  # produced a fourth row at "main/_file1.md", over the source.
  testthat::expect_equal(result,
    expected = tibble::tibble(
      content = c(
        "{{< include \"../_file1.md\" >}}",
        "{{< include \"../../_file1.md\" >}}",
        "{{< include \"../../../_file1.md\" >}}"
      ),
      mesos_group = NA_character_, mesos_group_pretty = NA_character_,
      path = fs::as_fs_path(c(
        "main/mesos/sub1/sub2/file1.md",
        "main/mesos/sub1/_file1.md",
        "main/mesos/_file1.md"
      ))
    )
  )
})

testthat::test_that("Handles mesos_groups_abbr with subfolders", {
  files <- c("_file1.md")
  main_dir <- "main"
  mesos_var <- "mesos"
  subfolders <- c("sub1")
  groups_abbr <- c("groupA")
  result <- saros.base:::create_includes_content_path_df(
    files_to_process = files,
    main_directory = main_dir,
    mesos_var = mesos_var,
    mesos_var_subfolders = subfolders,
    mesos_groups_abbr = groups_abbr,
    mesos_groups_pretty = "Group A"
  )

  testthat::expect_equal(
    result,
    tibble::tibble(
      content = c(
        "{{< include \"../_file1.md\" >}}",
        "{{< include \"../../_file1.md\" >}}",
        "{{< include \"../../../_file1.md\" >}}"
      ),
      mesos_group = c("groupA", rep(NA_character_, 2)),
      mesos_group_pretty = c("Group A", rep(NA_character_, 2)),
      path = fs::as_fs_path(c(
        "main/mesos/sub1/groupA/file1.md",
        "main/mesos/sub1/_file1.md",
        "main/mesos/_file1.md"
      ))
    )
  )
})

testthat::test_that("Handles multiple mesos_groups_abbr", {
  files <- c("_file1.md")
  mesos_var <- "mesos"
  groups_abbr <- c("groupA", "groupB")
  groups_pretty <- c("Group A", "Group B")
  result <- saros.base:::create_includes_content_path_df(
    files_to_process = files,
    mesos_var = mesos_var,
    mesos_groups_abbr = groups_abbr,
    mesos_groups_pretty = groups_pretty
  )

  # With no main_directory the authored sources live in the working directory,
  # which is not part of full_dir_path -- so "mesos/_file1.md" is an
  # intermediate level and must still be emitted, otherwise the group stubs'
  # "../_file1.md" points at nothing.
  testthat::expect_equal(
    result,
    tibble::tibble(
      content = c(
        "{{< include \"../_file1.md\" >}}",
        "{{< include \"../_file1.md\" >}}",
        "{{< include \"../../_file1.md\" >}}"
      ),
      mesos_group = c("groupA", "groupB", NA),
      mesos_group_pretty = c("Group A", "Group B", NA),
      path = fs::as_fs_path(c(
        "mesos/groupA/file1.md",
        "mesos/groupB/file1.md",
        "mesos/_file1.md"
      ))
    )
  )
})

testthat::test_that("Handles empty files_to_process", {
  files <- character()
  result <- saros.base:::create_includes_content_path_df(files_to_process = files)

  testthat::expect_equal(result, tibble::tibble())
})

# Tests for search_and_replace_files
testthat::test_that("search_and_replace_files performs basic replacement", {
  # Create temporary test files
  tmp_dir <- tempdir()
  test_file1 <- file.path(tmp_dir, "test1.txt")
  test_file2 <- file.path(tmp_dir, "test2.txt")
  
  writeLines("Hello World", test_file1)
  writeLines("Goodbye World", test_file2)
  
  result <- saros.base:::search_and_replace_files(
    files = c(test_file1, test_file2),
    pattern = "World",
    replacement = "Universe"
  )
  
  testthat::expect_equal(readLines(test_file1, warn = FALSE), "Hello Universe")
  testthat::expect_equal(readLines(test_file2, warn = FALSE), "Goodbye Universe")
  testthat::expect_equal(result, c(test_file1, test_file2))
  
  # Cleanup
  unlink(c(test_file1, test_file2))
})

testthat::test_that("search_and_replace_files handles multiple patterns", {
  tmp_dir <- tempdir()
  test_file <- file.path(tmp_dir, "test_multi.txt")
  
  writeLines(c("Line 1: foo", "Line 2: bar", "Line 3: baz"), test_file)
  
  result <- suppressWarnings(saros.base:::search_and_replace_files(
    files = test_file,
    pattern = c("foo", "bar"),
    replacement = c("FOO", "BAR")
  ))
  
  content <- readLines(test_file, warn = FALSE)
  testthat::expect_equal(content[1], "Line 1: FOO")
  testthat::expect_equal(content[2], "Line 2: BAR")
  testthat::expect_equal(content[3], "Line 3: baz")
  
  unlink(test_file)
})

testthat::test_that("search_and_replace_files leaves a text that has its replacement already (#324)", {
  file <- withr::local_tempfile(lines = c(
    "a <- readRDS('1_Ch1/a.rds')",
    "b <- readRDS('1_Ch1/b.rds'); c <- readRDS('../1_Ch1/c.rds')",
    "nothing here"
  ))
  run <- function() {
    saros.base:::search_and_replace_files(
      files = file, pattern = "readRDS\\('", replacement = "readRDS('../../"
    )
  }
  once <- c(
    "a <- readRDS('../../1_Ch1/a.rds')",
    "b <- readRDS('../../1_Ch1/b.rds'); c <- readRDS('../../../1_Ch1/c.rds')",
    "nothing here"
  )

  # Nothing to leave alone the first time, and nothing said.
  testthat::expect_no_message(run())
  testthat::expect_identical(readLines(file), once)
  # Every later time the file stays as it is, and the user is told so.
  testthat::expect_message(run(), "Left 3 paths", fixed = TRUE)
  testthat::expect_identical(readLines(file), once)

  # A path drafted in between is still replaced, next to those that were.
  writeLines(c(once, "d <- readRDS('2_Ch2/d.rds')"), file)
  suppressMessages(run())
  testthat::expect_identical(readLines(file), c(once, "d <- readRDS('../../2_Ch2/d.rds')"))
})

testthat::test_that("search_and_replace_files keeps alternatives and group references in a pattern (#324)", {
  # The pattern is the user's own regex. What a match is replaced by depends on
  # the match, so a replaced text has to be recognised match by match.
  file <- withr::local_tempfile(lines = c("x <- qread('a')", "y <- readRDS('b')"))
  for (run in 1:3) {
    suppressMessages(saros.base:::search_and_replace_files(
      files = file, pattern = "(qread|readRDS)\\('", replacement = "$1('../"
    ))
    testthat::expect_identical(
      readLines(file), c("x <- qread('../a')", "y <- readRDS('../b')"),
      info = paste("run", run)
    )
  }

  writeLines(c("one foo", "one bar"), file)
  saros.base:::search_and_replace_files(files = file, pattern = "foo|bar", replacement = "baz")
  testthat::expect_identical(readLines(file), c("one baz", "one baz"))

  # An alternative that the replacement starts with, next to one that it does
  # not: both are replaced once.
  writeLines(c("foo", "bar"), file)
  for (run in 1:2) {
    suppressMessages(saros.base:::search_and_replace_files(
      files = file, pattern = "foo|bar", replacement = "foo/"
    ))
  }
  testthat::expect_identical(readLines(file), c("foo/", "foo/"))
})

testthat::test_that("search_and_replace_files still shortens and removes (#324)", {
  # The text starts with the replacement before it is replaced, so the rule for
  # an earlier run must not apply.
  file <- withr::local_tempfile(lines = "x <- readRDS('data/a.rds')")
  testthat::expect_no_message(saros.base:::search_and_replace_files(
    files = file, pattern = "readRDS\\('data/", replacement = "readRDS('"
  ))
  testthat::expect_identical(readLines(file), "x <- readRDS('a.rds')")

  saros.base:::search_and_replace_files(files = file, pattern = "x <- ", replacement = "")
  testthat::expect_identical(readLines(file), "readRDS('a.rds')")

  # A pattern that takes in any number of `../` writes the same path from every
  # start. It can be run again by itself, and must shorten a path that an
  # earlier run made too long, although that starts with the replacement too.
  starts <- c("readRDS('a')", "readRDS('../a')", "readRDS('../../a')", "readRDS('../../../../a')")
  writeLines(starts, file)
  for (run in 1:2) {
    testthat::expect_no_message(saros.base:::search_and_replace_files(
      files = file, pattern = "readRDS\\('(?:\\.\\./)*", replacement = "readRDS('../../"
    ))
    testthat::expect_identical(readLines(file), rep("readRDS('../../a')", 4), info = paste("run", run))
  }
})

testthat::test_that("setup_mesos() can be run again without moving the data paths (#324)", {
  main <- withr::local_tempdir()
  source_file <- fs::path(main, "_1_Ch1.qmd")
  writeLines("data_1_Ch1 <- readRDS('1_Ch1/data_1_Ch1.rds')", source_file)
  for (run in 1:3) {
    suppressMessages(saros.base::setup_mesos(
      main_directory = main,
      files_to_process = source_file,
      mesos_df = list(data.frame(school = c("A", "B")))
    ))
    testthat::expect_identical(
      readLines(source_file),
      "data_1_Ch1 <- readRDS('../../1_Ch1/data_1_Ch1.rds')",
      info = paste("run", run)
    )
  }
})

testthat::test_that("search_and_replace_files returns files unchanged if pattern/replacement is NULL", {
  files <- c("file1.txt", "file2.txt")
  
  result1 <- saros.base:::search_and_replace_files(files, pattern = NULL, replacement = "test")
  testthat::expect_equal(result1, files)
  
  result2 <- saros.base:::search_and_replace_files(files, pattern = "test", replacement = NULL)
  testthat::expect_equal(result2, files)
})

testthat::test_that("search_and_replace_files validates input lengths", {
  testthat::expect_error(
    saros.base:::search_and_replace_files(
      files = "file.txt",
      pattern = c("a", "b"),
      replacement = "x"
    ),
    "must be character vectors of same length"
  )
  
  testthat::expect_error(
    saros.base:::search_and_replace_files(
      files = "file.txt",
      pattern = 123,
      replacement = "x"
    ),
    "must be character vectors of same length"
  )
})

# Tests for validate_includes_params
testthat::test_that("validate_includes_params accepts valid inputs", {
  testthat::expect_silent(
    saros.base:::validate_includes_params(
      prefix = "{{< include \"",
      suffix = "\" >}}",
      files_to_process = c("file1.md", "file2.md")
    )
  )
})

testthat::test_that("validate_includes_params rejects invalid prefix", {
  testthat::expect_error(
    saros.base:::validate_includes_params(
      prefix = c("a", "b"),
      suffix = "\" >}}",
      files_to_process = c("file1.md")
    ),
    "must be a string"
  )
  
  testthat::expect_error(
    saros.base:::validate_includes_params(
      prefix = NULL,
      suffix = "\" >}}",
      files_to_process = c("file1.md")
    ),
    "must be a string"
  )
})

testthat::test_that("validate_includes_params rejects invalid suffix", {
  testthat::expect_error(
    saros.base:::validate_includes_params(
      prefix = "{{< include \"",
      suffix = c("a", "b"),
      files_to_process = c("file1.md")
    ),
    "must be a string"
  )
})

testthat::test_that("validate_includes_params rejects invalid files_to_process", {
  testthat::expect_error(
    saros.base:::validate_includes_params(
      prefix = "{{< include \"",
      suffix = "\" >}}",
      files_to_process = 123
    ),
    "must be a character vector"
  )
})

# Tests for process_filename_by_level
testthat::test_that("process_filename_by_level handles innermost child correctly", {
  result <- saros.base:::process_filename_by_level("_file.md", path_lvl = 1, total_levels = 3, is_child = TRUE)
  testthat::expect_equal(result, "file.md")
})

testthat::test_that("process_filename_by_level adds underscore for non-innermost child", {
  result <- saros.base:::process_filename_by_level("file.md", path_lvl = 2, total_levels = 3, is_child = TRUE)
  testthat::expect_equal(result, "_file.md")
  
  # Already has underscore
  result2 <- saros.base:::process_filename_by_level("_file.md", path_lvl = 2, total_levels = 3, is_child = TRUE)
  testthat::expect_equal(result2, "_file.md")
})

testthat::test_that("process_filename_by_level handles parent files correctly", {
  result <- saros.base:::process_filename_by_level("file.md", path_lvl = 1, total_levels = 3, is_child = FALSE)
  testthat::expect_equal(result, "_file.md")
  
  # At top level, no underscore added
  result2 <- saros.base:::process_filename_by_level("file.md", path_lvl = 3, total_levels = 3, is_child = FALSE)
  testthat::expect_equal(result2, "file.md")
})

# Tests for create_include_content
testthat::test_that("create_include_content climbs one directory per level", {
  # Quarto resolves every include of a chain from the folder of the page
  # (GH #276), so the file one directory above a stub at level 2 is two
  # directories above the page.
  hop <- function(path_lvl) {
    saros.base:::create_include_content(
      "_file.md", path_lvl = path_lvl, prefix = "{{< include \"", suffix = "\" >}}"
    )
  }
  testthat::expect_equal(hop(1), "{{< include \"../_file.md\" >}}")
  testthat::expect_equal(hop(2), "{{< include \"../../_file.md\" >}}")
  testthat::expect_equal(hop(3), "{{< include \"../../../_file.md\" >}}")
})

testthat::test_that("create_include_content works with custom prefix/suffix", {
  result <- saros.base:::create_include_content("file.qmd", path_lvl = 1, prefix = "[", suffix = "]")
  testthat::expect_equal(result, "[../file.qmd]")
})

# Tests for add_title_if_needed
testthat::test_that("add_title_if_needed adds title for specified files", {
  content <- "{{< include \"test.md\" >}}"
  result <- saros.base:::add_title_if_needed(content, "path/to/index.qmd", "Group A", c("index.qmd", "report.qmd"))
  
  testthat::expect_true(grepl("---", result))
  testthat::expect_true(grepl("title: Group A", result))
  testthat::expect_true(grepl("include", result))
})

testthat::test_that("add_title_if_needed does not add title when not in files_taking_title", {
  content <- "{{< include \"test.md\" >}}"
  result <- saros.base:::add_title_if_needed(content, "path/to/other.qmd", "Group A", c("index.qmd", "report.qmd"))
  
  testthat::expect_equal(result, content)
})

testthat::test_that("add_title_if_needed does not add title when mesos_group_pretty is NA", {
  content <- "{{< include \"test.md\" >}}"
  result <- saros.base:::add_title_if_needed(content, "path/to/index.qmd", NA_character_, c("index.qmd", "report.qmd"))
  
  testthat::expect_equal(result, content)
})

# Tests for extract_mesos_metadata
testthat::test_that("extract_mesos_metadata extracts basic metadata", {
  test_df <- data.frame(
    region = c("North", "South", "East"),
    abbr = c("N", "S", "E")
  )
  
  result <- saros.base:::extract_mesos_metadata(test_df)
  
  testthat::expect_equal(result$mesos_var, "region")
  testthat::expect_equal(result$mesos_groups_pretty, c("North", "South", "East"))
  testthat::expect_equal(result$mesos_groups_abbr, c("N", "S", "E"))
})

testthat::test_that("extract_mesos_metadata rejects an all-NA abbreviations column", {
  # This used to assert that an all-NA column was filtered to length zero (GH
  # #253). That looked like "no abbreviations supplied, so generate them", but
  # it was not: a length-zero vector made create_includes_content_path_df() skip
  # the group-folder level and create_metadata_yml() abort on its length guard,
  # after <mesos_var>/_metadata.yml, index.qmd and the stubs had been written.
  # The message named `mesos_groups_pretty` and `mesos_groups_abbr`, neither of
  # which the caller supplied. The legacy entry point had reported the same
  # input properly since #252, so the two routes disagreed.
  #
  # Only an absent column now means "generate them"; a column of nothing but NA
  # is a group without a usable folder name, and is reported as one.
  test_df <- data.frame(
    region = c("North Region", "South Region"),
    abbr = c(NA, NA)
  )

  testthat::expect_error(
    saros.base:::extract_mesos_metadata(test_df),
    "non-empty\\s+abbreviation"
  )
})

testthat::test_that("extract_mesos_metadata generates abbreviations when no column is supplied", {
  # The behaviour the test above was mistaken for.
  test_df <- data.frame(region = c("North Region", "South Region"))

  result <- saros.base:::extract_mesos_metadata(test_df)

  testthat::expect_equal(result$mesos_var, "region")
  testthat::expect_equal(result$mesos_groups_pretty, c("North Region", "South Region"))
  testthat::expect_length(result$mesos_groups_abbr, 2)
  testthat::expect_true(all(nzchar(result$mesos_groups_abbr)))
})

testthat::test_that("extract_mesos_metadata handles NA values", {
  test_df <- data.frame(
    region = c("North", NA, "South"),
    abbr = c("N", NA, "S")
  )

  result <- saros.base:::extract_mesos_metadata(test_df)

  testthat::expect_equal(result$mesos_groups_pretty, c("North", "South"))
  testthat::expect_equal(result$mesos_groups_abbr, c("N", "S"))
})

# GH #188: get_raw_labels() returns NA_character_ for an unlabelled column,
# never NULL, so the is.null() fallback here never fired. mesos_var_pretty
# stayed NA and yaml::as.yaml() wrote it as `.na.character`.
testthat::test_that("extract_mesos_metadata falls back to the column name when unlabelled", {
  test_df <- data.frame(Laerested = c("HINN", "UiO"))

  result <- saros.base:::extract_mesos_metadata(test_df)

  testthat::expect_equal(result$mesos_var_pretty, "Laerested")
  testthat::expect_false(is.na(result$mesos_var_pretty))
})

testthat::test_that("extract_mesos_metadata prefers the variable label when present", {
  test_df <- data.frame(Laerested = c("HINN", "UiO"))
  attr(test_df[[1]], "label") <- "Lærested"

  result <- saros.base:::extract_mesos_metadata(test_df)

  testthat::expect_equal(result$mesos_var_pretty, "Lærested")
})

testthat::test_that("extract_mesos_metadata falls back on an empty label", {
  test_df <- data.frame(Laerested = c("HINN", "UiO"))
  attr(test_df[[1]], "label") <- ""

  result <- saros.base:::extract_mesos_metadata(test_df)

  testthat::expect_equal(result$mesos_var_pretty, "Laerested")
})

# Tests for process_mesos_subfolders
testthat::test_that("process_mesos_subfolders splits paths correctly", {
  result <- saros.base:::process_mesos_subfolders("folder1/folder2/folder3", j = 1)
  testthat::expect_equal(result, c("folder1", "folder2", "folder3"))
})

testthat::test_that("process_mesos_subfolders handles backslashes", {
  result <- saros.base:::process_mesos_subfolders("folder1\\folder2\\folder3", j = 1)
  testthat::expect_equal(result, c("folder1", "folder2", "folder3"))
})

testthat::test_that("process_mesos_subfolders returns empty character for empty input", {
  result <- saros.base:::process_mesos_subfolders(character(), j = 1)
  testthat::expect_equal(result, character())
})

testthat::test_that("process_mesos_subfolders handles multiple paths with index", {
  result <- saros.base:::process_mesos_subfolders(c("a/b", "c/d/e"), j = 2)
  testthat::expect_equal(result, c("c", "d", "e"))
  
  # j beyond length uses last element
  result2 <- saros.base:::process_mesos_subfolders(c("a/b", "c/d/e"), j = 5)
  testthat::expect_equal(result2, c("c", "d", "e"))
})

