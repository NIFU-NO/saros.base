# Regression tests for GH #212 and GH #276.
#
# Quarto resolves a nested {{< include >}} from the folder of the page being
# rendered, not from the folder of the file that holds it. The hop therefore
# grows with the level: "../" in the group's page, "../../" in the stub above
# it. #212 read the growing hop as a defect, because it resolved the chain by
# hand relative to each including file, and replaced it with a single "../".
# The tests written for it used the same model, so they passed while every
# intermediate stub included itself and Quarto overflowed its stack (#276).
# The render test below asks Quarto instead.
#
# What #212 did get right:
#
#   1. A stub was emitted at main_directory itself, overwriting the authored
#      _*.qmd sources with an include pointing outside main_directory. No
#      warning, no backup, and re-running after restoring them destroyed them
#      again.
#   2. write_subfolder_metadata() vectorised over the subfolder components
#      instead of nesting them, so a multi-component mesos_var_subfolder
#      addressed a non-existent sibling directory and errored mid-write.

# Build a main_directory holding one authored chapter source.
local_mesos_project <- function(envir = parent.frame()) {
  path <- withr::local_tempdir(.local_envir = envir)
  writeLines("REAL CHAPTER CONTENT", fs::path(path, "_1_chapter.qmd"))
  path
}

# Follow the {{< include >}} chain from the page `page`, as Quarto does: every
# target is resolved from the folder of the page. Returns the files visited,
# the page first, and the content of the last one, which is NA if the chain
# breaks, escapes main_directory or comes back to a file it has visited.
resolve_include_chain <- function(main, page) {
  page <- as.character(page)
  visited <- character()
  current <- page
  repeat {
    broken <- startsWith(current, "..") ||
      current %in% visited ||
      !fs::file_exists(fs::path(main, current))
    visited <- c(visited, current)
    if (broken) {
      return(list(visited = visited, content = NA_character_))
    }

    text <- paste(readLines(fs::path(main, current), warn = FALSE), collapse = "\n")
    target <- regmatches(text, regexpr('(?<=include ")[^"]+', text, perl = TRUE))
    if (length(target) == 0) {
      return(list(visited = visited, content = text)) # a real file, not a stub
    }

    current <- as.character(fs::path_rel(
      fs::path_norm(fs::path(main, dirname(page), target)),
      main
    ))
  }
}

# The three depths: no directory, one and two between the mesos_var folder and
# the group folders. `stubs` are the files between the page and the source, in
# the order the chain visits them.
include_chain_depths <- list(
  list(
    subfolder = character(),
    group_parent = "Laerested",
    stubs = "Laerested/_1_chapter.qmd"
  ),
  list(
    subfolder = "Rapport",
    group_parent = "Laerested/Rapport",
    stubs = c("Laerested/Rapport/_1_chapter.qmd", "Laerested/_1_chapter.qmd")
  ),
  list(
    subfolder = "Rapport/Del1",
    group_parent = "Laerested/Rapport/Del1",
    stubs = c(
      "Laerested/Rapport/Del1/_1_chapter.qmd",
      "Laerested/Rapport/_1_chapter.qmd",
      "Laerested/_1_chapter.qmd"
    )
  )
)

################################################################################
testthat::test_that("the authored chapter source is not overwritten", {
  main <- local_mesos_project()

  suppressMessages(saros.base::setup_mesos_structure(
    main_directory = main,
    files_to_process = fs::path(main, "_1_chapter.qmd"),
    mesos_groups = list(Laerested = c("HINN", "UiO"))
  ))

  testthat::expect_equal(
    paste(readLines(fs::path(main, "_1_chapter.qmd"), warn = FALSE), collapse = "\n"),
    "REAL CHAPTER CONTENT"
  )
})

testthat::test_that("the source survives repeated runs", {
  # The original bug destroyed the source on the first call and again on every
  # subsequent one, so restoring from version control was not enough.
  main <- local_mesos_project()

  for (run in 1:3) {
    suppressMessages(saros.base::setup_mesos_structure(
      main_directory = main,
      files_to_process = fs::path(main, "_1_chapter.qmd"),
      mesos_groups = list(Laerested = "HINN")
    ))
  }

  testthat::expect_equal(
    paste(readLines(fs::path(main, "_1_chapter.qmd"), warn = FALSE), collapse = "\n"),
    "REAL CHAPTER CONTENT"
  )
})

