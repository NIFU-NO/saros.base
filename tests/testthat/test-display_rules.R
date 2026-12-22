# GH #335. One YAML file holds the settings of saros::makeme() for a report
# cycle. read_display_rules() checks and converts it; draft_report() checks it
# before it writes anything, and puts a chunk into every chapter that reads it.

# The arguments of saros::makeme() that these tests use, so that they run
# without saros, as on CI. The last tests use saros itself.
local_makeme_arguments <- function(envir = parent.frame()) {
  testthat::local_mocked_bindings(
    makeme_setting_names = function() {
      c(
        "data", "dep", "indep", "...", "type",
        "hide_for_crowd_if_valid_n_below", "hide_for_crowd_if_category_k_below",
        "hide_for_crowd_if_valid_prop_below", "hide_prop_denominator",
        "categories_treated_as_na", "translations"
      )
    },
    .package = "saros.base",
    .env = envir
  )
}

write_rules <- function(lines, file = NULL, envir = parent.frame()) {
  if (is.null(file)) {
    file <- withr::local_tempfile(fileext = ".yaml", .local_envir = envir)
  }
  writeLines(lines, file)
  file
}

rules_lines <- c(
  "makeme:",
  "  hide_for_crowd_if_valid_n_below:",
  "    default: 10",
  "    variables:",
  "      b_1: 20",
  "      a_1: 30",
  "  categories_treated_as_na: [\"Don't know\"]",
  "  translations:",
  "    by_total: Everybody",
  "profiles:",
  "  internal:",
  "    makeme:",
  "      hide_for_crowd_if_valid_n_below: 0",
  "  loose:",
  "    makeme:",
  "      hide_for_crowd_if_valid_n_below: 5",
  "  strict:",
  "    makeme:",
  "      hide_for_crowd_if_category_k_below: 3"
)

# The message of the error, on one line.
error_text <- function(expr) {
  err <- testthat::expect_error(expr)
  gsub("[[:space:]]+", " ", conditionMessage(err))
}

## Reading ---------------------------------------------------------------------

testthat::test_that("the settings are read, and a value for each question becomes a vector named by question (#335)", {
  local_makeme_arguments()
  withr::local_envvar(QUARTO_PROFILE = NA, QUARTO_PROJECT_DIR = NA)
  rules <- saros.base::read_display_rules(write_rules(rules_lines))
  testthat::expect_identical(
    rules,
    list(
      hide_for_crowd_if_valid_n_below = c(b_1 = 20L, a_1 = 30L, 10L),
      categories_treated_as_na = "Don't know",
      translations = list(by_total = "Everybody")
    )
  )
})

testthat::test_that("without default, the questions not named keep the default of makeme() (#335)", {
  local_makeme_arguments()
  file <- write_rules(c(
    "makeme:",
    "  hide_for_crowd_if_valid_n_below:",
    "    variables:",
    "      b_1: 20"
  ))
  rules <- saros.base::read_display_rules(file, profile = character())
  testthat::expect_identical(rules$hide_for_crowd_if_valid_n_below, c(b_1 = 20L))
})

testthat::test_that("a profile replaces each of its settings as a whole, in the order given (#335)", {
  local_makeme_arguments()
  file <- write_rules(rules_lines)
  internal <- saros.base::read_display_rules(file, profile = "internal")
  testthat::expect_identical(internal$hide_for_crowd_if_valid_n_below, 0L)
  # The settings the profile does not name stay.
  testthat::expect_identical(internal$categories_treated_as_na, "Don't know")
  testthat::expect_null(internal$hide_for_crowd_if_category_k_below)

  both <- saros.base::read_display_rules(file, profile = c("internal", "strict"))
  testthat::expect_identical(both$hide_for_crowd_if_valid_n_below, 0L)
  testthat::expect_identical(both$hide_for_crowd_if_category_k_below, 3L)

  testthat::expect_identical(
    saros.base::read_display_rules(file, profile = c("internal", "loose"))$hide_for_crowd_if_valid_n_below,
    5L
  )
  testthat::expect_identical(
    saros.base::read_display_rules(file, profile = c("loose", "internal"))$hide_for_crowd_if_valid_n_below,
    0L
  )
  # A profile that is not in the file is passed over.
  testthat::expect_identical(
    saros.base::read_display_rules(file, profile = "public"),
    saros.base::read_display_rules(file, profile = character())
  )
})

