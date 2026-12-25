# Source files that are not in `main_directory` (GH #331).
#
# The stubs that the mesos functions write end in `main_directory`. Where the
# source file is kept elsewhere, nothing there led on to it, so no page
# rendered, and both functions finished without a word. Both examples of
# ?setup_mesos_structure have this layout.
#
# The stub in `main_directory` is what replaced the source files in #212, so the
# tests here also check that no file with someone's text is written over.

# A project folder with one source file and its data, set up for two groups.
#
# `at` is the folder of the source file and `main` is `main_directory`, both as
# seen from the project folder. Returns the project folder.
local_layout <- function(at, main, name = "_1_Ch1.qmd", envir = parent.frame()) {
  root <- withr::local_tempdir(.local_envir = envir)
  # Spelled as the functions spell it. On some systems the temporary folder is
  # a link, or has a short name.
  root <- normalizePath(root, winslash = "/")
  fs::dir_create(fs::path(root, at, "1_Ch1"))
  saveRDS(1, fs::path(root, at, "1_Ch1", "data_1_Ch1.rds"))
  writeLines(
    c("SOURCE TEXT", "d <- readRDS('1_Ch1/data_1_Ch1.rds')"),
    fs::path(root, at, name)
  )
  root
}

run_mesos <- function(fn, root, at, main, name = "_1_Ch1.qmd",
                      mesos_df = list(data.frame(f_uni = c("A", "B"))), ...) {
  source_file <- as.character(fs::path_norm(fs::path(root, at, name)))
  if (fn == "setup_mesos") {
    saros.base::setup_mesos(
      main_directory = as.character(fs::path(root, main)),
      files_to_process = source_file, mesos_df = mesos_df, ...
    )
  } else {
    saros.base::setup_mesos_structure(
      main_directory = as.character(fs::path(root, main)),
      files_to_process = source_file, mesos_groups = mesos_df, ...
    )
  }
}

# Follows the includes from a page as Quarto does, every target from the folder
# of the page. Returns the last file, or NA if the chain breaks or goes round.
end_of_chain <- function(page) {
  visited <- character()
  current <- as.character(fs::path_norm(page))
  repeat {
    if (current %in% visited || !file.exists(current)) {
      return(NA_character_)
    }
    visited <- c(visited, current)
    text <- paste(readLines(current, warn = FALSE), collapse = "\n")
    target <- regmatches(text, regexpr('(?<=include ")[^"]+', text, perl = TRUE))
    if (length(target) == 0) {
      return(current)
    }
    current <- as.character(fs::path_norm(fs::path(dirname(page), target)))
  }
}

# Does every page lead to the source file, and the data path in it to the data?
expect_pages_reach <- function(root, main, at, name = "_1_Ch1.qmd", n = 2, info = NULL) {
  source_file <- as.character(fs::path_norm(fs::path(root, at, name)))
  page_name <- sub("^_", "", name)
  pages <- fs::dir_ls(fs::path_norm(fs::path(root, main)), recurse = TRUE, type = "file")
  pages <- as.character(pages[basename(pages) == page_name & pages != source_file])
  testthat::expect_length(pages, n)
  ends <- vapply(pages, end_of_chain, character(1), USE.NAMES = FALSE)
  testthat::expect_identical(ends, rep(source_file, n), info = info)
  lines <- readLines(source_file, warn = FALSE)
  testthat::expect_identical(lines[1], "SOURCE TEXT", info = info)
  written <- eval(parse(text = sub("^d <- readRDS", "c", lines[2]))[[1]])
  testthat::expect_identical(
    file.exists(file.path(dirname(pages), written)), rep(TRUE, n),
    info = paste(info, written)
  )
}

layouts <- list(
  "in main_directory" = list(at = "out", main = "out"),
  "one folder above" = list(at = ".", main = "out"),
  "two folders above" = list(at = ".", main = "reports/2024"),
  "a folder beside it" = list(at = "templates/mesos", main = "reports/2024"),
  "a folder in it" = list(at = "out/sources", main = "out"),
  "a name with special characters" = list(at = "it's a$1 b\u00f8k (x)", main = "out")
)

