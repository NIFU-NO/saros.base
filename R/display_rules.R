#' Read the Display Rules of a Report
#'
#' @description
#' Reads a YAML file with the settings of `saros::makeme()` for a report
#' cycle, such as the thresholds of the `hide_for_crowd_if_*` rules, checks
#' it, and returns the settings as a list for `saros::global_settings_set()`.
#'
#' With `display_rules`, [draft_report()] checks the file when it drafts and
#' writes a chunk into every chapter that reads the file and sets the
#' settings. Changing a value in the file and rendering again is then enough.
#' `vignette("vig_03_configure_report_cycle")` explains the settings that
#' hide a question, and how to add a question or change the division into
#' chapters.
#'
#' @section The file:
#' The settings are under `makeme:`, by the names of the arguments of
#' `saros::makeme()`. A setting that can differ between questions, such as a
#' threshold, takes `default:` for the questions not named and `variables:`
#' with a value for each question named, by its column name in the data:
#'
#' ```yaml
#' makeme:
#'   hide_for_crowd_if_valid_n_below:
#'     default: 10
#'     variables:
#'       follow_up_1: 20
#'   hide_for_crowd_if_category_k_below: 2
#'   categories_treated_as_na: ["Don't know"]
#' profiles:
#'   internal:
#'     makeme:
#'       hide_for_crowd_if_valid_n_below: 0
#' ```
#'
#' This sets `hide_for_crowd_if_valid_n_below = c(follow_up_1 = 20, 10)`.
#' Without `default:`, the questions not named keep the default of
#' `saros::makeme()`.
#'
#' A setting that takes a data frame, such as `hide_prop_denominator` with the
#' size of each group, takes a list of rows, each with the same keys:
#'
#' ```yaml
#' makeme:
#'   hide_for_crowd_if_valid_prop_below: 0.5
#'   hide_prop_denominator:
#'     - f_uni: Uni of A
#'       size: 120
#'     - f_uni: Uni of B
#'       size: 80
#' ```
#'
#' `profiles:` holds the values for versions of a report, such as a public and
#' an internal one. When Quarto renders with a profile, as with
#' `quarto render --profile internal`, each setting of that profile replaces
#' the setting of the same name under `makeme:` as a whole. Put the strictest
#' values under `makeme:`, so that a version rendered without its profile, or
#' with a profile that is misspelled, keeps them. [render_versions()] renders
#' each version into a folder of its own.
#'
#' The file stops with a message that names what is wrong:
#' * a key that is not an argument of `saros::makeme()`, also in a profile
#'   that is not used;
#' * `data`, `dep` or `indep`, which belong to each call;
#' * a list of rows whose rows differ in their keys;
#' * with `data`, a question under `variables:` that is not a column of it.
#'
#' @param path *The YAML file*
#'
#'   `scalar<character>` // Required
#'
#'   A relative path is taken from the folder of the Quarto project while
#'   Quarto renders a project (`QUARTO_PROJECT_DIR`), and from the working
#'   directory otherwise.
#'
#' @param data *Data to check the questions against*
#'
#'   `data.frame` // *default:* `NULL` (`optional`)
#'
#'   The questions named under `variables:` are checked against the columns
#'   of `data`. With `NULL` they are not checked here, and `saros::makeme()`
#'   checks them against the data of each call.
#'
#' @param profile *Profiles to use*
#'
#'   `vector<character>` // *default:* `NULL` (`optional`)
#'
#'   The profiles whose settings replace those under `makeme:`, in this
#'   order. With `NULL`, the profiles Quarto renders with
#'   (`QUARTO_PROFILE`), if any. A profile that is not in the file is passed
#'   over, so the file need not have one for every Quarto profile. Use
#'   `character()` for none.
#'
#' @param missing_variables *A question that is not in `data`*
#'
#'   `scalar<character>` // *default:* `"stop"` (`optional`)
#'
#'   `"stop"` stops with a message that names it. `"omit"` leaves it out, for
#'   a chapter with data of its own, as with
#'   `draft_report(chapter_dataset = "chapter")`: a question of another
#'   chapter is not in it.
#'
#' @return A named list of settings, for
#'   `saros::global_settings_set(new = , fn_name = "makeme")`.
#' @export
#'
#' @examples
#' rules <- tempfile(fileext = ".yaml")
#' writeLines(c(
#'   "makeme:",
#'   "  hide_for_crowd_if_valid_n_below:",
#'   "    default: 10",
#'   "    variables:",
#'   "      b_1: 20",
#'   "profiles:",
#'   "  internal:",
#'   "    makeme:",
#'   "      hide_for_crowd_if_valid_n_below: 0"
#' ), rules)
#' if (rlang::is_installed("saros")) {
#'   read_display_rules(rules, data = ex_survey)
#'   read_display_rules(rules, profile = "internal")
#' }
read_display_rules <- function(path,
                               data = NULL,
                               profile = NULL,
                               missing_variables = c("stop", "omit")) {
  missing_variables <- rlang::arg_match(missing_variables)
  if (!is_string(path) || !nzchar(path)) {
    cli::cli_abort("{.arg path} must be a single string, the path of the YAML file.")
  }
  # A survey design, as draft_report() takes, holds the data as `variables`.
  if (inherits(data, "survey.design")) {
    data <- data$variables
  }
  if (!is.null(data) && !inherits(data, "data.frame")) {
    cli::cli_abort("{.arg data} must be a data frame, a survey design or {.code NULL}, not {.obj_type_friendly {data}}.")
  }
  if (is.null(profile)) {
    profile <- quarto_profiles()
  }
  if (!is.character(profile)) {
    cli::cli_abort("{.arg profile} must be a character vector or {.code NULL}.")
  }

  file <- display_rules_file(path)
  rules <- read_display_rules_yaml(file)
  allowed <- makeme_setting_names()

  settings <- check_display_rules_settings(rules$makeme, "makeme", allowed, file)
  profiles <- check_display_rules_profiles(rules$profiles, allowed, file)
  for (one in profile[profile %in% names(profiles)]) {
    settings[names(profiles[[one]])] <- profiles[[one]]
  }

  if (!is.null(data)) {
    settings <- check_display_rules_variables(settings, data, missing_variables, file)
  }
  settings
}

