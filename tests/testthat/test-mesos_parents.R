# GH #338. Mesos groups under the units they belong to, such as programmes
# under their institution and campus: mesos_df_from_data() with `title_vars`,
# `parent_vars` and named `mesos_vars`, the folders that setup_mesos() and
# setup_mesos_structure() make for them, the data paths of pages that lie at
# different depths, and mesos_leave_out() for the folders of parents.

# Four programmes. Two institutions have a "Nursing", and HVL has one in two
# campuses, so the code tells them apart and the name is the title.
programmes <- function() {
  data.frame(
    institution = rep(c("HVL", "HVL", "HVL", "UiB"), c(4, 3, 2, 5)),
    campus = rep(c("Bergen", "Forde", "Bergen", "Bergen"), c(4, 3, 2, 5)),
    programme_code = rep(c("HVL-NUR-B", "HVL-NUR-F", "HVL-ENG-B", "UIB-NUR"), c(4, 3, 2, 5)),
    programme_name = rep(c("Nursing", "Nursing", "Engineering", "Nursing"), c(4, 3, 2, 5)),
    subject = rep(c("Health", "Health", "Technology", "Health"), c(4, 3, 2, 5)),
    stringsAsFactors = FALSE
  )
}

decide_tree <- function(data = programmes(), ...) {
  suppressMessages(saros.base::mesos_df_from_data(data, ...))
}

# Institutions, and the programmes under their institution and campus and
# under their subject area: pages at three depths.
three_trees <- function(data = programmes(), ...) {
  decide_tree(
    data,
    mesos_vars = c("institution", programme = "programme_code", programme_by_subject = "programme_code"),
    title_vars = c(programme = "programme_name", programme_by_subject = "programme_name"),
    parent_vars = list(programme = c("institution", "campus"), programme_by_subject = "subject"),
    ...
  )
}

# A Quarto project with a source file in `mesos/` that reads `data.rds` there.
tree_project <- function(envir = parent.frame(), quarto = TRUE,
                         source_lines = "x <- readRDS('data.rds')") {
  project <- withr::local_tempdir(.local_envir = envir)
  if (quarto) writeLines(c("project:", "  type: website"), fs::path(project, "_quarto.yml"))
  main <- fs::path(project, "mesos")
  fs::dir_create(main)
  writeLines(source_lines, fs::path(main, "_ch.qmd"))
  saveRDS(1, fs::path(main, "data.rds"))
  list(project = project, main = main, source = fs::path(main, "_ch.qmd"))
}

setup_tree <- function(p, mesos_df, fn = "setup_mesos", ...) {
  suppressMessages(if (fn == "setup_mesos") {
    saros.base::setup_mesos(main_directory = p$main, files_to_process = p$source, mesos_df = mesos_df, ...)
  } else {
    saros.base::setup_mesos_structure(main_directory = p$main, files_to_process = p$source, mesos_groups = mesos_df, ...)
  })
}

files_in <- function(dir) {
  sort(as.character(fs::path_rel(fs::dir_ls(dir, recurse = TRUE, type = "file", all = TRUE), dir)))
}

contents_of <- function(dir) {
  files <- files_in(dir)
  stats::setNames(lapply(files, function(.x) readLines(fs::path(dir, .x), warn = FALSE)), files)
}

# The file that a page ends at, following its includes as Quarto does: a
# relative target from the folder of the page, and one that starts with `/`
# from the folder of the project.
end_of_tree_chain <- function(page, project) {
  file <- page
  for (step in 1:20) {
    text <- readLines(file, warn = FALSE)
    target <- regmatches(text, regexec("\\{\\{< include \"([^\"]+)\" >\\}\\}", text))
    target <- unlist(lapply(target, function(.x) .x[2]))
    target <- target[!is.na(target)]
    if (length(target) == 0) {
      return(as.character(fs::path_real(file)))
    }
    file <- if (startsWith(target[1], "/")) {
      fs::path(project, sub("^/", "", target[1]))
    } else {
      fs::path(dirname(page), target[1])
    }
  }
  NA_character_
}

error_message <- function(expr) {
  err <- testthat::expect_error(expr)
  gsub("[[:space:]]+", " ", cli::ansi_strip(conditionMessage(err)))
}

## mesos_df_from_data() --------------------------------------------------------