testthat::test_that("the pages reach the source files and the data wherever these are (#331)", {
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    for (layout in names(layouts)) {
      for (sub in list(character(), "Rapport", "Rapport/Del1")) {
        at <- layouts[[layout]]$at
        main <- layouts[[layout]]$main
        root <- local_layout(at, main)
        for (run in 1:2) {
          info <- paste0(fn, ", ", layout, ", '", sub, "', run ", run)
          suppressMessages(run_mesos(fn, root, at, main, mesos_var_subfolder = sub))
          expect_pages_reach(root, main, at, info = info)
        }
        # A stub in `main_directory` only where the source file is not there.
        testthat::expect_identical(
          readLines(fs::path(root, main, "_1_Ch1.qmd"), warn = FALSE)[1] == "SOURCE TEXT",
          layout == "in main_directory",
          info = info
        )
      }
    }
  }
})

testthat::test_that("a source file without an underscore is reached as well (#331)", {
  # The stubs look for `_1_Ch1.qmd` in `main_directory`, so this one was not
  # found in `main_directory` either.
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    for (at in c("out", ".")) {
      root <- local_layout(at, "out", name = "1_Ch1.qmd")
      suppressMessages(run_mesos(fn, root, at, "out", name = "1_Ch1.qmd"))
      expect_pages_reach(root, "out", at, name = "1_Ch1.qmd", info = paste(fn, at))
    }
  }
})

testthat::test_that("setup_mesos() without a main_directory reaches source files elsewhere (#331)", {
  for (at in c(".", "templates", "..")) {
    for (name in c("_1_Ch1.qmd", "1_Ch1.qmd")) {
      info <- paste(at, name)
      root <- local_layout(fs::path("project", at), "project", name = name)
      withr::with_dir(fs::path(root, "project"), {
        suppressWarnings(suppressMessages(saros.base::setup_mesos(
          files_to_process = as.character(fs::path(at, name)),
          mesos_df = list(data.frame(f_uni = c("A", "B")))
        )))
      })
      expect_pages_reach(root, "project/f_uni", fs::path("project", at), name = name, info = info)
      # The stub must not be a page of its own, which Quarto would render from
      # a folder that its path does not fit.
      in_main <- basename(fs::dir_ls(fs::path(root, "project"), glob = "*.qmd"))
      testthat::expect_identical(in_main, if (at == ".") name else "_1_Ch1.qmd", info = info)
    }
  }
})

testthat::test_that("source files in different folders get a path each (#331)", {
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    root <- local_layout("out", "out", name = "_1_Ch1.qmd")
    fs::dir_create(fs::path(root, "shared", "1_Ch1"))
    saveRDS(1, fs::path(root, "shared", "1_Ch1", "data_1_Ch1.rds"))
    writeLines(
      c("SOURCE TEXT", "d <- readRDS('1_Ch1/data_1_Ch1.rds')"), fs::path(root, "shared", "_2.qmd")
    )
    files <- as.character(fs::path(root, c("out/_1_Ch1.qmd", "shared/_2.qmd")))
    args <- list(main_directory = as.character(fs::path(root, "out")), files_to_process = files)
    df <- list(data.frame(f_uni = c("A", "B")))
    suppressMessages(if (fn == "setup_mesos") {
      do.call(saros.base::setup_mesos, c(args, list(mesos_df = df)))
    } else {
      do.call(saros.base::setup_mesos_structure, c(args, list(mesos_groups = df)))
    })
    expect_pages_reach(root, "out", "out", name = "_1_Ch1.qmd", info = fn)
    expect_pages_reach(root, "out", "shared", name = "_2.qmd", info = fn)
    testthat::expect_false(readLines(files[1])[2] == readLines(files[2])[2])
  }
})

testthat::test_that("a file in main_directory that is not a stub is never written over (#331, #212)", {
  stub <- function(path) paste0('{{< include "', path, '" >}}')
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    # Someone's own file of the same name, also when it has an include in it.
    for (own in list("MY TEXT", c("MY TEXT", stub("../../../_1_Ch1.qmd")), stub("../_other.qmd"), "")) {
      root <- local_layout(".", "out")
      in_main <- fs::path(root, "out", "_1_Ch1.qmd")
      fs::dir_create(dirname(in_main))
      writeLines(own, in_main)
      testthat::expect_message(run_mesos(fn, root, ".", "out"), "not written by this function")
      testthat::expect_identical(readLines(in_main), own, info = fn)
    }
    # A stub of an earlier run is renewed, here one for another depth.
    root <- local_layout(".", "out")
    in_main <- fs::path(root, "out", "_1_Ch1.qmd")
    fs::dir_create(dirname(in_main))
    writeLines(stub("../../../_1_Ch1.qmd"), in_main)
    suppressMessages(run_mesos(fn, root, ".", "out", mesos_var_subfolder = "Rapport"))
    testthat::expect_identical(readLines(in_main), stub("../../../../_1_Ch1.qmd"), info = fn)
    expect_pages_reach(root, "out", ".", info = fn)
  }
})