# The profiles Quarto renders with. Quarto passes them on to the R session as
# `QUARTO_PROFILE`, separated by commas when there are several (GH #335).
quarto_profiles <- function() {
  profiles <- Sys.getenv("QUARTO_PROFILE")
  if (!nzchar(profiles)) {
    return(character())
  }
  profiles <- trimws(strsplit(profiles, ",", fixed = TRUE)[[1]])
  profiles[nzchar(profiles)]
}

# The file, found from the folder of the Quarto project while Quarto renders.
# The pages of a mesos report lie two or three folders below the chapters
# drafted for them, so a path taken from the page would differ between them;
# `QUARTO_PROJECT_DIR` is the same for all of them.
display_rules_file <- function(path) {
  project <- Sys.getenv("QUARTO_PROJECT_DIR")
  from_project <- !fs::is_absolute_path(path) && nzchar(project)
  file <- if (from_project) fs::path(project, path) else fs::path(path)
  if (!fs::file_exists(file)) {
    cli::cli_abort(c(
      "The display rules file {.file {file}} does not exist.",
      "i" = if (from_project) "A relative path is taken from the folder of the Quarto project, {.file {project}}, while Quarto renders it."
    ))
  }
  file
}

read_display_rules_yaml <- function(file) {
  rules <- tryCatch(
    yaml::read_yaml(file),
    error = function(e) {
      cli::cli_abort("{.file {file}} could not be read as YAML.", parent = e)
    }
  )
  if (is.null(rules)) {
    return(list())
  }
  if (!is.list(rules) || is.null(names(rules))) {
    cli::cli_abort("{.file {file}} must hold {.field makeme:} and, if needed, {.field profiles:}.")
  }
  extra <- setdiff(names(rules), c("makeme", "profiles"))
  if (length(extra) > 0) {
    cli::cli_abort(c(
      "{.file {file}} has {.field {extra}}, which {?is/are} neither {.field makeme} nor {.field profiles}.",
      "i" = "The settings of {.fn saros::makeme} go under {.field makeme:}."
    ))
  }
  rules
}

# The arguments of saros::makeme() that the file can set. saros is in neither
# Imports nor Suggests: the drafted chapters call it, and so does the chunk that
# reads this file. Hence rlang::is_installed() and getExportedValue(): R CMD
# check warns about requireNamespace() or `::` for a package not declared.
makeme_setting_names <- function() {
  if (!rlang::is_installed("saros")) {
    cli::cli_abort(c(
      "The display rules are settings of {.fn saros::makeme}, and saros is not installed.",
      "i" = "Install it to check the file against the arguments of {.fn saros::makeme}."
    ))
  }
  names(formals(getExportedValue("saros", "makeme")))
}