################################################################################
testthat::test_that("the chain reader resolves every hop from the page (#276)", {
  # Guards the guard. The reader this replaces resolved each hop from the file
  # that holds it, and so accepted the chain that Quarto cannot render.
  write_chain <- function(middle) {
    main <- withr::local_tempdir(.local_envir = parent.frame())
    fs::dir_create(fs::path(main, "Laerested", "HINN"))
    writeLines("REAL CHAPTER CONTENT", fs::path(main, "_1_chapter.qmd"))
    writeLines('{{< include "../_1_chapter.qmd" >}}', fs::path(main, "Laerested", "HINN", "1_chapter.qmd"))
    writeLines(
      paste0('{{< include "', middle, '" >}}'),
      fs::path(main, "Laerested", "_1_chapter.qmd")
    )
    resolve_include_chain(main, "Laerested/HINN/1_chapter.qmd")
  }

  testthat::expect_equal(write_chain("../../_1_chapter.qmd")$content, "REAL CHAPTER CONTENT")

  # The stub that includes itself ...
  cycle <- write_chain("../_1_chapter.qmd")
  testthat::expect_identical(cycle$content, NA_character_)
  testthat::expect_identical(utils::tail(cycle$visited, 2), rep("Laerested/_1_chapter.qmd", 2))
  # ... and the one that leaves main_directory.
  testthat::expect_identical(write_chain("../../../_1_chapter.qmd")$content, NA_character_)
})

testthat::test_that("include chains visit every stub and end at the source, at every depth", {
  for (depth in include_chain_depths) {
    main <- local_mesos_project()

    suppressMessages(saros.base::setup_mesos_structure(
      main_directory = main,
      files_to_process = fs::path(main, "_1_chapter.qmd"),
      mesos_groups = list(Laerested = c("HINN", "UiO")),
      mesos_var_subfolder = depth$subfolder
    ))

    for (group in c("HINN", "UiO")) {
      page <- paste(depth$group_parent, group, "1_chapter.qmd", sep = "/")
      chain <- resolve_include_chain(main, page)
      testthat::expect_identical(chain$visited, c(page, depth$stubs, "_1_chapter.qmd"), info = page)
      testthat::expect_identical(chain$content, "REAL CHAPTER CONTENT", info = page)
    }
  }
})