testthat::test_that("by default, the profiles of the Quarto render are used (#335)", {
  local_makeme_arguments()
  file <- write_rules(rules_lines)
  withr::local_envvar(QUARTO_PROFILE = "other, internal")
  testthat::expect_identical(
    saros.base::read_display_rules(file)$hide_for_crowd_if_valid_n_below,
    0L
  )
  # character() is none, whatever Quarto renders with.
  testthat::expect_identical(
    saros.base::read_display_rules(file, profile = character())$hide_for_crowd_if_valid_n_below,
    c(b_1 = 20L, a_1 = 30L, 10L)
  )
  withr::local_envvar(QUARTO_PROFILE = NA)
  testthat::expect_identical(
    saros.base::read_display_rules(file)$hide_for_crowd_if_valid_n_below,
    c(b_1 = 20L, a_1 = 30L, 10L)
  )
})

testthat::test_that("a list of rows becomes a data frame, for the arguments that take one (#335)", {
  local_makeme_arguments()
  rules <- saros.base::read_display_rules(write_rules(c(
    "makeme:",
    "  hide_for_crowd_if_valid_prop_below: 0.5",
    "  hide_prop_denominator:",
    "    - f_uni: Uni of A",
    "      size: 120",
    "    - f_uni: Uni of B",
    "      size: 80.5"
  )), profile = character())
  testthat::expect_identical(
    rules$hide_prop_denominator,
    data.frame(f_uni = c("Uni of A", "Uni of B"), size = c(120, 80.5))
  )
  testthat::expect_identical(rules$hide_for_crowd_if_valid_prop_below, 0.5)

  said <- error_text(saros.base::read_display_rules(write_rules(c(
    "makeme:",
    "  hide_prop_denominator:",
    "    - f_uni: Uni of A",
    "      size: 120",
    "    - f_uni: Uni of B",
    "      sise: 80"
  ))))
  testthat::expect_match(said, "makeme.hide_prop_denominator in", fixed = TRUE)
  testthat::expect_match(said, "Row 2 is not.", fixed = TRUE)
})

testthat::test_that("an empty file has no settings (#335)", {
  local_makeme_arguments()
  testthat::expect_identical(saros.base::read_display_rules(write_rules(character())), list())
})

testthat::test_that("a relative path is taken from the Quarto project while Quarto renders (#335)", {
  local_makeme_arguments()
  project <- withr::local_tempdir()
  fs::dir_create(fs::path(project, "settings"))
  write_rules(rules_lines, file = fs::path(project, "settings", "rules.yaml"))
  elsewhere <- withr::local_tempdir()
  withr::local_dir(elsewhere)

  withr::with_envvar(c(QUARTO_PROJECT_DIR = project), {
    testthat::expect_identical(
      saros.base::read_display_rules("settings/rules.yaml", profile = character())$categories_treated_as_na,
      "Don't know"
    )
  })
  # Without a render, from the working directory, where it is not.
  withr::with_envvar(c(QUARTO_PROJECT_DIR = NA), {
    said <- error_text(saros.base::read_display_rules("settings/rules.yaml"))
    testthat::expect_match(said, "does not exist", fixed = TRUE)
    withr::with_dir(project, {
      testthat::expect_identical(
        saros.base::read_display_rules("settings/rules.yaml", profile = character())$categories_treated_as_na,
        "Don't know"
      )
    })
  })
  withr::with_envvar(c(QUARTO_PROJECT_DIR = elsewhere), {
    said <- error_text(saros.base::read_display_rules("settings/rules.yaml"))
    testthat::expect_match(said, "taken from the folder of the Quarto project", fixed = TRUE)
  })
})

## Checks ----------------------------------------------------------------------

testthat::test_that("a key that is not an argument of makeme() stops, also in a profile that is not used (#335)", {
  local_makeme_arguments()
  said <- error_text(saros.base::read_display_rules(write_rules(c(
    "makeme:",
    "  hide_for_crowd_if_valid_n_belw: 5"
  ))))
  testthat::expect_match(said, "hide_for_crowd_if_valid_n_belw, which is not an argument of `saros::makeme()`", fixed = TRUE)
  testthat::expect_match(said, "Did you mean hide_for_crowd_if_valid_n_below", fixed = TRUE)

  said <- error_text(saros.base::read_display_rules(
    write_rules(c(rules_lines, "  later:", "    makeme:", "      hide_for_crowd_if_valid_n_belw: 5")),
    profile = character()
  ))
  testthat::expect_match(said, "profiles.later.makeme", fixed = TRUE)
  testthat::expect_match(said, "hide_for_crowd_if_valid_n_belw", fixed = TRUE)
})