testthat::test_that("a source file in a folder that gets stubs stops the function in time (#331)", {
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    for (at in c("out/f_uni", "out/f_uni/Rapport")) {
      root <- local_layout(at, "out")
      before <- fs::dir_ls(root, recurse = TRUE)
      source_file <- fs::path(root, at, "_1_Ch1.qmd")
      text <- readLines(source_file)
      testthat::expect_error(
        suppressMessages(run_mesos(fn, root, at, "out", mesos_var_subfolder = "Rapport")),
        "would overwrite them"
      )
      # Nothing is written, and the source file is as it was.
      testthat::expect_identical(fs::dir_ls(root, recurse = TRUE), before, info = paste(fn, at))
      testthat::expect_identical(readLines(source_file), text, info = paste(fn, at))
    }
  }
})

# Every file below a folder with its text, to see that nothing was written.
files_and_text <- function(root) {
  files <- list.files(root, recursive = TRUE, all.files = TRUE)
  stats::setNames(lapply(file.path(root, files), readLines, warn = FALSE), files)
}

# Runs one of the two functions on several files, given as seen from `root`.
run_on_files <- function(fn, root, files, ...) {
  groups <- list(data.frame(f_uni = c("A", "B")))
  suppressWarnings(suppressMessages(if (fn == "setup_mesos") {
    saros.base::setup_mesos(
      main_directory = file.path(root, "out"), files_to_process = file.path(root, files),
      mesos_df = groups, ...
    )
  } else {
    saros.base::setup_mesos_structure(
      main_directory = file.path(root, "out"), files_to_process = file.path(root, files),
      mesos_groups = groups, ...
    )
  }))
}

local_files <- function(files, envir = parent.frame()) {
  root <- normalizePath(withr::local_tempdir(.local_envir = envir), winslash = "/")
  for (file in file.path(root, files)) {
    fs::dir_create(dirname(file))
    writeLines(c(paste("TEXT OF", basename(dirname(file)), basename(file)), "d <- readRDS('d.rds')"), file)
  }
  root
}

testthat::test_that("two source files for one page stop the function in time (#331)", {
  # The stub in `main_directory` can lead on to one file. The other was left out
  # of the report without a word.
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    for (files in list(c("a/_ch.qmd", "b/_ch.qmd"), c("a/ch.qmd", "a/_ch.qmd"), c("a/_ch.qmd", "x/_other.qmd", "b/ch.qmd"))) {
      root <- local_files(files)
      before <- files_and_text(root)
      testthat::expect_error(run_on_files(fn, root, files), "needs a name of its own", info = paste(fn, files[1]))
      testthat::expect_identical(files_and_text(root), before, info = paste(fn, files[1]))
    }
  }

  # Without a `main_directory`, a source file in the working directory keeps its
  # name, so the two files for this page differ in name.
  root <- local_files(c("ch.qmd", "a/_ch.qmd"))
  before <- files_and_text(root)
  withr::with_dir(root, testthat::expect_error(
    suppressWarnings(suppressMessages(saros.base::setup_mesos(
      files_to_process = c("ch.qmd", "a/_ch.qmd"), mesos_df = list(data.frame(f_uni = c("A", "B")))
    ))),
    "needs a name of its own"
  ))
  testthat::expect_identical(files_and_text(root), before)
})