# The settings under `makeme:` of the file or of one profile, checked, with a
# setting that differs between questions made into a vector named by question.
check_display_rules_settings <- function(settings, where, allowed, file) {
  if (is.null(settings)) {
    return(list())
  }
  if (!is.list(settings) || is.null(names(settings))) {
    cli::cli_abort("{.field {where}} in {.file {file}} must hold settings by name, such as {.field hide_for_crowd_if_valid_n_below: 10}.")
  }
  per_call <- intersect(names(settings), c("data", "dep", "indep", "..."))
  if (length(per_call) > 0) {
    cli::cli_abort(c(
      "{.field {where}} in {.file {file}} has {.field {per_call}}, which belong{?s/} to each call of {.fn saros::makeme}.",
      "i" = "Only the other arguments can be set for a whole report."
    ))
  }
  unknown <- setdiff(names(settings), allowed)
  if (length(unknown) > 0) {
    cli::cli_abort(c(
      "{.field {where}} in {.file {file}} has {.field {unknown}}, which {?is not an argument/are not arguments} of {.fn saros::makeme}.",
      display_rules_suggestions(unknown, setdiff(allowed, c("data", "dep", "indep", "...")))
    ))
  }
  out <- lapply(names(settings), function(key) {
    display_rules_value(settings[[key]], paste0(where, ".", key), file)
  })
  names(out) <- names(settings)
  out
}

# "Did you mean" for a misspelled setting: the closest argument, if it is
# close.
display_rules_suggestions <- function(unknown, allowed) {
  out <- character()
  for (one in unknown) {
    distance <- utils::adist(one, allowed)[1, ]
    if (min(distance) <= 3) {
      out <- c(out, "i" = paste0("Did you mean {.field ", allowed[which.min(distance)], "} for {.field ", one, "}?"))
    }
  }
  out
}

# One setting. A mapping with `default:` or `variables:` is a value that
# differs between questions, and becomes c(<question> = <value>, <default>),
# the form saros::makeme() takes (saros#662). A sequence of mappings is a
# table, and becomes a data frame with a row for each mapping, for the
# arguments that take one, such as `hide_prop_denominator`. Any other mapping,
# such as `translations:`, stays a named list; a sequence of values is a
# vector.
display_rules_value <- function(value, where, file) {
  if (is_display_rules_table(value)) {
    return(display_rules_table(value, where, file))
  }
  if (!is.list(value) || !any(names(value) %in% c("default", "variables"))) {
    return(value)
  }
  extra <- setdiff(names(value), c("default", "variables"))
  if (length(extra) > 0) {
    cli::cli_abort(c(
      "{.field {where}} in {.file {file}} has {.field {extra}} next to {.field default} or {.field variables}.",
      "i" = "A value for each question goes under {.field variables:}, and the value for the others under {.field default:}."
    ))
  }
  default <- value$default
  variables <- value$variables
  if (!is.null(default) && (is.list(default) || length(default) != 1L)) {
    cli::cli_abort("{.field {where}.default} in {.file {file}} must be a single value.")
  }
  if (!is.null(variables) &&
    (!is.list(variables) || is.null(names(variables)) ||
      any(!nzchar(names(variables))) || any(lengths(variables) != 1L) ||
      any(vapply(variables, is.list, logical(1))))) {
    cli::cli_abort("{.field {where}.variables} in {.file {file}} must give a single value for each question, by its column name, such as {.field follow_up_1: 20}.")
  }
  c(unlist(variables), default)
}

# A sequence of mappings, as YAML writes the rows of a table.
is_display_rules_table <- function(value) {
  is.list(value) && is.null(names(value)) && length(value) > 0L &&
    all(vapply(value, function(row) is.list(row) && !is.null(names(row)), logical(1)))
}

display_rules_table <- function(value, where, file) {
  columns <- names(value[[1]])
  same_columns <- vapply(value, function(row) identical(names(row), columns), logical(1))
  single_values <- vapply(value, function(row) {
    all(lengths(row) == 1L) && !any(vapply(row, is.list, logical(1)))
  }, logical(1))
  if (!all(same_columns) || !all(single_values)) {
    row <- which(!same_columns | !single_values)[1]
    cli::cli_abort(c(
      "{.field {where}} in {.file {file}} must be a table: every row with the keys of the first, in the same order, and a single value for each.",
      "x" = "Row {row} is not."
    ))
  }
  out <- lapply(columns, function(column) unlist(lapply(value, `[[`, column), use.names = FALSE))
  names(out) <- columns
  as.data.frame(out, stringsAsFactors = FALSE, check.names = FALSE)
}