testthat::test_that("data, dep and indep stop, as they belong to each call (#335)", {
  local_makeme_arguments()
  said <- error_text(saros.base::read_display_rules(write_rules(c("makeme:", "  dep: a_1"))))
  testthat::expect_match(said, "belongs to each call", fixed = TRUE)
})

testthat::test_that("a key beside makeme and profiles stops (#335)", {
  local_makeme_arguments()
  said <- error_text(saros.base::read_display_rules(write_rules(c(
    "make:",
    "  hide_for_crowd_if_valid_n_below: 5"
  ))))
  testthat::expect_match(said, "neither makeme nor profiles", fixed = TRUE)
})

testthat::test_that("a value for each question must be written as default and variables (#335)", {
  local_makeme_arguments()
  said <- error_text(saros.base::read_display_rules(write_rules(c(
    "makeme:",
    "  hide_for_crowd_if_valid_n_below:",
    "    default: 10",
    "    b_1: 20"
  ))))
  testthat::expect_match(said, "has b_1 next to default or variables", fixed = TRUE)

  said <- error_text(saros.base::read_display_rules(write_rules(c(
    "makeme:",
    "  hide_for_crowd_if_valid_n_below:",
    "    variables:",
    "      b_1: [20, 30]"
  ))))
  testthat::expect_match(said, "must give a single value for each question", fixed = TRUE)
})

testthat::test_that("the questions are checked against data, or left out (#335)", {
  local_makeme_arguments()
  file <- write_rules(rules_lines)
  without_b_1 <- saros.base::ex_survey[, c("a_1", "x1_sex")]

  said <- error_text(saros.base::read_display_rules(file, data = without_b_1, profile = character()))
  testthat::expect_match(said, "hide_for_crowd_if_valid_n_below in", fixed = TRUE)
  testthat::expect_match(said, "not in the data: `b_1`", fixed = TRUE)

  # All columns there: nothing to say.
  testthat::expect_identical(
    saros.base::read_display_rules(file, data = saros.base::ex_survey, profile = character()),
    saros.base::read_display_rules(file, profile = character())
  )

  omitted <- saros.base::read_display_rules(file, data = without_b_1, profile = character(), missing_variables = "omit")
  testthat::expect_identical(omitted$hide_for_crowd_if_valid_n_below, c(a_1 = 30L, 10L))

  # Nothing left, and no default: the setting goes, and makeme() keeps its own.
  only_b_1 <- write_rules(c(
    "makeme:",
    "  hide_for_crowd_if_valid_n_below:",
    "    variables:",
    "      b_1: 20",
    "  categories_treated_as_na: [\"Don't know\"]"
  ))
  omitted <- saros.base::read_display_rules(only_b_1, data = without_b_1, missing_variables = "omit")
  testthat::expect_false("hide_for_crowd_if_valid_n_below" %in% names(omitted))
  testthat::expect_identical(omitted$categories_treated_as_na, "Don't know")
})

testthat::test_that("the questions are checked against the data of a survey design (#335)", {
  local_makeme_arguments()
  testthat::skip_if_not_installed("survey")
  # By name: survey is not in DESCRIPTION, and R CMD check warns about `::`.
  svydesign <- getExportedValue("survey", "svydesign")
  design <- svydesign(ids = ~1, weights = ~w, data = cbind(saros.base::ex_survey[, c("a_1", "x1_sex")], w = 1))
  said <- error_text(saros.base::read_display_rules(write_rules(rules_lines), data = design, profile = character()))
  testthat::expect_match(said, "not in the data: `b_1`", fixed = TRUE)
})

## draft_report() -------------------------------------------------------------

draft_with_rules <- function(path, display_rules, chapter = "Ch1", ...) {
  chapter_structure <- suppressMessages(suppressWarnings(
    saros.base::refine_chapter_overview(
      chapter_overview = data.frame(chapter = chapter, dep = "a_1", indep = ""),
      data = saros.base::ex_survey,
      progress = FALSE
    )
  ))
  suppressMessages(suppressWarnings(saros.base::draft_report(
    data = saros.base::ex_survey,
    chapter_structure = chapter_structure,
    path = path,
    display_rules = display_rules,
    ...
  )))
}