testthat::test_that("files that only look like two sources for one page do not stop the function (#331)", {
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    shown <- function(root) readLines(end_of_chain(file.path(root, "out/f_uni/A/ch.qmd")), warn = FALSE)[1]

    # Both in `main_directory`: this rendered before, with the same text.
    files <- c("out/ch.qmd", "out/_ch.qmd")
    root <- local_files(files)
    run_on_files(fn, root, files)
    testthat::expect_identical(shown(root), "TEXT OF out _ch.qmd", info = fn)

    # One file, spelled in two ways.
    root <- local_files("a/_ch.qmd")
    run_on_files(fn, root, c("a/_ch.qmd", "a/../a/_ch.qmd"))
    testthat::expect_identical(shown(root), "TEXT OF a _ch.qmd", info = fn)

    # A second run on every file there is, the stub of the first one included.
    run_on_files(fn, root, c("a/_ch.qmd", "out/_ch.qmd"))
    testthat::expect_identical(shown(root), "TEXT OF a _ch.qmd", info = fn)
  }
})

testthat::test_that("a replacement is one string or one for each file, in both functions (#331)", {
  # Two for three files were recycled, so that a file got the path of another.
  files <- c("out/_1.qmd", "out/_2.qmd", "out/_3.qmd")
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    root <- local_files(files)
    before <- files_and_text(root)
    for (bad in list(c("X", "Y"), character(), NA_character_, 1)) {
      testthat::expect_error(run_on_files(fn, root, files, read_syntax_replacement = bad), "read_syntax_replacement", info = fn)
    }
    for (bad in list(c("X", "Y"), character(), NA_character_, 1)) {
      testthat::expect_error(run_on_files(fn, root, files, read_syntax_pattern = bad), "read_syntax_pattern", info = fn)
    }
    testthat::expect_identical(files_and_text(root), before, info = fn)

    run_on_files(fn, root, files, read_syntax_replacement = paste0("readRDS('", c("X", "Y", "Z"), "/"))
    testthat::expect_identical(
      vapply(file.path(root, files), function(f) readLines(f)[2], character(1), USE.NAMES = FALSE),
      paste0("d <- readRDS('", c("X", "Y", "Z"), "/d.rds')"),
      info = fn
    )
  }
})

testthat::test_that("a source file that no page includes is not changed (#331)", {
  raw <- "d <- readRDS('1_Ch1/data_1_Ch1.rds')"
  # `own` is the file that is in `main_directory` before the run.
  run <- function(fn, own) {
    root <- local_layout(".", "out", envir = parent.frame())
    fs::dir_create(fs::path(root, "out"))
    writeLines(own, fs::path(root, "out", "_1_Ch1.qmd"))
    said <- testthat::capture_messages(run_mesos(fn, root, ".", "out"))
    list(
      root = root, said = gsub("\\s+", " ", paste(said, collapse = " ")),
      line = readLines(fs::path(root, "_1_Ch1.qmd"))[2]
    )
  }
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    # The last two include a file whose name only ends in the same way, and a
    # file of the same name in another folder. A file with that include alone
    # would be a stub of an earlier run, and is renewed.
    for (own in list(
      "MY TEXT", "See _1_Ch1.qmd", '{{< include "../../../other_1_Ch1.qmd" >}}',
      c("MY TEXT", '{{< include "../../../elsewhere/_1_Ch1.qmd" >}}')
    )) {
      r <- run(fn, own)
      info <- paste(fn, paste(own, collapse = " | "))
      testthat::expect_identical(r$line, raw, info = info)
      testthat::expect_match(r$said, "The pages include it, and not", fixed = TRUE, info = info)
    }

    # A stub with a text added to it, or written by hand, leads on to the source
    # file, so the data path has to be right from the pages.
    for (own in list(
      c("MY TEXT", "", '{{< include "../../../_1_Ch1.qmd" >}}'),
      "{{< include ../../../_1_Ch1.qmd >}}"
    )) {
      r <- run(fn, own)
      testthat::expect_false(identical(r$line, raw), info = paste(fn, own[1]))
      testthat::expect_match(r$said, "through it", fixed = TRUE, info = paste(fn, own[1]))
      testthat::expect_no_match(r$said, "and not", fixed = TRUE, info = paste(fn, own[1]))
      if (length(own) > 1) expect_pages_reach(r$root, "out", ".", info = fn)
    }

    # Both in `main_directory`: the pages include the one with the underscore.
    files <- c("out/ch.qmd", "out/_ch.qmd")
    root <- local_files(files)
    run_on_files(fn, root, files)
    testthat::expect_identical(readLines(file.path(root, files[1]))[2], "d <- readRDS('d.rds')", info = fn)
    testthat::expect_identical(readLines(file.path(root, files[2]))[2], "d <- readRDS('../../d.rds')", info = fn)
  }
})