testthat::test_that("Quarto renders the generated pages, with the text of every stub (#276)", {
  # The question the tests above can only model. It needs Quarto alone: the
  # pages hold no R, so neither `saros` nor `gt` is involved.
  testthat::skip_on_cran()
  testthat::skip_if_not_installed("quarto")
  quarto_bin <- tryCatch(quarto::quarto_path(), error = function(e) NULL)
  testthat::skip_if(is.null(quarto_bin) || !nzchar(quarto_bin), "Quarto CLI not found")
  local_package_under_test()

  for (depth in include_chain_depths) {
    main <- local_mesos_project()
    cat("project:\n  type: website\n", file = fs::path(main, "_quarto.yml"))

    suppressMessages(saros.base::setup_mesos_structure(
      main_directory = main,
      files_to_process = fs::path(main, "_1_chapter.qmd"),
      mesos_groups = list(Laerested = c("HINN", "UiO")),
      mesos_var_subfolder = depth$subfolder
    ))

    # A project can add text of its own to a stub, for all the groups below it.
    # A chain that skips a stub would lose that text and still render.
    markers <- paste0("STUBTEXT", seq_along(depth$stubs))
    for (i in seq_along(depth$stubs)) {
      cat("\n", markers[i], "\n", sep = "", file = fs::path(main, depth$stubs[i]), append = TRUE)
    }

    # The whole project: Quarto follows the includes of every page in it, also
    # when it is asked for one.
    info <- depth$group_parent
    testthat::expect_no_error(
      withr::with_dir(main, quarto::quarto_render(as_job = FALSE, quiet = TRUE))
    )
    for (group in c("HINN", "UiO")) {
      html <- fs::path(main, "_site", depth$group_parent, group, "1_chapter.html")
      testthat::expect_true(fs::file_exists(html), info = info)
      if (!fs::file_exists(html)) next
      text <- paste(readLines(html, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
      for (wanted in c("REAL CHAPTER CONTENT", markers)) {
        testthat::expect_true(grepl(wanted, text, fixed = TRUE), info = paste(info, group, wanted))
      }
    }
  }
})

################################################################################
testthat::test_that("an empty main_directory still gets a stub at the mesos_var level", {
  # setup_mesos(main_directory = character()) -- the GH #188 usage -- puts the
  # authored sources in the working directory, which is *not* part of
  # full_dir_path. Every level in full_dir_path is therefore an intermediate
  # one, including the outermost, so all of them need a stub. Skipping the
  # outermost here would leave the group stubs' "../" pointing at nothing.
  # The outermost reaches the working directory from the page, two levels up.
  result <- saros.base:::create_includes_content_path_df(
    files_to_process = "_file1.md",
    mesos_var = "mesos",
    mesos_groups_abbr = c("groupA", "groupB"),
    mesos_groups_pretty = c("Group A", "Group B")
  )

  testthat::expect_true("mesos/_file1.md" %in% as.character(result$path))
  testthat::expect_identical(
    result$content[match(
      c("mesos/groupA/file1.md", "mesos/groupB/file1.md", "mesos/_file1.md"),
      as.character(result$path)
    )],
    c(
      "{{< include \"../_file1.md\" >}}",
      "{{< include \"../_file1.md\" >}}",
      "{{< include \"../../_file1.md\" >}}"
    )
  )
})

testthat::test_that("setup_mesos() with no main_directory builds a resolvable chain", {
  working_dir <- withr::local_tempdir()
  writeLines("REAL CHAPTER CONTENT", fs::path(working_dir, "_1_chapter.qmd"))

  withr::with_dir(working_dir, {
    suppressMessages(saros.base::setup_mesos(
      main_directory = character(),
      files_to_process = "_1_chapter.qmd",
      mesos_df = list(Laerested = data.frame(Laerested = c("HINN", "UiO"))),
      read_syntax_pattern = NULL,
      read_syntax_replacement = NULL
    ))
  })

  # The intermediate stub exists ...
  testthat::expect_true(fs::file_exists(fs::path(working_dir, "Laerested", "_1_chapter.qmd")))
  # ... the chain reaches the source ...
  for (group in c("HINN", "UiO")) {
    testthat::expect_equal(
      resolve_include_chain(working_dir, fs::path("Laerested", group, "1_chapter.qmd"))$content,
      "REAL CHAPTER CONTENT",
      info = group
    )
  }
  # ... and the source itself is untouched.
  testthat::expect_equal(
    paste(readLines(fs::path(working_dir, "_1_chapter.qmd"), warn = FALSE), collapse = "\n"),
    "REAL CHAPTER CONTENT"
  )
})

################################################################################
testthat::test_that("a multi-component mesos_var_subfolder nests rather than erroring", {
  main <- local_mesos_project()

  testthat::expect_no_error(suppressMessages(
    saros.base::setup_mesos_structure(
      main_directory = main,
      files_to_process = fs::path(main, "_1_chapter.qmd"),
      mesos_groups = list(Laerested = "HINN"),
      mesos_var_subfolder = "Rapport/Del1"
    )
  ))

  # Nested, one _metadata.yml per level ...
  testthat::expect_true(fs::file_exists(fs::path(main, "Laerested", "Rapport", "_metadata.yml")))
  testthat::expect_true(fs::file_exists(fs::path(main, "Laerested", "Rapport", "Del1", "_metadata.yml")))
  # ... and never as a sibling of the first component.
  testthat::expect_false(fs::dir_exists(fs::path(main, "Laerested", "Del1")))

  # Group folders sit below the full nested path.
  testthat::expect_true(fs::dir_exists(fs::path(main, "Laerested", "Rapport", "Del1", "HINN")))
})
