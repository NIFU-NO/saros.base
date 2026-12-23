# The data paths in the source files of a mesos project (GH #329, #330).
#
# `draft_report()` writes a path that is right from the folder of the source
# file. Quarto runs the chunks in the folder of the page, which is two folders
# further down, and one more for each folder in `mesos_var_subfolder`.
# setup_mesos() put `../../` in front whatever the depth was, and
# setup_mesos_structure() put nothing there.
#
# Most tests here compare the path with the files on disk, seen from the folder
# of each page, and not only with a string: a path can look right and be one
# folder short, which is what #329 was.

# A source file that reads its data as `draft_report()` writes it, set up for
# two groups. Returns the lines of the source file and, for each page, whether
# its path leads to the data from the folder of the page.
setup_with_data <- function(fn, ..., path = "1_Ch1/data_1_Ch1.rds", runs = 1,
                            quarto_yml = NULL, mesos_df = NULL) {
  main <- withr::local_tempdir()
  data_file <- fs::path(main, "1_Ch1", "data_1_Ch1.rds")
  fs::dir_create(dirname(data_file))
  saveRDS(1, data_file)
  source_file <- fs::path(main, "_1_Ch1.qmd")
  writeLines(paste0("data_1_Ch1 <- readRDS('", path, "')"), source_file)
  if (!is.null(quarto_yml)) writeLines(quarto_yml, fs::path(main, "_quarto.yml"))
  if (is.null(mesos_df)) mesos_df <- list(data.frame(f_uni = c("A", "B")))
  for (run in seq_len(runs)) {
    if (identical(fn, "setup_mesos")) {
      suppressMessages(saros.base::setup_mesos(
        main_directory = main, files_to_process = source_file, mesos_df = mesos_df, ...
      ))
    } else {
      suppressMessages(saros.base::setup_mesos_structure(
        main_directory = main, files_to_process = source_file, mesos_groups = mesos_df, ...
      ))
    }
  }
  lines <- readLines(source_file)
  written <- sub("^.*readRDS[(]'(.*)'[)]$", "\\1", lines)
  pages <- fs::dir_ls(main, recurse = TRUE, regexp = "/1_Ch1[.]qmd$")
  list(
    lines = lines,
    found = file.exists(fs::path(dirname(pages), written)),
    pages = as.character(fs::path_rel(pages, main))
  )
}

testthat::test_that("the pages find their data at every depth, from both functions (#329, #330)", {
  depths <- list(
    list(sub = character(), up = "../../", page = "f_uni/A/1_Ch1.qmd"),
    list(sub = "", up = "../../", page = "f_uni/A/1_Ch1.qmd"),
    list(sub = "Rapport", up = "../../../", page = "f_uni/Rapport/A/1_Ch1.qmd"),
    list(sub = "Rapport/", up = "../../../", page = "f_uni/Rapport/A/1_Ch1.qmd"),
    list(sub = "Rapport/Del1", up = "../../../../", page = "f_uni/Rapport/Del1/A/1_Ch1.qmd"),
    list(sub = "Rapport\\Del1", up = "../../../../", page = "f_uni/Rapport/Del1/A/1_Ch1.qmd")
  )
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    for (depth in depths) {
      for (runs in c(1, 3)) {
        info <- paste0(fn, ", '", depth$sub, "', runs: ", runs)
        out <- setup_with_data(fn, mesos_var_subfolder = depth$sub, runs = runs)
        # Positive control: two pages, where they are expected.
        testthat::expect_length(out$pages, 2)
        testthat::expect_true(depth$page %in% out$pages, info = info)
        testthat::expect_identical(
          out$lines, paste0("data_1_Ch1 <- readRDS('", depth$up, "1_Ch1/data_1_Ch1.rds')"),
          info = info
        )
        testthat::expect_identical(out$found, c(TRUE, TRUE), info = info)
      }
    }
  }
})

testthat::test_that("the replacement that the user gives is used as it is (#329, #330)", {
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    out <- setup_with_data(
      fn, mesos_var_subfolder = "Rapport", read_syntax_replacement = "readRDS('elsewhere/"
    )
    testthat::expect_identical(
      out$lines, "data_1_Ch1 <- readRDS('elsewhere/1_Ch1/data_1_Ch1.rds')", info = fn
    )
    # NULL and an empty string both leave the source files unchanged.
    for (off in list(
      list(read_syntax_pattern = NULL), list(read_syntax_pattern = ""),
      list(read_syntax_replacement = NULL), list(read_syntax_replacement = "")
    )) {
      testthat::expect_no_warning(
        out <- do.call(setup_with_data, c(list(fn, mesos_var_subfolder = "Rapport"), off))
      )
      testthat::expect_identical(
        out$lines, "data_1_Ch1 <- readRDS('1_Ch1/data_1_Ch1.rds')",
        info = paste(fn, names(off), deparse(off[[1]]))
      )
    }
  }
})