check_display_rules_profiles <- function(profiles, allowed, file) {
  if (is.null(profiles)) {
    return(list())
  }
  if (!is.list(profiles) || is.null(names(profiles))) {
    cli::cli_abort("{.field profiles} in {.file {file}} must hold profiles by name, such as {.field internal:}.")
  }
  out <- lapply(names(profiles), function(name) {
    one <- profiles[[name]]
    if (is.null(one)) {
      return(list())
    }
    extra <- setdiff(names(one), "makeme")
    if (!is.list(one) || is.null(names(one)) || length(extra) > 0) {
      cli::cli_abort("{.field profiles.{name}} in {.file {file}} must hold its settings under {.field makeme:}.")
    }
    check_display_rules_settings(one$makeme, paste0("profiles.", name, ".makeme"), allowed, file)
  })
  names(out) <- names(profiles)
  out
}

# The questions named in the settings, against the columns of `data`. Only an
# atomic vector with names comes from `variables:`; a named list is a mapping
# such as `translations:`.
check_display_rules_variables <- function(settings, data, missing_variables, file) {
  for (key in names(settings)) {
    value <- settings[[key]]
    if (!is.atomic(value) || is.null(names(value))) {
      next
    }
    named <- names(value)[nzchar(names(value))]
    unknown <- setdiff(named, colnames(data))
    if (length(unknown) == 0) {
      next
    }
    if (missing_variables == "stop") {
      cli::cli_abort(c(
        "{.field {key}} in {.file {file}} names {cli::qty(unknown)} {?a question/questions} that {?is/are} not in the data: {.var {unknown}}.",
        "i" = "A question is named by its column name."
      ))
    }
    # Left out. A setting with nothing left keeps the default of makeme().
    value <- value[!names(value) %in% unknown]
    if (length(value) > 0) {
      settings[[key]] <- value
    } else {
      settings[[key]] <- NULL
    }
  }
  settings
}

# Before draft_report() writes anything: the file exists, and the settings
# under `makeme:` and those of every profile are checked against the whole
# data. A chapter then only checks the profiles it renders with.
check_display_rules_for_report <- function(display_rules, data, call = rlang::caller_env()) {
  if (!is_string(display_rules) || !nzchar(display_rules) || !fs::file_exists(display_rules)) {
    cli::cli_abort(c(
      "{.arg display_rules} must be the path of an existing YAML file.",
      "x" = if (is_string(display_rules)) "{.file {display_rules}} does not exist."
    ), call = call)
  }
  file <- as.character(fs::path_abs(display_rules))
  profiles <- names(read_display_rules_yaml(file)$profiles)
  for (profile in c(list(character()), as.list(profiles))) {
    read_display_rules(file, data = data, profile = profile)
  }
  invisible(file)
}

# The chunk that sets the display rules in a chapter (GH #335). It comes after
# the chunk that loads the data, so that the questions can be checked against
# them. With a dataset for each chapter, a question of another chapter is not in
# it, and is left out.
chapter_display_rules_chunk <- function(chapter_foldername_clean,
                                        rules_path,
                                        data_object = NULL,
                                        missing_variables = "stop") {
  if (is.null(rules_path)) {
    return(NULL)
  }
  rules_path <- gsub("([\\\\'])", "\\\\\\1", rules_path)
  arguments <- c(
    stringi::stri_c("'", rules_path, "'"),
    if (!is.null(data_object)) stringi::stri_c("data = ", data_object),
    if (missing_variables != "stop") stringi::stri_c("missing_variables = '", missing_variables, "'")
  )
  stringi::stri_c(
    "```{r}\n",
    "#| label: 'Display rules for ", chapter_foldername_clean, "'\n",
    "#| include: false\n",
    "saros::global_settings_set(\n",
    "  new = saros.base::read_display_rules(", stringi::stri_c(arguments, collapse = ", "), "),\n",
    "  fn_name = 'makeme',\n",
    "  quiet = TRUE\n",
    ")\n",
    "```",
    ignore_null = TRUE
  )
}

# The path the chunks give read_display_rules(): from the Quarto project around
# `path` if there is one, since the chunk finds it from there while Quarto
# renders, and from `path` otherwise, the folder of the chapters.
display_rules_path_for_chapters <- function(display_rules, path) {
  file <- fs::path_abs(display_rules)
  report <- fs::path_abs(path)
  root <- find_quarto_project_root(report)
  start <- if (is.null(root)) report else root
  relative <- tryCatch(as.character(fs::path_rel(file, start = start)), error = function(e) NA_character_)
  if (is.na(relative) || grepl("^[A-Za-z]:", relative)) {
    return(as.character(file))
  }
  relative
}