testthat::test_that("mesos_df_from_data() gives each named mesos variable the titles and parents of its groups (#338)", {
  res <- three_trees()
  testthat::expect_named(res$mesos_df, c("institution", "programme", "programme_by_subject"))
  # Without a title, parents or a name of its own, as before.
  testthat::expect_identical(res$mesos_df$institution, data.frame(institution = c("HVL", "UiB")))
  codes <- c("HVL-NUR-B", "HVL-NUR-F", "HVL-ENG-B", "UIB-NUR")
  titles <- c("Nursing", "Nursing", "Engineering", "Nursing")
  testthat::expect_identical(res$mesos_df$programme, data.frame(
    programme_code = codes, .title = titles,
    .level_1 = c("HVL", "HVL", "HVL", "UiB"), .level_2 = c("Bergen", "Forde", "Bergen", "Bergen")
  ))
  testthat::expect_identical(res$mesos_df$programme_by_subject, data.frame(
    programme_code = codes, .title = titles, .level_1 = c("Health", "Health", "Technology", "Health")
  ))
  # A column is judged once, whatever the number of its names.
  testthat::expect_identical(res$groups$group, c("HVL", "UiB", codes))
  testthat::expect_identical(res$groups$mesos_var, rep(c("institution", "programme_code"), c(2, 4)))

  said <- cli::ansi_strip(testthat::capture_messages(saros.base::mesos_df_from_data(
    programmes(),
    mesos_vars = c("institution", programme = "programme_code", programme_by_subject = "programme_code"),
    title_vars = c(programme = "programme_name", programme_by_subject = "programme_name"),
    parent_vars = list(programme = c("institution", "campus"), programme_by_subject = "subject"),
    min_n = 3
  )))
  testthat::expect_length(grep("programme_code", said, fixed = TRUE), 1)
  testthat::expect_match(said, "HVL-ENG-B (2)", fixed = TRUE, all = FALSE)
})

testthat::test_that("mesos_df_from_data() keys the other arguments by the name in mesos_vars (#338)", {
  data <- programmes()
  data$abbr <- sub("^.*-", "", data$programme_code)
  # A name of its own, with no title or parents, gets `.title`, so that
  # setup_mesos() names the folder by the name.
  res <- decide_tree(data, mesos_vars = c(prog = "programme_code"), abbreviation_vars = c(prog = "abbr"))
  testthat::expect_identical(res$mesos_df$prog, data.frame(
    programme_code = c("HVL-NUR-B", "HVL-NUR-F", "HVL-ENG-B", "UIB-NUR"),
    abbr = c("B", "F", "B", "NUR"),
    .title = c("HVL-NUR-B", "HVL-NUR-F", "HVL-ENG-B", "UIB-NUR")
  ))
  # A label of the column is kept, and the sizes are by column.
  attr(data$programme_code, "label") <- "Programme"
  sizes <- list(programme_code = data.frame(programme_code = unique(data$programme_code), size = 10))
  res <- decide_tree(
    data, mesos_vars = c(programme = "programme_code"), parent_vars = c(programme = "institution"),
    population = sizes, min_rate = 0.4
  )
  testthat::expect_identical(attr(res$mesos_df$programme$programme_code, "label"), "Programme")
  testthat::expect_identical(res$mesos_df$programme$programme_code, structure(c("HVL-NUR-B", "UIB-NUR"), label = "Programme"))
  testthat::expect_identical(res$mesos_df$programme$.level_1, c("HVL", "UiB"))
  # Unnamed, nothing changes.
  testthat::expect_identical(
    names(decide_tree(data, mesos_vars = "programme_code")$mesos_df$programme_code), "programme_code"
  )
})

testthat::test_that("mesos_df_from_data() stops where a group has more than one parent or title, or none (#338)", {
  data <- programmes()
  data$campus[5] <- "Bergen"
  said <- error_message(decide_tree(data, mesos_vars = c(p = "programme_code"), parent_vars = list(p = c("institution", "campus"))))
  testthat::expect_match(said, "Each group of `programme_code` must have one parent in `campus`.", fixed = TRUE)
  testthat::expect_match(said, "\"HVL-NUR-F\" has more than one, where a missing value counts as one.", fixed = TRUE)
  testthat::expect_no_match(said, "HVL-NUR-B", fixed = TRUE)

  data <- programmes()
  data$campus[5] <- NA
  testthat::expect_match(
    error_message(decide_tree(data, mesos_vars = c(p = "programme_code"), parent_vars = list(p = "campus"))),
    "\"HVL-NUR-F\" has more than one", fixed = TRUE
  )
  data$campus[data$programme_code == "HVL-NUR-F"] <- NA
  said <- error_message(decide_tree(data, mesos_vars = c(p = "programme_code"), parent_vars = list(p = "campus")))
  testthat::expect_match(said, "\"HVL-NUR-F\" has none.", fixed = TRUE)

  data <- programmes()
  data$programme_name[1] <- "Nurse"
  testthat::expect_match(
    error_message(decide_tree(data, mesos_vars = c(p = "programme_code"), title_vars = c(p = "programme_name"))),
    "Each group of `programme_code` must have one title in `programme_name`.", fixed = TRUE
  )
  # Positive control: the same calls go through with the data as it is.
  testthat::expect_no_error(decide_tree(
    mesos_vars = c(p = "programme_code"), title_vars = c(p = "programme_name"),
    parent_vars = list(p = c("institution", "campus"))
  ))
})