testthat::test_that("pages at different depths read their data from the folder of the project, as one source file holds one path (#329, #338)", {
  two_vars <- list(data.frame(f_uni = c("A", "B")), data.frame(region = c("North", "South")))
  project <- c("project:", "  type: website")
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    # `region` is one folder deeper, so no path from the pages is right for
    # both. The project is `main_directory` here.
    out <- setup_with_data(
      fn, mesos_var_subfolder = c("", "Rapport"), mesos_df = two_vars, quarto_yml = project
    )
    testthat::expect_identical(
      out$lines,
      "data_1_Ch1 <- readRDS(fs::path(Sys.getenv(\"QUARTO_PROJECT_DIR\", \".\")) / '1_Ch1/data_1_Ch1.rds')",
      info = fn
    )
    testthat::expect_setequal(
      out$pages, c("f_uni/A/1_Ch1.qmd", "f_uni/B/1_Ch1.qmd", "region/Rapport/North/1_Ch1.qmd", "region/Rapport/South/1_Ch1.qmd")
    )

    # Without a project there is no such folder.
    testthat::expect_error(
      setup_with_data(fn, mesos_var_subfolder = c("", "Rapport"), mesos_df = two_vars),
      "lie at different depths",
      info = fn
    )

    # One value serves both variables, so the depth is the same.
    testthat::expect_no_warning(
      out <- setup_with_data(fn, mesos_var_subfolder = "Rapport", mesos_df = two_vars)
    )
    testthat::expect_identical(out$found, rep(TRUE, 4), info = fn)

    # Nothing is needed where no path is changed, or the user decides.
    testthat::expect_no_error(setup_with_data(
      fn, mesos_var_subfolder = c("", "Rapport"), mesos_df = two_vars,
      read_syntax_pattern = NULL
    ))
    testthat::expect_identical(
      setup_with_data(
        fn, mesos_var_subfolder = c("", "Rapport"), mesos_df = two_vars,
        read_syntax_replacement = "readRDS('C:/project/"
      )$lines,
      "data_1_Ch1 <- readRDS('C:/project/1_Ch1/data_1_Ch1.rds')",
      info = fn
    )
  }
})

testthat::test_that("setup_mesos_structure() leaves paths alone that render today (#330)", {
  # It did not touch the source files before, so a project that works has paths
  # that are right from the pages. Running the function again must keep them.
  kept <- c(
    "../../1_Ch1/data_1_Ch1.rds", "../data.rds", "./data.rds",
    "C:/project/1_Ch1/data_1_Ch1.rds", "/project/1_Ch1/data_1_Ch1.rds",
    "~/project/data.rds", "\\\\\\\\server\\\\share\\\\data.rds", "https://example.org/data.rds"
  )
  for (path in kept) {
    out <- setup_with_data("setup_mesos_structure", path = path)
    testthat::expect_identical(
      out$lines, paste0("data_1_Ch1 <- readRDS('", path, "')"), info = path
    )
  }
  # Positive control: a path down from the source file is changed, also when a
  # name in it starts with a dot or has a colon further in.
  for (path in c("1_Ch1/data_1_Ch1.rds", "data.rds", ".data/a.rds", "1_Ch1/a:b.rds")) {
    out <- setup_with_data("setup_mesos_structure", path = path)
    testthat::expect_identical(
      out$lines, paste0("data_1_Ch1 <- readRDS('../../", path, "')"), info = path
    )
  }
})

testthat::test_that("setup_mesos_structure() leaves the paths alone where pages run in the project folder (#330)", {
  from_project <- c("project:", "  type: website", "  execute-dir: project")
  untouched <- "data_1_Ch1 <- readRDS('1_Ch1/data_1_Ch1.rds')"
  changed <- "data_1_Ch1 <- readRDS('../../1_Ch1/data_1_Ch1.rds')"
  expect_lines <- function(expected, ...) {
    testthat::expect_identical(setup_with_data("setup_mesos_structure", ...)$lines, expected)
  }
  expect_lines(untouched, quarto_yml = from_project)
  # Any other project file, readable or not, changes nothing.
  expect_lines(changed, quarto_yml = c("project:", "  type: website", "  execute-dir: file"))
  expect_lines(changed, quarto_yml = c("project:", "  type: website"))
  expect_lines(changed, quarto_yml = "project: website")
  expect_lines(changed, quarto_yml = "title: a project")
  expect_lines(changed, quarto_yml = "project: [unclosed")
  expect_lines(changed, quarto_yml = "")
  # Unless the user asks for a replacement.
  expect_lines(changed, quarto_yml = from_project, read_syntax_replacement = "readRDS('../../")

  # The project file can be further up, and have the other spelling.
  root <- withr::local_tempdir()
  writeLines(from_project, fs::path(root, "_quarto.yaml"))
  main <- fs::path(root, "reports", "2026")
  fs::dir_create(main)
  source_file <- fs::path(main, "_1_Ch1.qmd")
  writeLines(untouched, source_file)
  suppressMessages(saros.base::setup_mesos_structure(
    main_directory = main, files_to_process = source_file, mesos_groups = list(f_uni = c("A", "B"))
  ))
  testthat::expect_identical(readLines(source_file), untouched)
})

testthat::test_that("setup_mesos_structure() says that it changed the source files, and checks the arguments (#330)", {
  main <- withr::local_tempdir()
  source_file <- fs::path(main, "_1_Ch1.qmd")
  writeLines(c("a <- readRDS('a.rds')", "nothing", "b <- readRDS('b.rds')"), source_file)
  run <- function(...) {
    saros.base::setup_mesos_structure(
      main_directory = main, files_to_process = source_file,
      mesos_groups = list(f_uni = c("A", "B")), ...
    )
  }
  testthat::expect_error(run(read_syntax_pattern = 1), "read_syntax_pattern")
  testthat::expect_error(run(read_syntax_replacement = c("a", "b")), "read_syntax_replacement")
  # Nothing is written before the arguments are checked.
  testthat::expect_identical(as.character(fs::path_file(fs::dir_ls(main))), "_1_Ch1.qmd")

  testthat::expect_message(run(), "Changed the data path on 2 lines", fixed = TRUE)
  testthat::expect_identical(
    readLines(source_file), c("a <- readRDS('../../a.rds')", "nothing", "b <- readRDS('../../b.rds')")
  )
  said <- testthat::capture_messages(run())
  testthat::expect_false(any(grepl("Changed the data path", said, fixed = TRUE)))
  # Positive control: the messages of the function were captured.
  testthat::expect_true(any(grepl("created successfully", said, fixed = TRUE)))
})