# The lines of the chapter from its data chunk to the end of its display rules
# chunk.
rules_chunk <- function(path) {
  qmd <- readLines(fs::path(path, "1_Ch1.qmd"), warn = FALSE)
  start <- grep("^#[|] label: 'Display rules for 1_Ch1'", qmd)
  testthat::expect_length(start, 1L)
  end <- start + which(qmd[(start + 1):length(qmd)] == "```")[1]
  paste(qmd[(start - 1):end], collapse = "\n")
}

testthat::test_that("draft_report() puts a chunk that reads the file into each chapter, after its data (#335)", {
  local_makeme_arguments()
  path <- withr::local_tempdir()
  write_rules(rules_lines, file = fs::path(path, "display_rules.yaml"))
  draft_with_rules(path, fs::path(path, "display_rules.yaml"))

  qmd <- readLines(fs::path(path, "1_Ch1.qmd"), warn = FALSE)
  data_line <- grep("^data_1_Ch1 <- readRDS", qmd)
  rules_line <- grep("read_display_rules", qmd)
  testthat::expect_length(data_line, 1L)
  testthat::expect_length(rules_line, 1L)
  testthat::expect_lt(data_line, rules_line)
  testthat::expect_identical(
    rules_chunk(path),
    paste(
      "```{r}",
      "#| label: 'Display rules for 1_Ch1'",
      "#| include: false",
      "saros::global_settings_set(",
      "  new = saros.base::read_display_rules('display_rules.yaml', data = data_1_Ch1),",
      "  fn_name = 'makeme',",
      "  quiet = TRUE",
      ")",
      "```",
      sep = "\n"
    )
  )
  # Without display_rules, no such chunk.
  other <- withr::local_tempdir()
  draft_with_rules(other, NULL)
  testthat::expect_false(any(grepl("read_display_rules", readLines(fs::path(other, "1_Ch1.qmd")))))
})

testthat::test_that("with a dataset for each chapter, the chunk leaves out the questions of other chapters (#335)", {
  local_makeme_arguments()
  path <- withr::local_tempdir()
  draft_with_rules(path, write_rules(rules_lines), chapter_dataset = "chapter")
  testthat::expect_match(
    rules_chunk(path),
    "read_display_rules\\('[^']*', data = data_1_Ch1, missing_variables = 'omit'\\)",
    fixed = FALSE
  )
})

testthat::test_that("without data in the chapter, the chunk checks no questions (#335)", {
  local_makeme_arguments()
  path <- withr::local_tempdir()
  draft_with_rules(path, write_rules(rules_lines), attach_chapter_dataset = FALSE)
  chunk <- rules_chunk(path)
  testthat::expect_match(chunk, "read_display_rules\\('[^']*'\\)", fixed = FALSE)
  testthat::expect_no_match(chunk, "data =", fixed = TRUE)
})

testthat::test_that("the chunk gives the path from the Quarto project around the report (#335)", {
  local_makeme_arguments()
  project <- withr::local_tempdir()
  cat("project:\n  type: website\n", file = fs::path(project, "_quarto.yml"))
  fs::dir_create(fs::path(project, c("settings", "reports/2025")))
  file <- write_rules(rules_lines, file = fs::path(project, "settings", "display_rules.yaml"))
  path <- fs::path(project, "reports", "2025")
  draft_with_rules(path, file)
  testthat::expect_match(rules_chunk(path), "read_display_rules('settings/display_rules.yaml',", fixed = TRUE)

  # Without a project, from the folder of the chapters.
  alone <- withr::local_tempdir()
  fs::dir_create(fs::path(alone, c("settings", "report")))
  file <- write_rules(rules_lines, file = fs::path(alone, "settings", "display_rules.yaml"))
  draft_with_rules(fs::path(alone, "report"), file)
  testthat::expect_match(rules_chunk(fs::path(alone, "report")), "read_display_rules('../settings/display_rules.yaml',", fixed = TRUE)
})