testthat::test_that("mesos_df_from_data() checks the names and the new arguments (#338)", {
  msg <- function(...) error_message(decide_tree(...))
  testthat::expect_match(msg(mesos_vars = c(a = "institution", a = "campus")), "each once", fixed = TRUE)
  testthat::expect_match(msg(mesos_vars = c("institution", "institution")), "each once", fixed = TRUE)
  testthat::expect_match(msg(mesos_vars = c("institution", institution = "campus")), "each once", fixed = TRUE)
  testthat::expect_match(msg(mesos_vars = c(`a/b` = "institution")), "a name cannot be a path", fixed = TRUE)
  testthat::expect_match(msg(mesos_vars = c(`..` = "institution")), "a name cannot be a path", fixed = TRUE)
  testthat::expect_match(
    msg(mesos_vars = c(p = "programme_code"), title_vars = c(programme_code = "programme_name")),
    "`title_vars` names \"programme_code\", which is not in `mesos_vars`.", fixed = TRUE
  )
  testthat::expect_match(
    msg(mesos_vars = c(p = "programme_code"), parent_vars = list(p = "region")),
    "`data` has no column \"region\", named in `parent_vars`.", fixed = TRUE
  )
  testthat::expect_match(
    msg(mesos_vars = c(p = "programme_code"), title_vars = c(p = "programme_name", p = "subject")),
    "`title_vars` must be a named character vector", fixed = TRUE
  )
  testthat::expect_match(
    msg(mesos_vars = c(p = "programme_code"), title_vars = list(p = c("programme_name", "subject"))),
    "`title_vars` must be a named character vector", fixed = TRUE
  )
  testthat::expect_match(
    msg(mesos_vars = c(p = "programme_code"), parent_vars = list(p = character())),
    "`parent_vars` must give one or more columns for each name", fixed = TRUE
  )
  testthat::expect_match(
    msg(mesos_vars = c(p = "programme_code"), parent_vars = "institution"),
    "`parent_vars` must be a named list", fixed = TRUE
  )
  # A character vector with names is a list of one level each.
  testthat::expect_identical(
    decide_tree(mesos_vars = c(p = "programme_code"), parent_vars = c(p = "institution"))$mesos_df,
    decide_tree(mesos_vars = c(p = "programme_code"), parent_vars = list(p = "institution"))$mesos_df
  )
  # abbreviation_vars by the name, as the other two.
  testthat::expect_match(
    msg(mesos_vars = c(p = "programme_code"), abbreviation_vars = c(programme_code = "subject")),
    "`abbreviation_vars` names \"programme_code\", which is not in `mesos_vars`.", fixed = TRUE
  )
})

## The folders ---------------------------------------------------------------