testthat::test_that("a path that an include cannot hold stops the function in time (#331)", {
  # Folders can have such names on Linux and macOS, where fs reads a backslash
  # as a separator all the same. The source file need not exist for the check,
  # which comes before anything is read or written.
  main <- withr::local_tempdir()
  stubs_for <- function(folder) {
    main_directory_stubs(
      files_to_process = paste0(dirname(main), "/", folder, "/_ch.qmd"), main_directory = main,
      mesos_df = list(data.frame(f_uni = c("A", "B"))), mesos_var_subfolder = character(),
      prefix = '{{< include "', suffix = '" >}}'
    )$stubs
  }
  testthat::local_mocked_bindings(is_windows = function() FALSE)
  for (folder in c('it"s', "back\\slash")) {
    testthat::expect_error(stubs_for(folder), "double quote or a backslash", info = folder)
  }
  testthat::expect_identical(length(fs::dir_ls(main, all = TRUE)), 0L)
  # Positive control: the same call with a plain name gives a stub.
  testthat::expect_identical(nrow(stubs_for("plain")), 1L)

  # On Windows a backslash separates folders.
  testthat::local_mocked_bindings(is_windows = function() TRUE)
  testthat::expect_match(stubs_for("back\\slash")$content, "back/slash/_ch.qmd", fixed = TRUE)
})

testthat::test_that("a source file at the place of an index page stops the function in time (#331)", {
  # Windows and macOS see INDEX.qmd as the same file as index.qmd.
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    for (files in c("out/f_uni/index.qmd", "out/f_uni/INDEX.qmd")) {
      root <- local_files(files)
      before <- files_and_text(root)
      testthat::expect_error(run_on_files(fn, root, files), "cannot be in a folder that gets stubs", info = paste(fn, files))
      testthat::expect_identical(files_and_text(root), before, info = paste(fn, files))
    }
  }
})

testthat::test_that("names that differ in case only count as one (#331)", {
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    # Two source files that would share a page, and its stub in main_directory
    files <- c("a/_Ch.qmd", "b/_ch.qmd")
    root <- local_files(files)
    before <- files_and_text(root)
    testthat::expect_error(run_on_files(fn, root, files), "needs a name of its own", info = fn)
    testthat::expect_identical(files_and_text(root), before, info = fn)

    # A source file where a stub for another one would be written
    files <- c("x/_ch.qmd", "out/f_uni/_CH.qmd")
    root <- local_files(files)
    before <- files_and_text(root)
    testthat::expect_error(run_on_files(fn, root, files), "cannot be in a folder that gets stubs", info = fn)
    testthat::expect_identical(files_and_text(root), before, info = fn)
  }
})

testthat::test_that("pages at different depths include a source file kept elsewhere from the folder of the project (#331, #338)", {
  # One path from the pages cannot be right for both depths, so the stub in
  # main_directory takes it from the folder of the Quarto project.
  two_vars <- list(data.frame(f_uni = c("A", "B")), data.frame(region = c("North", "South")))
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    root <- local_layout(".", "out")
    # Without a data path, so that the stub is what needs the project.
    writeLines("SOURCE TEXT", fs::path(root, "_1_Ch1.qmd"))
    testthat::expect_error(
      suppressMessages(run_mesos(
        fn, root, ".", "out",
        mesos_df = two_vars, mesos_var_subfolder = c("", "Rapport")
      )),
      "lie at different depths",
      info = fn
    )
    testthat::expect_false(fs::dir_exists(fs::path(root, "out", "f_uni")), info = fn)

    writeLines(c("project:", "  type: website"), fs::path(root, "_quarto.yml"))
    suppressMessages(run_mesos(
      fn, root, ".", "out",
      mesos_df = two_vars, mesos_var_subfolder = c("", "Rapport")
    ))
    testthat::expect_identical(
      readLines(fs::path(root, "out", "_1_Ch1.qmd")), "{{< include \"/_1_Ch1.qmd\" >}}",
      info = fn
    )
  }
  # In `main_directory` the include paths fit every depth, and no project is
  # needed.
  root <- local_layout("out", "out")
  writeLines("SOURCE TEXT", fs::path(root, "out", "_1_Ch1.qmd"))
  testthat::expect_no_error(suppressMessages(run_mesos(
    "setup_mesos_structure", root, "out", "out",
    mesos_df = two_vars, mesos_var_subfolder = c("", "Rapport")
  )))
})