testthat::test_that("draft_report() checks the file before it writes anything, every profile included (#335)", {
  local_makeme_arguments()
  cases <- list(
    typo = c("makeme:", "  hide_for_crowd_if_valid_n_belw: 5"),
    question = c("makeme:", "  hide_for_crowd_if_valid_n_below:", "    variables:", "      no_such_question: 5"),
    profile = c(rules_lines, "  later:", "    makeme:", "      hide_for_crowd_if_valid_n_below:", "        variables:", "          no_such_question: 5")
  )
  expected <- c(
    typo = "hide_for_crowd_if_valid_n_belw",
    question = "not in the data: `no_such_question`",
    profile = "not in the data: `no_such_question`"
  )
  for (case in names(cases)) {
    path <- withr::local_tempdir()
    said <- error_text(draft_with_rules(path, write_rules(cases[[case]])))
    testthat::expect_match(said, expected[[case]], fixed = TRUE, info = case)
    testthat::expect_length(list.files(path, recursive = TRUE, all.files = TRUE), 0L)
  }

  path <- withr::local_tempdir()
  said <- error_text(draft_with_rules(path, fs::path(path, "no_such_file.yaml")))
  testthat::expect_match(said, "must be the path of an existing YAML file", fixed = TRUE)
  testthat::expect_length(list.files(path, recursive = TRUE, all.files = TRUE), 0L)
})

## With saros ------------------------------------------------------------------

testthat::test_that("the file is checked against the arguments of the installed saros::makeme() (#335)", {
  testthat::skip_if_not_installed("saros")
  arguments <- names(formals(getExportedValue("saros", "makeme")))
  testthat::expect_identical(saros.base:::makeme_setting_names(), arguments)
  file <- write_rules(c("makeme:", "  hide_for_crowd_if_valid_n_below: 5", "  not_an_argument: 1"))
  said <- error_text(saros.base::read_display_rules(file))
  testthat::expect_match(said, "not_an_argument, which is not an argument of `saros::makeme()`", fixed = TRUE)
})

testthat::test_that("the settings of the file hide a question in saros::makeme() (#335)", {
  skip_unless_saros_thresholds_by_variable()
  makeme <- getExportedValue("saros", "makeme")
  settings_set <- getExportedValue("saros", "global_settings_set")
  settings_reset <- getExportedValue("saros", "global_settings_reset")
  withr::defer(suppressMessages(settings_reset(fn_name = "makeme")))
  withr::local_envvar(QUARTO_PROFILE = NA)

  rows <- function() nrow(makeme(data = saros.base::ex_survey, dep = c("a_1", "a_2"), type = "cat_table_html"))
  shown <- rows()
  file <- write_rules(c(
    "makeme:",
    "  hide_for_crowd_if_valid_n_below:",
    "    default: 0",
    "    variables:",
    "      a_1: 100000",
    "profiles:",
    "  internal:",
    "    makeme:",
    "      hide_for_crowd_if_valid_n_below: 0"
  ))
  settings_set(new = saros.base::read_display_rules(file, data = saros.base::ex_survey), fn_name = "makeme", quiet = TRUE)
  testthat::expect_lt(rows(), shown)
  settings_set(new = saros.base::read_display_rules(file, profile = "internal"), fn_name = "makeme", quiet = TRUE)
  testthat::expect_identical(rows(), shown)
})

testthat::test_that("a table of group sizes in the file reaches saros::makeme() as a data frame (#335)", {
  testthat::skip_if_not_installed("saros")
  makeme <- getExportedValue("saros", "makeme")
  testthat::skip_if_not(
    "hide_prop_denominator" %in% names(formals(makeme)),
    "The installed saros has no hide_prop_denominator (saros#663)."
  )
  settings_set <- getExportedValue("saros", "global_settings_set")
  settings_reset <- getExportedValue("saros", "global_settings_reset")
  withr::defer(suppressMessages(settings_reset(fn_name = "makeme")))
  withr::local_envvar(QUARTO_PROFILE = NA)

  rows <- function() nrow(makeme(data = saros.base::ex_survey, dep = c("a_1", "a_2"), type = "cat_table_html"))
  shown <- rows()
  testthat::expect_gte(shown, 2L)
  # Without mesos_var, every crowd has the sum of the sizes: far more than
  # have answered, so the share is far below one half.
  groups <- unique(stats::na.omit(as.character(saros.base::ex_survey$f_uni)))
  file <- write_rules(c(
    "makeme:",
    "  hide_for_crowd_if_valid_prop_below: 0.5",
    "  hide_prop_denominator:",
    unlist(lapply(groups, function(group) c(paste0("    - f_uni: ", group), "      size: 100000")))
  ))
  settings_set(new = saros.base::read_display_rules(file), fn_name = "makeme", quiet = TRUE)
  testthat::expect_lt(rows(), shown)
})