testthat::test_that("setup_mesos() puts each group in the folders of its parents (#338)", {
  p <- tree_project()
  res <- three_trees()
  out <- setup_tree(p, res$mesos_df)

  units <- c("HVL-NUR-B", "HVL-NUR-F", "HVL-ENG-B", "UIB-NUR")
  testthat::expect_identical(
    transform(out$folders, folder = as.character(fs::path_rel(out$folders$folder, p$main))),
    data.frame(
      mesos_var = rep(c("institution", "programme_code"), c(2, 8)),
      group = c("HVL", "UiB", units, units),
      folder = c(
        "institution/HVL", "institution/UiB",
        "programme/HVL/Bergen/Nursing", "programme/HVL/Forde/Nursing",
        "programme/HVL/Bergen/Engineering", "programme/UiB/Bergen/Nursing",
        "programme_by_subject/Health/Nursing", "programme_by_subject/Health/Nursing_1",
        "programme_by_subject/Technology/Engineering", "programme_by_subject/Health/Nursing_2"
      ),
      parent_levels = rep(c(0L, 2L, 1L), c(2, 4, 4))
    )
  )
  pages <- fs::path(out$folders$folder, "ch.qmd")
  testthat::expect_true(all(fs::file_exists(pages)))
  # Every page includes the source file, through the folders of its parents.
  testthat::expect_identical(
    vapply(pages, end_of_tree_chain, character(1), project = p$project, USE.NAMES = FALSE),
    rep(as.character(fs::path_real(p$source)), length(pages))
  )
  testthat::expect_identical(readLines(fs::path(p$main, "programme/HVL/Bergen/Nursing/ch.qmd")), "{{< include \"../_ch.qmd\" >}}")
  testthat::expect_identical(readLines(fs::path(p$main, "programme/HVL/Bergen/_ch.qmd")), "{{< include \"../../_ch.qmd\" >}}")
  testthat::expect_identical(readLines(fs::path(p$main, "programme/HVL/_ch.qmd")), "{{< include \"../../../_ch.qmd\" >}}")
  testthat::expect_identical(readLines(fs::path(p$main, "programme/_ch.qmd")), "{{< include \"../../../../_ch.qmd\" >}}")

  # A page is filtered by the value of its group, and titled by its title.
  meta <- yaml::read_yaml(fs::path(p$main, "programme/HVL/Forde/Nursing/_metadata.yml"))
  testthat::expect_identical(meta, list(
    params = list(mesos_group = "HVL-NUR-F"), title = "Nursing",
    subtitle = "mesos - programme - HVL - Forde - Nursing", search = FALSE
  ))
  meta <- yaml::read_yaml(fs::path(p$main, "programme_by_subject/_metadata.yml"))
  testthat::expect_identical(meta, list(
    params = list(mesos_var = "programme_code", mesos_var_pretty = "programme_by_subject"),
    search = FALSE
  ))
  testthat::expect_identical(
    yaml::read_yaml(fs::path(p$main, "programme/HVL/_metadata.yml")), list(search = FALSE)
  )
  # The pages without parents are as before.
  testthat::expect_identical(
    yaml::read_yaml(fs::path(p$main, "institution/HVL/_metadata.yml")),
    list(params = list(mesos_group = "HVL"), title = "HVL", subtitle = "mesos - institution - HVL", search = FALSE)
  )
  testthat::expect_identical(readLines(fs::path(p$main, "institution/index.qmd")), c("---", "title: institution", "", "---"))
})

testthat::test_that("the index page of each parent lists what is below it (#338)", {
  p <- tree_project()
  setup_tree(p, three_trees()$mesos_df)
  front <- function(file) {
    lines <- readLines(fs::path(p$main, file))
    yaml::yaml.load(paste(lines[seq(2, which(lines == "---")[2] - 1)], collapse = "\n"))
  }
  listing <- function(contents) {
    list(contents = contents, type = "table", fields = "title", sort = "title", `sort-ui` = FALSE, `filter-ui` = FALSE)
  }
  testthat::expect_identical(front("programme/index.qmd"), list(title = "programme", listing = listing(c("*/index.qmd", "!*/*/**"))))
  testthat::expect_identical(front("programme/HVL/index.qmd"), list(title = "HVL", listing = listing(c("*/index.qmd", "!*/*/**"))))
  testthat::expect_identical(front("programme/HVL/Bergen/index.qmd"), list(title = "Bergen", listing = listing(c("*/ch.qmd", "!*/*/**"))))
  testthat::expect_identical(front("programme_by_subject/Health/index.qmd"), list(title = "Health", listing = listing(c("*/ch.qmd", "!*/*/**"))))

  # The groups are listed by their first page that takes a title, and the
  # parents of the top level from below the subfolders.
  p <- tree_project()
  writeLines("Text", fs::path(p$main, "_report.qmd"))
  suppressMessages(saros.base::setup_mesos(
    main_directory = p$main, files_to_process = c(p$source, fs::path(p$main, "_report.qmd")),
    mesos_df = list(programme = three_trees()$mesos_df$programme), mesos_var_subfolder = "Rapport"
  ))
  testthat::expect_identical(front("programme/index.qmd")$listing$contents, c("Rapport/*/index.qmd", "!Rapport/*/*/**"))
  testthat::expect_identical(front("programme/Rapport/HVL/Bergen/index.qmd")$listing$contents, c("*/report.qmd", "!*/*/**"))
  testthat::expect_true(fs::file_exists(fs::path(p$main, "programme/Rapport/HVL/Bergen/Nursing/report.qmd")))
})