testthat::test_that("source files on another drive are refused before anything is written (#331)", {
  testthat::skip_on_os(c("mac", "linux", "solaris"))
  testthat::expect_error(
    saros.base:::path_to_mesos_sources("Q:/templates/_1_Ch1.qmd", "C:/reports"),
    "same drive"
  )
  # The letter case of a drive makes no difference.
  testthat::expect_identical(
    saros.base:::path_to_mesos_sources("q:/templates/_1_Ch1.qmd", "Q:/reports"), "../templates/"
  )
})

testthat::test_that("a folder is recognised however its path is spelled (#331)", {
  # Taken for two folders, `main_directory` would get a stub over the source
  # file, or a path from one spelling to the other.
  root <- local_layout("out", "out")
  main <- fs::path(root, "out")
  source_file <- as.character(fs::path(main, "_1_Ch1.qmd"))
  if (.Platform$OS.type == "windows") {
    spellings <- c(toupper(main), utils::shortPathName(main), gsub("/", "\\", main, fixed = TRUE))
  } else {
    spellings <- as.character(fs::path(root, "link"))
    testthat::skip_if_not(file.symlink(main, spellings))
  }
  spellings <- c(spellings, paste0(main, "/"), paste0(main, "/../out"))
  for (spelling in spellings) {
    testthat::expect_identical(
      saros.base:::path_to_mesos_sources(source_file, spelling), "", info = spelling
    )
    suppressMessages(saros.base::setup_mesos_structure(
      main_directory = spelling, files_to_process = source_file,
      mesos_groups = list(f_uni = c("A", "B"))
    ))
    expect_pages_reach(root, "out", "out", info = spelling)
  }
  # A folder that does not exist yet, below one that does.
  testthat::expect_identical(
    saros.base:::path_to_mesos_sources(source_file, fs::path(spellings[1], "new", "er")), "../../"
  )
})

testthat::test_that("Quarto renders both examples of ?setup_mesos_structure (#331)", {
  # As they stand on the help page, run in a folder that holds the source files.
  testthat::skip_on_cran()
  testthat::skip_if_not_installed("quarto")
  path <- tryCatch(quarto::quarto_path(), error = function(e) NULL)
  testthat::skip_if(is.null(path) || !nzchar(path), "Quarto CLI not found")
  local_package_under_test()

  root <- withr::local_tempdir()
  withr::local_dir(root)
  for (name in c("report", "index", "analysis")) {
    writeLines(
      c("---", "title: Example", "---", "", paste("SOURCE TEXT OF", name)), paste0("_", name, ".qmd")
    )
  }
  writeLines(c("project:", "  type: default"), "_quarto.yml")

  suppressMessages({
    saros.base::setup_mesos_structure(
      main_directory = "reports/2024",
      files_to_process = c("_report.qmd", "_index.qmd"),
      mesos_groups = list(
        region = c("North", "South", "East", "West"),
        department = c("Sales", "Marketing", "IT")
      )
    )
    saros.base::setup_mesos_structure(
      main_directory = "./output",
      files_to_process = "_analysis.qmd",
      mesos_groups = list(country = c("Norway", "Sweden", "Denmark")),
      mesos_var_subfolder = "reports/Q1"
    )
  })
  testthat::expect_no_error(quarto::quarto_render(as_job = FALSE, quiet = TRUE))

  pages <- c(
    paste0("reports/2024/region/", c("North", "South", "East", "West")),
    paste0("reports/2024/department/", c("Sales", "Marketing", "IT"))
  )
  pages <- c(
    paste0(pages, "/report"), paste0(pages, "/index"),
    paste0("output/country/reports/Q1/", c("Norway", "Sweden", "Denmark"), "/analysis")
  )
  for (page in pages) {
    html <- paste0(page, ".html")
    testthat::expect_true(file.exists(html), info = page)
    if (!file.exists(html)) next
    testthat::expect_true(
      any(grepl(paste("SOURCE TEXT OF", basename(page)), readLines(html, warn = FALSE), fixed = TRUE)),
      info = page
    )
  }
})