testthat::test_that("the folders of the parents follow `search`, and a run again changes nothing (#338)", {
  p <- tree_project()
  mesos_df <- three_trees()$mesos_df
  setup_tree(p, mesos_df, search = TRUE)
  testthat::expect_identical(
    readLines(fs::path(p$main, "programme/HVL/_metadata.yml"))[3], "{}"
  )
  testthat::expect_null(yaml::read_yaml(fs::path(p$main, "programme/HVL/Bergen/Nursing/_metadata.yml"))$search)
  setup_tree(p, mesos_df)
  testthat::expect_identical(yaml::read_yaml(fs::path(p$main, "programme/HVL/_metadata.yml")), list(search = FALSE))
  # And back.
  setup_tree(p, mesos_df, search = TRUE)
  testthat::expect_identical(readLines(fs::path(p$main, "programme/HVL/_metadata.yml"))[3], "{}")

  before <- contents_of(p$main)
  setup_tree(p, mesos_df, search = TRUE)
  testthat::expect_identical(contents_of(p$main), before)
})

testthat::test_that("setup_mesos_structure() makes the same folders (#338)", {
  mesos_df <- three_trees()$mesos_df
  a <- tree_project()
  out_a <- setup_tree(a, mesos_df)
  b <- tree_project()
  out_b <- setup_tree(b, mesos_df, fn = "setup_mesos_structure")
  testthat::expect_identical(contents_of(b$main), contents_of(a$main))
  rel <- function(out, p) {
    transform(out$folders, folder = as.character(fs::path_rel(fs::path_real(out$folders$folder), fs::path_real(p$main))))
  }
  testthat::expect_identical(rel(out_b, b), rel(out_a, a))
  testthat::expect_named(out_b$mesos_df, names(mesos_df))
})

testthat::test_that("a folder needs a name of its own among those of its parent only (#338)", {
  p <- tree_project(quarto = FALSE)
  mesos_df <- list(prog = data.frame(
    code = c("a", "b", "c", "d", "e", "f"),
    .title = c("Nursing", "Nursing", "Nursing", "Law", "Law", "Law"),
    .level_1 = c("Oslo", "Oslo", "Bergen", "OSLO", "University of Bergen", "Oslo")
  ))
  out <- setup_tree(p, mesos_df, read_syntax_pattern = NULL)
  testthat::expect_identical(
    as.character(fs::path_rel(out$folders$folder, p$main)),
    c("prog/Oslo/Nursing", "prog/Oslo/Nursing_1", "prog/Bergen/Nursing", "prog/OSLO_1/Law",
      "prog/University_o/Law", "prog/Oslo/Law")
  )
  # The parent of the same value is one folder, and has one index page.
  testthat::expect_identical(readLines(fs::path(p$main, "prog/OSLO_1/index.qmd"))[2], "title: OSLO")
  testthat::expect_identical(readLines(fs::path(p$main, "prog/University_o/index.qmd"))[2], "title: University of Bergen")

  # Given abbreviations may repeat in another parent, not in the same.
  p <- tree_project(quarto = FALSE)
  given <- data.frame(code = c("a", "b", "c"), abbr = c("N", "N", "L"), .level_1 = c("Oslo", "Bergen", "Oslo"))
  out <- setup_tree(p, list(prog = given), read_syntax_pattern = NULL)
  testthat::expect_identical(as.character(fs::path_rel(out$folders$folder, p$main)), c("prog/Oslo/N", "prog/Bergen/N", "prog/Oslo/L"))
  given$abbr[3] <- "N"
  testthat::expect_match(
    error_message(setup_tree(tree_project(quarto = FALSE), list(prog = given), read_syntax_pattern = NULL)),
    "Mesos variable \"code, under Oslo\" uses \"N\" for more than one group.", fixed = TRUE
  )
})

testthat::test_that("setup_mesos() stops on an element with parents that cannot be set up, before writing (#338)", {
  tree <- data.frame(code = c("a", "b"), .title = c("A", "B"), .level_1 = c("X", "Y"))
  stops <- function(mesos_df, pattern) {
    p <- tree_project(quarto = FALSE)
    for (fn in c("setup_mesos", "setup_mesos_structure")) {
      said <- error_message(setup_tree(p, mesos_df, fn = fn, read_syntax_pattern = NULL))
      testthat::expect_match(said, pattern, fixed = TRUE, info = fn)
      testthat::expect_identical(files_in(p$main), c("_ch.qmd", "data.rds"), info = fn)
    }
  }
  stops(list(p = transform(tree, .titel = "x")), "have a column \".titel\", which setup_mesos() does not know")
  stops(list(p = transform(tree, .titel = "x")), "pak::pak(\"NIFU-NO/saros.base@v1\")")
  stops(list(p = stats::setNames(tree, c("code", ".title", ".level_2"))), "must be in `.level_1`, `.level_2` and so on")
  stops(list(p = rbind(tree, tree[1, ])), "Each group of `code` must have one row")
  stops(list(p = transform(tree, .title = c("A", " "))), "\"b\" has none")
  stops(list(p = transform(tree, .level_1 = c("X", NA))), "\"b\" has a parent that is missing, empty or spaces alone")
  stops(list(tree, tree), "\"code\" would be the folder of more than one")
  stops(list(a = tree, A = tree), "\"A\" would be the folder of more than one")
  stops(list(`x/y` = tree), "a name cannot be a path")
  # Positive control: the element as it is.
  p <- tree_project(quarto = FALSE)
  testthat::expect_no_error(setup_tree(p, list(p = tree), read_syntax_pattern = NULL))
})

testthat::test_that("an element without the new columns is set up as before, whatever its name (#338)", {
  p <- tree_project(quarto = FALSE)
  out <- setup_tree(p, list(other = data.frame(school = c("A", "B"), abbr = c("a", "b"))), read_syntax_pattern = NULL)
  testthat::expect_identical(as.character(fs::path_rel(out$folders$folder, p$main)), c("school/a", "school/b"))
  testthat::expect_identical(out$folders$parent_levels, c(0L, 0L))
  # Two of them in one folder, as before.
  p <- tree_project(quarto = FALSE)
  testthat::expect_no_error(setup_tree(
    p, list(data.frame(school = "A"), data.frame(school = "B")), read_syntax_pattern = NULL
  ))
  # A title alone names the folder by the name, with no parents.
  p <- tree_project(quarto = FALSE)
  out <- setup_tree(p, list(sch = data.frame(school = c("A", "B"), .title = c("Ashby", "Brook"))), read_syntax_pattern = NULL)
  testthat::expect_identical(as.character(fs::path_rel(out$folders$folder, p$main)), c("sch/Ashby", "sch/Brook"))
  testthat::expect_identical(readLines(fs::path(p$main, "sch/index.qmd")), c("---", "title: sch", "", "---"))
})

## Pages at different depths ---------------------------------------------------

testthat::test_that("pages at different depths read their data from the folder of the project (#338)", {
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    p <- tree_project()
    out <- setup_tree(p, three_trees()$mesos_df, fn = fn)
    line <- readLines(p$source)
    testthat::expect_identical(
      line, "x <- readRDS(fs::path(Sys.getenv(\"QUARTO_PROJECT_DIR\", \".\"), \"mesos\") / 'data.rds')", info = fn
    )
    # The path, as Quarto gives the project folder, and as R reads it.
    x <- withr::with_envvar(c(QUARTO_PROJECT_DIR = p$project), withr::with_dir(
      out$folders$folder[3], eval(parse(text = sub("^x <- ", "", line)))
    ))
    testthat::expect_identical(x, 1, info = fn)
    # Outside of Quarto, from the working directory.
    x <- withr::with_envvar(c(QUARTO_PROJECT_DIR = NA), withr::with_dir(
      p$project, eval(parse(text = sub("^x <- ", "", line)))
    ))
    testthat::expect_identical(x, 1, info = fn)

    # A run again leaves it, as does one for pages at one depth, from which
    # it is right too.
    setup_tree(p, three_trees()$mesos_df, fn = fn)
    testthat::expect_identical(readLines(p$source), line, info = fn)
    setup_tree(p, three_trees()$mesos_df["institution"], fn = fn)
    testthat::expect_identical(readLines(p$source), line, info = fn)
  }

  # Positive control: pages at one depth have the path from the pages.
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    p <- tree_project()
    setup_tree(p, three_trees()$mesos_df[c("institution", "programme_by_subject")], fn = fn, mesos_var_subfolder = c("Rapport", ""))
    testthat::expect_identical(readLines(p$source), "x <- readRDS('../../../data.rds')", info = fn)
  }
})

testthat::test_that("pages at different depths need a Quarto project, and no data path from the pages (#338)", {
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    p <- tree_project(quarto = FALSE)
    said <- error_message(setup_tree(p, three_trees()$mesos_df, fn = fn))
    testthat::expect_match(said, "lie at different depths, so the paths they share are taken from the folder of the Quarto project", fixed = TRUE, info = fn)
    testthat::expect_match(said, "pak::pak(\"NIFU-NO/saros.base@v1\")", fixed = TRUE, info = fn)
    testthat::expect_identical(files_in(p$main), c("_ch.qmd", "data.rds"), info = fn)
    # Without a path to change there is nothing to take from the project.
    testthat::expect_no_error(setup_tree(p, three_trees()$mesos_df, fn = fn, read_syntax_pattern = NULL))
    testthat::expect_identical(readLines(p$source), "x <- readRDS('data.rds')", info = fn)
    p <- tree_project(quarto = FALSE, source_lines = "No data here.")
    testthat::expect_no_error(setup_tree(p, three_trees()$mesos_df, fn = fn))
    testthat::expect_identical(readLines(p$source), "No data here.", info = fn)

    # A path that an earlier run wrote for pages at one depth.
    p <- tree_project(source_lines = "x <- readRDS('../../data.rds')")
    said <- error_message(setup_tree(p, three_trees()$mesos_df, fn = fn))
    testthat::expect_match(said, "_ch.qmd' has a data path that starts with `../`", fixed = TRUE, info = fn)
    testthat::expect_match(said, "pak::pak(\"NIFU-NO/saros.base@v1\")", fixed = TRUE, info = fn)
    testthat::expect_identical(files_in(p$main), c("_ch.qmd", "data.rds"), info = fn)
    testthat::expect_identical(readLines(p$source), "x <- readRDS('../../data.rds')", info = fn)
  }
})

testthat::test_that("pages at different depths include source files kept elsewhere from the folder of the project (#338)", {
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    p <- tree_project()
    chapters <- fs::path(p$project, "chapters")
    fs::dir_create(chapters)
    fs::file_move(p$source, fs::path(chapters, "_ch.qmd"))
    p$source <- fs::path(chapters, "_ch.qmd")
    out <- setup_tree(p, three_trees()$mesos_df, fn = fn)
    testthat::expect_identical(readLines(fs::path(p$main, "_ch.qmd")), "{{< include \"/chapters/_ch.qmd\" >}}", info = fn)
    pages <- fs::path(out$folders$folder, "ch.qmd")
    testthat::expect_identical(
      unique(vapply(pages, end_of_tree_chain, character(1), project = p$project, USE.NAMES = FALSE)),
      as.character(fs::path_real(p$source)), info = fn
    )
    testthat::expect_identical(
      readLines(p$source), "x <- readRDS(fs::path(Sys.getenv(\"QUARTO_PROJECT_DIR\", \".\"), \"chapters\") / 'data.rds')",
      info = fn
    )
  }
  # A source file outside the project cannot be included from it.
  p <- tree_project()
  outside <- fs::path(withr::local_tempdir(), "_ch.qmd")
  fs::file_move(p$source, outside)
  p$source <- outside
  said <- error_message(setup_tree(p, three_trees()$mesos_df, read_syntax_pattern = NULL))
  testthat::expect_match(said, "and these files are not in it", fixed = TRUE)
  testthat::expect_match(said, "pak::pak(\"NIFU-NO/saros.base@v1\")", fixed = TRUE)
})

## Leave out, and access ---------------------------------------------------------

testthat::test_that("mesos_leave_out() leaves out the folder of a parent whose groups all go (#338)", {
  p <- tree_project()
  res <- three_trees(versions = list(public = list(min_n = 4), internal = list(min_n = 1)))
  out <- setup_tree(p, res$mesos_df)
  leave_out <- saros.base::mesos_leave_out(res, out, path = p$project)
  testthat::expect_identical(leave_out, list(
    public = c(
      "mesos/programme/HVL/Forde", "mesos/programme/HVL/Bergen/Engineering",
      "mesos/programme_by_subject/Health/Nursing_1", "mesos/programme_by_subject/Technology"
    ),
    internal = character()
  ))
  testthat::expect_true(all(fs::dir_exists(fs::path(p$project, unlist(leave_out)))))

  # Without the column, no folder is a parent.
  flat <- out$folders[, c("mesos_var", "group", "folder")]
  testthat::expect_identical(
    saros.base::mesos_leave_out(res, flat, path = p$project)$public,
    c("mesos/programme/HVL/Forde/Nursing", "mesos/programme/HVL/Bergen/Engineering",
      "mesos/programme_by_subject/Health/Nursing_1", "mesos/programme_by_subject/Technology/Engineering")
  )
  wrong <- out$folders
  wrong$parent_levels[3] <- -1
  testthat::expect_match(error_message(saros.base::mesos_leave_out(res, wrong, path = p$project)), "whole numbers of at least 0", fixed = TRUE)
  wrong$parent_levels[3] <- 4
  testthat::expect_match(
    error_message(saros.base::mesos_leave_out(res, wrong, path = p$project)),
    "more levels of parents than its folder has", fixed = TRUE
  )
})

testthat::test_that("a parent of the top level can be a restricted folder, for all its groups at once (#338)", {
  p <- tree_project()
  setup_tree(p, three_trees()$mesos_df)
  for (folder in c("HVL", "programme/HVL")) {
    written <- saros.base::setup_access_restrictions(
      local_basepath = p$main,
      rel_path_base_to_parent_of_user_restricted_folder = "programme",
      type = "iis",
      username_folder_matching_df = data.frame(folder = folder, username = "DOM\\hvl"),
      universal_usernames = "DOM\\boss"
    )
    testthat::expect_identical(
      sort(as.character(fs::path_rel(written, p$main))),
      c("programme/HVL/web.config", "programme/UiB/web.config"), info = folder
    )
    testthat::expect_match(
      readLines(fs::path(p$main, "programme/HVL/web.config")), "users=\"DOM\\hvl,DOM\\boss\"",
      fixed = TRUE, all = FALSE, info = folder
    )
  }
})

## Rendered --------------------------------------------------------------------

testthat::test_that("each page of a tree renders, filtered to its group, and a version leaves out a parent (#338)", {
  testthat::skip_on_cran()
  testthat::skip_if_not_installed("quarto")
  testthat::skip_if_not_installed("rmarkdown")
  quarto_bin <- tryCatch(quarto::quarto_path(), error = function(e) NULL)
  testthat::skip_if(is.null(quarto_bin) || !nzchar(quarto_bin), "Quarto CLI not found")
  local_package_under_test()

  data <- programmes()
  p <- tree_project(source_lines = c(
    "```{r}",
    "d <- readRDS('data.rds')",
    "p <- saros.base::aggregate_metadata_yml()[['params']]",
    "cat('GROUP', p$mesos_group, 'N', sum(d[[p$mesos_var]] == p$mesos_group), 'END')",
    "```"
  ))
  saveRDS(data, fs::path(p$main, "data.rds"))
  writeLines(c("project:", "  type: website", "website:", "  title: Programmes", "  sidebar:", "    contents: auto"),
             fs::path(p$project, "_quarto.yml"))
  writeLines(c("---", "title: Home", "---", "", "Home."), fs::path(p$project, "index.qmd"))
  res <- three_trees(data, versions = list(public = list(min_n = 4), internal = list(min_n = 1)))
  out <- setup_tree(p, res$mesos_df)

  dirs <- c(public = fs::path(withr::local_tempdir(), "public"), internal = fs::path(withr::local_tempdir(), "internal"))
  suppressMessages(saros.base::render_versions(
    p$project, dirs, leave_out = saros.base::mesos_leave_out(res, out, path = p$project)
  ))
  shown <- function(version, folder) {
    html <- fs::path(dirs[[version]], "mesos", folder, "ch.html")
    if (!fs::file_exists(html)) return(NA_character_)
    found <- regmatches(readLines(html, warn = FALSE), regexpr("GROUP [^<]* END", readLines(html, warn = FALSE)))
    if (length(found) == 0) "" else found
  }
  n <- table(data$programme_code)
  for (folder in c("programme/HVL/Bergen/Nursing", "programme/HVL/Forde/Nursing", "programme/HVL/Bergen/Engineering",
                   "programme/UiB/Bergen/Nursing", "programme_by_subject/Health/Nursing_1", "institution/HVL")) {
    group <- out$folders$group[as.character(fs::path_rel(out$folders$folder, p$main)) == folder]
    count <- if (startsWith(folder, "institution")) sum(data$institution == group) else n[[group]]
    testthat::expect_identical(shown("internal", folder), paste("GROUP", group, "N", count, "END"), info = folder)
  }
  # Positive control on the versions: a public page is there.
  testthat::expect_identical(shown("public", "programme/HVL/Bergen/Nursing"), "GROUP HVL-NUR-B N 4 END")
  testthat::expect_false(fs::dir_exists(fs::path(dirs[["public"]], "mesos/programme/HVL/Forde")))
  testthat::expect_false(fs::dir_exists(fs::path(dirs[["public"]], "mesos/programme/HVL/Bergen/Engineering")))

  # The index pages list what the version has.
  listed <- function(version, folder) {
    html <- readLines(fs::path(dirs[[version]], "mesos", folder, "index.html"), warn = FALSE)
    found <- unlist(regmatches(html, gregexpr("href=\"[^\"]*\" class=\"title listing-title\"", html)))
    sort(basename(dirname(sub("^href=\"([^\"]*)\".*$", "\\1", found))))
  }
  testthat::expect_identical(listed("internal", "programme"), c("HVL", "UiB"))
  testthat::expect_identical(listed("internal", "programme/HVL"), c("Bergen", "Forde"))
  testthat::expect_identical(listed("internal", "programme/HVL/Bergen"), c("Engineering", "Nursing"))
  testthat::expect_identical(listed("public", "programme/HVL"), "Bergen")
  testthat::expect_identical(listed("public", "programme/HVL/Bergen"), "Nursing")
})
