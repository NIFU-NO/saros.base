#' Mesos groups from the data, by the number of respondents and the response rate
#'
#' Makes the `mesos_df` that [setup_mesos()] takes, from the data of the
#' survey: one data frame for each mesos variable, with the groups that get a
#' report. A group gets one when it has at least `min_n` respondents and, with
#' `min_rate`, a response rate of at least the one that its number of
#' respondents calls for. The function says which groups it leaves out, and
#' why, in a message for each mesos variable and in the tables `left_out` and
#' `groups`.
#'
#' A group is a value of the mesos variable. Its respondents are the rows of
#' `data` with that value. For a factor, every level is a group, so a level
#' that no one has is left out with `n = 0`, and so is a group of `population`
#' that no one has. Rows where the mesos variable is missing, empty or spaces
#' alone belong to no group, and are counted in `left_out` as one row with
#' `group = NA`.
#'
#' @section Response rate:
#' The response rate of a group is its number of respondents divided by its
#' size in `population`, and it is compared as it is, without rounding.
#' `min_rate` gives the lowest rate for each number of respondents: a group
#' uses the row with the largest `n` that it reaches. With
#'
#' ```r
#' min_rate = data.frame(n = c(1, 20, 50), rate = c(0.8, 0.5, 0.3))
#' ```
#'
#' a group of 1 to 19 respondents needs a rate of at least 80%, a group of 20
#' to 49 respondents at least 50%, and a group of 50 or more at least 30%. A
#' group is judged by its own numbers alone, so what happens to one group, of
#' the same mesos variable or of another, does not change what happens to
#' the others.
#'
#' @section Parents:
#' The groups of a mesos variable can belong to other units, such as
#' programmes to an institution and a campus. With `parent_vars`, the element
#' of `mesos_df` has a column for the parent at each level, and
#' [setup_mesos()] puts the folder of each group in the folders of its
#' parents. A group is still one value of its column, by which its pages are
#' filtered, so it must have one parent at each level. Where two institutions
#' have a programme of the same name, the column needs a value that tells them
#' apart, such as a code, and `title_vars` the name to show:
#'
#' ```r
#' mesos_df_from_data(
#'   data,
#'   mesos_vars = c(
#'     "institution",
#'     programme = "programme_code",
#'     programme_by_subject = "programme_code"
#'   ),
#'   title_vars = c(programme = "programme_name", programme_by_subject = "programme_name"),
#'   parent_vars = list(programme = c("institution", "campus"), programme_by_subject = "subject")
#' )
#' ```
#'
#' gives the same programmes under their institution and campus, and under
#' their subject area. A column is judged once, whatever the number of its
#' names, so `groups` and `left_out` have its groups once.
#'
#' @section Versions:
#' `versions` gives each version of the report rules of its own, such as a
#' public version that leaves out more groups than an internal one. `mesos_df`
#' then has every group that gets at least one version, and [setup_mesos()]
#' makes pages for all of them. [mesos_leave_out()] turns `groups` and the
#' folders that [setup_mesos()] returns into the `leave_out` of
#' [render_versions()], which leaves the pages of the other groups out of each
#' version.
#'
#' @param data A data frame with one row for each respondent.
#' @param mesos_vars Character vector. The columns of `data` that are mesos
#'   variables. Each is a character or factor column, and its variable label,
#'   if any, is kept for [setup_mesos()], which shows it as the name of the
#'   mesos variable. A name, such as `c(programme = "programme_code")`, names
#'   the element of `mesos_df` and the folder of the mesos variable, so a
#'   column can be in it more than once, under names of its own (see the
#'   section Parents). Without a name, both are the column.
#' @param abbreviation_vars Named character vector, or `NULL` (default). For a
#'   mesos variable whose groups have an abbreviation in `data`, which names
#'   the folder of the group, the name is the mesos variable, as named in
#'   `mesos_vars`, and the value the column of the abbreviation, such as
#'   `c(school = "school_abbr")`. Each group must have one abbreviation. Mesos
#'   variables that are not named here get abbreviations made from the group
#'   names, or their titles, by [setup_mesos()].
#' @param min_n Whole number, at least 1. The fewest respondents a group can
#'   have and still get its pages. Defaults to 1, which leaves out only groups
#'   that no one has, and rows that have no group.
#' @param min_rate The lowest response rate a group can have and still get its
#'   pages, or `NULL` (default) for no rule by response rate. Either a data
#'   frame with the columns `n` and `rate`, a row for each number of
#'   respondents from which a rate applies (see the section Response rate), or
#'   a single rate for every group. A rate is a number from 0 to 1. `n` holds
#'   whole numbers, each once, and the smallest must be at most `min_n`, so
#'   that every group with enough respondents has a rate to meet. Needs
#'   `population`.
#' @param population The size of each group, for the response rate, or `NULL`
#'   (default). A list named by the column of the mesos variable, whatever its
#'   name in `mesos_vars`, of data frames, each with a
#'   column named like the mesos variable for the groups and a numeric column
#'   `size`, such as
#'   `list(school = data.frame(school = c("Ashby", "Brook"), size = c(40, 12)))`.
#'   This is the table that `saros::makeme(hide_prop_denominator = )` takes.
#'   Every group with respondents in `data` must have a size, and a group with
#'   more respondents than its size stops the function. With `min_rate`, every
#'   mesos variable needs a table.
#' @param versions Rules for each version of the report, or `NULL` (default)
#'   for one set of rules. A list named by version, each element a list with
#'   `min_n` and `min_rate`, as the arguments of the same names, such as
#'   `list(public = list(min_n = 10, min_rate = 0.5), internal = list(min_n = 3))`.
#'   The names are the versions of [render_versions()]. A version without
#'   `min_n` takes 1, and one without `min_rate` has no rule by response rate.
#'   With `versions`, give `min_n` and `min_rate` in it, not as arguments.
#' @param title_vars Named character vector, or `NULL` (default). For a mesos
#'   variable whose groups have a title in another column of `data`, such as
#'   codes with a name each, the name is the mesos variable, as named in
#'   `mesos_vars`, and the value the column of the title, such as
#'   `c(programme = "programme_name")`. Each group must have one title.
#' @param parent_vars Named list, or `NULL` (default). For a mesos variable
#'   whose groups belong to other units, the name is the mesos variable, as
#'   named in `mesos_vars`, and the value the columns of `data` with the
#'   parents of each group, the top level first, such as
#'   `list(programme = c("institution", "campus"))`. Each group must have one
#'   value in each of these columns.
#'
#' @return A list with
#'   \describe{
#'     \item{`mesos_df`}{The list of data frames to pass to [setup_mesos()] as
#'       `mesos_df`, named as in `mesos_vars`. With `versions`, it has the
#'       groups that get at least one version. A mesos variable with a title,
#'       parents or a name of its own has the columns `.title` and `.level_1`,
#'       `.level_2` and so on.}
#'     \item{`left_out`}{A data frame of the groups that get no report, with
#'       the columns `mesos_var`, `group`, `n` (its respondents) and `reason`.
#'       With `versions`, the groups that get none of them, with the reason of
#'       each version, such as
#'       `"public: fewer than 10 respondents; internal: fewer than 3 respondents"`.}
#'     \item{`groups`}{A data frame with a row for each group, and with
#'       `versions` for each group and version, with the columns `mesos_var`,
#'       `group`, `version` (`NA` without `versions`), `n`, `size` and `rate`
#'       (`NA` without a size), `report` (`TRUE` for a group that gets the
#'       report) and `reason` (`NA` for a group that gets it).}
#'   }
#' @seealso [setup_mesos()], which also returns `left_out`, for the rows of
#'   `mesos_df` without a group name. [mesos_leave_out()], for the versions.
#' @examples
#' data <- data.frame(
#'   school = c("Ashby", "Ashby", "Ashby", "Brook", NA),
#'   region = c("North", "North", "South", "South", "South")
#' )
#' groups <- mesos_df_from_data(data, mesos_vars = c("school", "region"), min_n = 2)
#' groups$left_out
#' groups$mesos_df
#'
#' # By the response rate, with a public and an internal version
#' sizes <- list(
#'   school = data.frame(school = c("Ashby", "Brook"), size = c(4, 5)),
#'   region = data.frame(region = c("North", "South"), size = c(2, 10))
#' )
#' groups <- mesos_df_from_data(
#'   data, mesos_vars = c("school", "region"), population = sizes,
#'   versions = list(
#'     public = list(min_n = 2, min_rate = 0.5),
#'     internal = list(min_n = 1)
#'   )
#' )
#' groups$groups
#'
#' # Classes under their school: the code tells them apart, the name is the
#' # title, and each school gets a folder with its classes in it
#' classes <- data.frame(
#'   class = c("A-1", "A-1", "B-1", "B-1"),
#'   name = "Class 1",
#'   school = c("Ashby", "Ashby", "Brook", "Brook")
#' )
#' groups <- mesos_df_from_data(
#'   classes, mesos_vars = "class", min_n = 2,
#'   title_vars = c(class = "name"), parent_vars = list(class = "school")
#' )
#' groups$mesos_df
#' @export
mesos_df_from_data <- function(data,
                               mesos_vars,
                               abbreviation_vars = NULL,
                               min_n = 1,
                               min_rate = NULL,
                               population = NULL,
                               versions = NULL,
                               title_vars = NULL,
                               parent_vars = NULL) {
  if (!is.data.frame(data)) {
    cli::cli_abort("{.arg data} must be a data frame, not {.obj_type_friendly {data}}.")
  }
  trees <- mesos_var_names(mesos_vars)
  # Each column once, for the decisions and the messages, which are the same
  # for every element that has its groups.
  columns <- unique(unname(mesos_vars))
  absent <- setdiff(columns, names(data))
  if (length(absent) > 0) {
    cli::cli_abort("{.arg data} has no column {.val {absent}}, named in {.arg mesos_vars}.")
  }
  abbreviation_vars <- check_mesos_columns_arg(abbreviation_vars, "abbreviation_vars", trees, data, "c(school = \"school_abbr\")")
  title_vars <- check_mesos_columns_arg(title_vars, "title_vars", trees, data, "c(programme = \"programme_name\")")
  parent_vars <- check_mesos_columns_arg(parent_vars, "parent_vars", trees, data, "list(programme = c(\"institution\", \"campus\"))", several = TRUE)
  rules <- group_rules(
    min_n = min_n, min_rate = min_rate, versions = versions,
    rule_args_given = c(min_n = !missing(min_n), min_rate = !missing(min_rate))
  )
  population <- check_population(population, columns)
  uses_rate <- any(vapply(rules, function(rule) !is.null(rule$min_rate), logical(1)))
  if (uses_rate) {
    no_sizes <- setdiff(columns, names(population))
    if (length(no_sizes) > 0) {
      cli::cli_abort(c(
        "{.arg min_rate} needs the size of every group, and {.arg population} has none for {.var {no_sizes}}.",
        "i" = "Give {.arg population} a table for each mesos variable, such as {.code list({no_sizes[1]} = data.frame({no_sizes[1]} = <groups>, size = <sizes>))}."
      ))
    }
  }

  parts <- lapply(columns, function(mesos_var) {
    mesos_groups_of_var(
      data = data,
      mesos_var = mesos_var,
      rules = rules,
      sizes = population[[mesos_var]],
      versioned = !is.null(versions)
    )
  })
  names(parts) <- columns
  # An element for each name of `mesos_vars`, with the groups of its column.
  mesos_df <- lapply(seq_along(trees), function(i) {
    tree <- trees[[i]]
    column <- unname(mesos_vars[[i]])
    mesos_df_of_tree(
      data = data,
      mesos_var = column,
      groups = parts[[column]]$kept,
      label = parts[[column]]$label,
      abbreviation_var = abbreviation_vars[[tree]],
      title_var = title_vars[[tree]],
      parent_vars = parent_vars[[tree]],
      named = tree != column
    )
  })
  groups <- do.call(rbind, c(list(groups_table()), lapply(parts, `[[`, "groups")))
  rownames(groups) <- NULL
  left_out <- do.call(rbind, c(list(left_out_table()), lapply(parts, `[[`, "left_out")))
  rownames(left_out) <- NULL

  if (is.null(versions)) {
    inform_left_out(left_out, unit = "respondent")
  } else {
    for (version in names(versions)) {
      not_in <- groups[groups$version == version & !groups$report, , drop = FALSE]
      inform_left_out(
        left_out_table(not_in$mesos_var, not_in$group, not_in$n, not_in$reason),
        lead = cli::format_inline("Version {.val {version}} leaves out")
      )
    }
    inform_left_out(left_out[is.na(left_out$group), , drop = FALSE], unit = "respondent")
  }

  list(
    mesos_df = stats::setNames(mesos_df, trees),
    left_out = left_out,
    groups = groups
  )
}

# The name of each element of `mesos_df`: the name in `mesos_vars`, or the
# column where it has none. A column can be in `mesos_vars` more than once,
# under names of its own (GH #338).
mesos_var_names <- function(mesos_vars, call = rlang::caller_env()) {
  if (!is.character(mesos_vars) || length(mesos_vars) == 0 || anyNA(mesos_vars) ||
    !all(nzchar(mesos_vars))) {
    cli::cli_abort("{.arg mesos_vars} must name one or more columns of {.arg data}, each once.", call = call)
  }
  trees <- names(mesos_vars)
  if (is.null(trees)) trees <- rep("", length(mesos_vars))
  trees[is.na(trees) | !nzchar(trees)] <- mesos_vars[is.na(trees) | !nzchar(trees)]
  if (anyDuplicated(trees)) {
    cli::cli_abort(c(
      "{.arg mesos_vars} must name one or more columns of {.arg data}, each once.",
      "i" = "A column can be in it more than once under names of its own, which name the folders, such as {.code c(programme = \"programme_code\", programme_by_subject = \"programme_code\")}."
    ), call = call)
  }
  is_path <- grepl("[/\\\\]", trees) | trees %in% c(".", "..")
  if (any(is_path)) {
    cli::cli_abort("The names of {.arg mesos_vars} name the folders of the mesos variables, so a name cannot be a path: {.val {trees[is_path]}}.", call = call)
  }
  trees
}

# `abbreviation_vars`, `title_vars` and `parent_vars`, checked: a list named by
# the names of `mesos_vars`, each element the columns of `data` it gives. With
# `several`, an element can give more than one column, the top level first.
check_mesos_columns_arg <- function(x, arg, trees, data, example, several = FALSE,
                                    call = rlang::caller_env()) {
  if (is.null(x)) {
    return(list())
  }
  ok_type <- if (several) is.list(x) && !is.data.frame(x) || is.character(x) else is.character(x)
  if (!ok_type || length(x) == 0 || is.null(names(x)) || anyNA(names(x)) ||
    !all(nzchar(names(x))) || anyDuplicated(names(x))) {
    cli::cli_abort("{.arg {arg}} must be a named {if (several) 'list' else 'character vector'}, such as {.code {example}}.", call = call)
  }
  x <- as.list(x)
  bad <- !vapply(x, function(.x) {
    is.character(.x) && length(.x) > 0 && (several || length(.x) == 1) && !anyNA(.x) && all(nzchar(.x))
  }, logical(1))
  if (any(bad)) {
    cli::cli_abort("{.arg {arg}} must give {if (several) 'one or more columns' else 'one column'} for each name, such as {.code {example}}.", call = call)
  }
  not_mesos <- setdiff(names(x), trees)
  if (length(not_mesos) > 0) {
    cli::cli_abort("{.arg {arg}} names {.val {not_mesos}}, which {?is/are} not in {.arg mesos_vars}.", call = call)
  }
  absent <- setdiff(unlist(x), names(data))
  if (length(absent) > 0) {
    cli::cli_abort("{.arg data} has no column {.val {absent}}, named in {.arg {arg}}.", call = call)
  }
  x
}

# The element of `mesos_df` for one name of `mesos_vars`: the groups that get a
# report, with their abbreviation, and with their title and parents (GH #338).
# An element named otherwise than its column gets `.title`, so that
# setup_mesos() names its folder by the name.
mesos_df_of_tree <- function(data, mesos_var, groups, label, abbreviation_var = NULL,
                             title_var = NULL, parent_vars = NULL, named = FALSE) {
  df <- data.frame(groups, stringsAsFactors = FALSE)
  names(df) <- mesos_var
  if (!is.null(label)) attr(df[[1]], "label") <- label
  if (!is.null(abbreviation_var)) {
    df[[abbreviation_var]] <- one_value_per_group(data, mesos_var, abbreviation_var, groups, "abbreviation")
  }
  if (!is.null(title_var) || length(parent_vars) > 0 || named) {
    df$.title <- if (is.null(title_var)) {
      groups
    } else {
      one_value_per_group(data, mesos_var, title_var, groups, "title", required = TRUE)
    }
  }
  for (i in seq_along(parent_vars)) {
    df[[paste0(".level_", i)]] <- one_value_per_group(data, mesos_var, parent_vars[[i]], groups, "parent", required = TRUE)
  }
  df
}

# The one value that each of `groups` has in `column`, from the rows of `data`
# where `mesos_var` is that group. A missing value counts as a value, so a group
# with a value in some rows and none in others has two. With `required`, a
# group whose value is missing stops the function.
one_value_per_group <- function(data, mesos_var, column, groups, what, required = FALSE) {
  values <- as.character(data[[mesos_var]])
  unnamed <- is_no_group_name(values)
  pairs <- unique(data.frame(
    group = values, value = as.character(data[[column]]), stringsAsFactors = FALSE
  )[!unnamed, , drop = FALSE])
  several <- unique(pairs$group[duplicated(pairs$group)])
  several <- several[several %in% groups]
  if (length(several) > 0) {
    cli::cli_abort(c(
      "Each group of {.var {mesos_var}} must have one {what} in {.var {column}}.",
      "x" = "{.val {several}} {?has/have} more than one{if (required) ', where a missing value counts as one' else ''}."
    ))
  }
  out <- pairs$value[match(groups, pairs$group)]
  none <- groups[is_no_group_name(out)]
  if (required && length(none) > 0) {
    cli::cli_abort(c(
      "Each group of {.var {mesos_var}} must have one {what} in {.var {column}}.",
      "x" = "{.val {none}} {?has/have} none."
    ))
  }
  out
}

# The rules of each version, as a list named by version, each with `min_n` and
# `min_rate` (a data frame of bands, sorted by `n`, or NULL). Without
# `versions`, one unnamed rule from the arguments.
group_rules <- function(min_n, min_rate, versions, rule_args_given) {
  if (is.null(versions)) {
    min_n <- check_min_n(min_n, "min_n")
    return(list(list(min_n = min_n, min_rate = check_min_rate(min_rate, min_n, "min_rate", "min_n"))))
  }
  if (any(rule_args_given)) {
    given <- names(rule_args_given)[rule_args_given]
    cli::cli_abort(c(
      "With {.arg versions}, give {.arg {given}} in the rules of each version, not as {cli::qty(length(given))}{?an argument/arguments}.",
      "i" = "Such as {.code versions = list(public = list(min_n = 10), internal = list(min_n = 3))}."
    ))
  }
  if (!is.list(versions) || is.data.frame(versions) || length(versions) == 0 ||
    is.null(names(versions)) || anyNA(names(versions)) ||
    !all(grepl("^[A-Za-z0-9_.-]+$", names(versions))) ||
    any(names(versions) %in% c(".", "..")) || anyDuplicated(names(versions))) {
    cli::cli_abort(c(
      "{.arg versions} must be a list named by version, such as {.code list(public = list(min_n = 10), internal = list(min_n = 3))}.",
      "i" = "Each version has a name of its own, of letters, digits, {.code _}, {.code -} and {.code .}."
    ))
  }
  lapply(stats::setNames(nm = names(versions)), function(version) {
    rule <- versions[[version]]
    if (!is.list(rule) || is.data.frame(rule) ||
      (length(rule) > 0 && (is.null(names(rule)) || anyNA(names(rule)) || anyDuplicated(names(rule))))) {
      cli::cli_abort("The rules of version {.val {version}} must be a named list, such as {.code list(min_n = 10, min_rate = 0.5)}.")
    }
    unknown <- setdiff(names(rule), c("min_n", "min_rate"))
    if (length(unknown) > 0) {
      cli::cli_abort(c(
        "The rules of version {.val {version}} have {.val {unknown}}, which {?is not a rule/are not rules}.",
        "i" = "The rules are {.val min_n} and {.val min_rate}."
      ))
    }
    arg_n <- paste0("versions$", version, "$min_n")
    min_n <- check_min_n(if ("min_n" %in% names(rule)) rule$min_n else 1, arg_n)
    list(
      min_n = min_n,
      min_rate = check_min_rate(rule$min_rate, min_n, paste0("versions$", version, "$min_rate"), arg_n)
    )
  })
}

check_min_n <- function(min_n, arg) {
  if (!is.numeric(min_n) || length(min_n) != 1 || !is.finite(min_n) || min_n < 1 || min_n != round(min_n)) {
    cli::cli_abort("{.arg {arg}} must be a single whole number of at least 1, not {.code {deparse1(min_n)}}.")
  }
  min_n
}

is_rate <- function(x) {
  is.numeric(x) && !anyNA(x) && all(x >= 0 & x <= 1)
}

check_min_rate <- function(min_rate, min_n, arg, arg_n) {
  if (is.null(min_rate)) {
    return(NULL)
  }
  if (!is.data.frame(min_rate)) {
    if (length(min_rate) != 1 || !is_rate(min_rate)) {
      cli::cli_abort("{.arg {arg}} must be a single rate from 0 to 1, or a data frame with the columns {.code n} and {.code rate}, not {.code {deparse1(min_rate)}}.")
    }
    return(data.frame(n = 1, rate = as.numeric(min_rate)))
  }
  if (!setequal(names(min_rate), c("n", "rate")) || ncol(min_rate) != 2 || nrow(min_rate) == 0) {
    cli::cli_abort("{.arg {arg}} must have the columns {.code n} and {.code rate}, and a row for each number of respondents from which a rate applies.")
  }
  n <- min_rate$n
  if (!is.numeric(n) || anyNA(n) || any(!is.finite(n)) || any(n < 1) || any(n != round(n)) || anyDuplicated(n)) {
    cli::cli_abort("{.code n} of {.arg {arg}} must hold whole numbers of at least 1, each once.")
  }
  if (!is_rate(min_rate$rate)) {
    cli::cli_abort("{.code rate} of {.arg {arg}} must hold rates from 0 to 1.")
  }
  bands <- data.frame(n = as.numeric(n), rate = as.numeric(min_rate$rate))
  bands <- bands[order(bands$n), , drop = FALSE]
  rownames(bands) <- NULL
  if (bands$n[1] > min_n) {
    cli::cli_abort(c(
      "{.arg {arg}} starts at {bands$n[1]} respondents, above {.arg {arg_n}} of {min_n}.",
      "x" = if (bands$n[1] - 1 == min_n) {
        "A group of {min_n} respondent{?s} would have no rate to meet."
      } else {
        "A group of {min_n} to {bands$n[1] - 1} respondents would have no rate to meet."
      },
      "i" = "Start {.code n} at {min_n} or below, or raise {.arg {arg_n}}."
    ))
  }
  bands
}

# The tables of `population`, checked, as a list named by mesos variable of data
# frames with the columns `group` (character) and `size` (numeric).
check_population <- function(population, mesos_vars) {
  if (is.null(population)) {
    return(list())
  }
  if (!is.list(population) || is.data.frame(population) || is.null(names(population)) ||
    anyNA(names(population)) || !all(nzchar(names(population))) || anyDuplicated(names(population))) {
    cli::cli_abort("{.arg population} must be a list named by mesos variable, such as {.code list(school = data.frame(school = <groups>, size = <sizes>))}.")
  }
  not_mesos <- setdiff(names(population), mesos_vars)
  if (length(not_mesos) > 0) {
    cli::cli_abort("{.arg population} names {.val {not_mesos}}, which {?is/are} not in {.arg mesos_vars}.")
  }
  lapply(stats::setNames(nm = names(population)), function(mesos_var) {
    sizes <- population[[mesos_var]]
    if (!is.data.frame(sizes) || !all(c(mesos_var, "size") %in% names(sizes))) {
      cli::cli_abort("{.code population${mesos_var}} must be a data frame with the columns {.code {mesos_var}} and {.code size}.")
    }
    group <- sizes[[mesos_var]]
    if ((!is.character(group) && !is.factor(group)) || any(is_no_group_name(group))) {
      cli::cli_abort("{.code population${mesos_var}${mesos_var}} must name a group in every row, as text.")
    }
    group <- as.character(group)
    twice <- unique(group[duplicated(group)])
    if (length(twice) > 0) {
      cli::cli_abort("{.code population${mesos_var}} has more than one size for {.val {twice}}.")
    }
    size <- sizes$size
    if (!is.numeric(size) || any(!is.na(size) & (!is.finite(size) | size < 0))) {
      cli::cli_abort("{.code population${mesos_var}$size} must hold numbers of at least 0.")
    }
    data.frame(group = group, size = as.numeric(size), stringsAsFactors = FALSE)
  })
}

mesos_groups_of_var <- function(data, mesos_var, rules,
                                sizes = NULL, versioned = FALSE) {
  x <- data[[mesos_var]]
  if (inherits(x, "haven_labelled")) {
    cli::cli_abort(c(
      "{.var {mesos_var}} holds codes with value labels, so its groups would be named by the codes.",
      "i" = "Turn it into a factor first, such as with {.code haven::as_factor()}."
    ))
  }
  if (!is.character(x) && !is.factor(x)) {
    cli::cli_abort("{.var {mesos_var}} must be a character or factor column, not {.obj_type_friendly {x}}.")
  }
  label <- attr(x, "label", exact = TRUE)
  values <- as.character(x)
  unnamed <- is_no_group_name(values)
  groups <- if (is.factor(x)) levels(x) else unique(values[!unnamed])
  groups <- groups[!is_no_group_name(groups)]
  # A group of the population that no one has is a group too, left out for
  # having no respondents.
  if (!is.null(sizes)) groups <- union(groups, sizes$group)
  n <- as.integer(table(factor(values[!unnamed], levels = groups)))

  size <- rate <- rep(NA_real_, length(groups))
  if (!is.null(sizes)) {
    size <- sizes$size[match(groups, sizes$group)]
    no_size <- groups[n > 0 & is.na(size)]
    if (length(no_size) > 0) {
      cli::cli_abort(c(
        "{.code population${mesos_var}} has no size for {length(no_size)} group{?s} with respondents: {.val {no_size}}.",
        "i" = "Every group with respondents needs a size, for its response rate."
      ))
    }
    too_many <- which(!is.na(size) & n > size)
    if (length(too_many) > 0) {
      cli::cli_abort(c(
        "More respondents than the size in {.arg population}, a response rate above 100%, for {length(too_many)} group{?s} of {.var {mesos_var}}:",
        stats::setNames(
          paste0(groups[too_many], ": ", n[too_many], ifelse(n[too_many] == 1, " respondent", " respondents"), ", size ", size[too_many]),
          rep("x", length(too_many))
        ),
        "i" = "Check the sizes, and whether the data has a respondent more than once."
      ))
    }
    rate <- ifelse(!is.na(size) & size > 0, n / size, NA_real_)
  }

  version_names <- if (versioned) names(rules) else NA_character_
  decided <- lapply(version_names, function(version) {
    rule <- if (is.na(version)) rules[[1]] else rules[[version]]
    reason <- group_reasons(n, rate, rule)
    data.frame(
      mesos_var = rep(mesos_var, length(groups)), group = groups,
      version = rep(version, length(groups)), n = n, size = size, rate = rate,
      report = is.na(reason), reason = reason,
      stringsAsFactors = FALSE
    )
  })
  decided <- do.call(rbind, c(list(groups_table()), decided))
  # A row for each group, with its versions together.
  decided <- decided[order(match(decided$group, groups)), , drop = FALSE]
  rownames(decided) <- NULL
  kept <- groups %in% decided$group[decided$report]

  if (!any(kept)) {
    if (!versioned && is.null(rules[[1]]$min_rate)) {
      cli::cli_abort(c(
        "No group of {.var {mesos_var}} has at least {rules[[1]]$min_n} respondent{?s}.",
        "i" = if (length(n) > 0) "The largest has {max(n)}." else "It has no groups."
      ))
    }
    cli::cli_abort(c(
      "No group of {.var {mesos_var}} gets a report{if (versioned) ' in any version' else ''}.",
      "i" = if (length(n) > 0) "The largest has {max(n)} respondent{?s}." else "It has no groups."
    ))
  }

  # The groups that get no report, with the reason of each version.
  out <- decided[!decided$group %in% groups[kept], , drop = FALSE]
  reasons <- if (versioned && nrow(out) > 0) {
    vapply(split(paste0(out$version, ": ", out$reason), factor(out$group, levels = unique(out$group))),
      paste, character(1),
      collapse = "; "
    )
  } else {
    stats::setNames(out$reason, out$group)
  }
  out <- out[!duplicated(out$group), , drop = FALSE]
  left_out <- rbind(
    left_out_table(
      mesos_var = out$mesos_var, group = out$group, n = out$n,
      reason = unname(reasons[out$group])
    ),
    unnamed_left_out(mesos_var, sum(unnamed), reason = "no group name (NA or empty)")
  )
  list(kept = groups[kept], label = label, left_out = left_out, groups = decided)
}

# Why each group gets no report under `rule`, or NA where it gets one. The
# number of respondents is checked first; a group with enough of them is held
# to the rate of the band it reaches.
group_reasons <- function(n, rate, rule) {
  reason <- rep(NA_character_, length(n))
  few <- n < rule$min_n
  reason[few] <- if (rule$min_n == 1) "no respondents" else paste0("fewer than ", rule$min_n, " respondents")
  bands <- rule$min_rate
  if (!is.null(bands)) {
    band <- findInterval(n, bands$n)
    checked <- !few & band > 0
    need <- rep(NA_real_, length(n))
    need[checked] <- bands$rate[band[checked]]
    low <- checked & rate < need
    reason[low] <- paste0("response rate below ", format_percent(need[low]))
  }
  reason
}

format_percent <- function(x) {
  paste0(format(signif(100 * x, 10), scientific = FALSE, trim = TRUE, drop0trailing = TRUE), "%")
}

groups_table <- function() {
  data.frame(
    mesos_var = character(), group = character(), version = character(),
    n = integer(), size = numeric(), rate = numeric(),
    report = logical(), reason = character(),
    stringsAsFactors = FALSE
  )
}

#' Folders to leave out of each version of a report
#'
#' Turns the groups of [mesos_df_from_data()], made with `versions`, and the
#' folders that [setup_mesos()] made for them, into the `leave_out` of
#' [render_versions()]: for each version, the folders of the groups that do
#' not get it.
#'
#' A folder of a group that gets no version, which [setup_mesos()] makes when
#' it is given more groups than `mesos_df_from_data()` kept, is left out of
#' every version. The function stops when the two do not belong together: when
#' a folder is of a group that `groups` does not have, or a group that gets a
#' version has no folder.
#'
#' Where none of the groups of a parent gets a version (see the section
#' Parents of [setup_mesos()]), the folder of the parent is left out in their
#' place, so that its index page is not left with nothing to list. A group in
#' two mesos variables of one column, such as programmes by institution and by
#' subject area, is left out of both.
#'
#' @param groups The list that [mesos_df_from_data()] returns when it is given
#'   `versions`, or its table `groups`.
#' @param setup The list that [setup_mesos()] or [setup_mesos_structure()]
#'   returns, or its table `folders`. A table without the column
#'   `parent_levels` has no parents.
#' @param path String. The folder of the Quarto project, as given to
#'   [render_versions()]. The folders are given from it. Defaults to the
#'   working directory, which is also where the folders of `setup` are read
#'   from when they are not absolute.
#'
#' @return A list named by version, with the folders to leave out of each, as
#'   [render_versions()] takes it in `leave_out`. A version that leaves out no
#'   folder has an empty character vector.
#' @seealso [mesos_df_from_data()], [setup_mesos()], [render_versions()]
#' @examples
#' data <- data.frame(school = rep(c("Ashby", "Brook", "Cole"), c(12, 4, 2)))
#' groups <- mesos_df_from_data(
#'   data, "school",
#'   versions = list(public = list(min_n = 10), internal = list(min_n = 3))
#' )
#' project <- tempfile("report")
#' dir.create(project)
#' chapter <- file.path(project, "_chapter.qmd")
#' writeLines(c("---", "title: Chapter", "---"), chapter)
#' setup <- setup_mesos(
#'   main_directory = project,
#'   files_to_process = chapter,
#'   mesos_df = groups$mesos_df,
#'   read_syntax_pattern = NULL,
#'   read_syntax_replacement = NULL
#' )
#' mesos_leave_out(groups, setup, path = project)
#' @export
mesos_leave_out <- function(groups, setup, path = ".") {
  if (is.list(groups) && !is.data.frame(groups) && "groups" %in% names(groups)) {
    groups <- groups$groups
  }
  if (!is.data.frame(groups) || !all(c("mesos_var", "group", "version", "report") %in% names(groups))) {
    cli::cli_abort("{.arg groups} must be what {.fn mesos_df_from_data} returns, or its table {.code groups}.")
  }
  if (nrow(groups) == 0 || all(is.na(groups$version))) {
    cli::cli_abort(c(
      "{.arg groups} was made without versions, so it has nothing to leave out of one.",
      "i" = "Give {.fn mesos_df_from_data} the rules of each version in {.arg versions}."
    ))
  }
  if (is.list(setup) && !is.data.frame(setup) && "folders" %in% names(setup)) {
    setup <- setup$folders
  }
  if (!is.data.frame(setup) || !all(c("mesos_var", "group", "folder") %in% names(setup))) {
    cli::cli_abort("{.arg setup} must be what {.fn setup_mesos} or {.fn setup_mesos_structure} returns, or its table {.code folders}.")
  }
  if (!rlang::is_string(path) || !nzchar(path)) {
    cli::cli_abort("{.arg path} must be the folder of the Quarto project, as a string.")
  }

  key <- function(df) paste(df$mesos_var, df$group, sep = "\r")
  unknown <- !key(setup) %in% key(groups)
  if (any(unknown)) {
    cli::cli_abort(c(
      "{.arg setup} has folders of groups that {.arg groups} does not have, so it cannot say which versions they get:",
      stats::setNames(paste0(setup$mesos_var[unknown], ": ", setup$group[unknown]), rep("x", sum(unknown))),
      "i" = "Give {.fn setup_mesos} the {.code mesos_df} of the same call of {.fn mesos_df_from_data}."
    ))
  }
  reported <- groups[groups$report, , drop = FALSE]
  no_folder <- unique(reported[!key(reported) %in% key(setup), c("mesos_var", "group"), drop = FALSE])
  if (nrow(no_folder) > 0) {
    cli::cli_abort(c(
      "{nrow(no_folder)} group{?s} that get{?s/} a version {?has/have} no folder in {.arg setup}:",
      stats::setNames(paste0(no_folder$mesos_var, ": ", no_folder$group), rep("x", nrow(no_folder))),
      "i" = "Give {.fn setup_mesos} the {.code mesos_df} of the same call of {.fn mesos_df_from_data}."
    ))
  }

  # One spelling for both: setup_mesos_structure() resolves links and short
  # names in the folders it returns, and setup_mesos() does not.
  project <- canonical_path(path)
  folders <- vapply(setup$folder, canonical_path, character(1), USE.NAMES = FALSE)
  outside <- !path_is_within(folders, project) | path_key(folders) == path_key(project)
  if (any(outside)) {
    cli::cli_abort(c(
      "The folders of the groups must be inside the project {.path {project}}.",
      "x" = "{.path {setup$folder[outside]}} {?is/are} not."
    ))
  }
  folders <- as.character(fs::path_rel(folders, project))
  parents_of <- mesos_parents_of_folders(folders, setup$parent_levels)

  versions <- unique(groups$version)
  lapply(stats::setNames(nm = versions), function(version) {
    gets <- key(groups[groups$version == version & groups$report, , drop = FALSE])
    left <- !key(setup) %in% gets
    # A parent whose groups all go is left out with them, so that its page does
    # not stay with nothing to list (GH #338). It is given in place of them, as
    # render_versions() deletes the folders one by one.
    gone <- unique(unlist(parents_of))
    gone <- gone[vapply(gone, function(parent) {
      all(left[vapply(parents_of, function(.x) parent %in% .x, logical(1))])
    }, logical(1))]
    out <- vapply(seq_along(folders), FUN.VALUE = character(1), FUN = function(i) {
      outermost <- rev(parents_of[[i]])
      outermost <- outermost[outermost %in% gone]
      if (!left[i]) NA_character_ else if (length(outermost) > 0) outermost[1] else folders[i]
    })
    unique(out[!is.na(out)])
  })
}

# The folders of the parents of each group, from the folder of the group up
# (GH #338). `parent_levels` is NULL for a table without the column, in which
# no group has parents.
mesos_parents_of_folders <- function(folders, parent_levels, call = rlang::caller_env()) {
  if (is.null(parent_levels)) {
    parent_levels <- rep(0L, length(folders))
  }
  depth <- lengths(fs::path_split(folders))
  if (!is.numeric(parent_levels) || anyNA(parent_levels) || any(parent_levels < 0) ||
    any(parent_levels != round(parent_levels))) {
    cli::cli_abort("{.code parent_levels} of {.arg setup} must hold whole numbers of at least 0.", call = call)
  }
  # The folder of the mesos variable is no parent, and stays.
  too_many <- parent_levels > depth - 2
  if (any(too_many)) {
    cli::cli_abort(c(
      "{.arg setup} gives a group more levels of parents than its folder has below the folder of its mesos variable:",
      stats::setNames(folders[too_many], rep("x", sum(too_many)))
    ), call = call)
  }
  lapply(seq_along(folders), function(i) {
    out <- character()
    folder <- folders[i]
    for (level in seq_len(parent_levels[i])) {
      folder <- dirname(folder)
      out <- c(out, folder)
    }
    out
  })
}

# The groups a function leaves out, and why: the same columns for
# mesos_df_from_data(), setup_mesos() and setup_mesos_structure().
left_out_table <- function(mesos_var = character(), group = character(),
                           n = integer(), reason = character()) {
  data.frame(
    mesos_var = as.character(mesos_var), group = as.character(group),
    n = as.integer(n), reason = as.character(reason),
    stringsAsFactors = FALSE
  )
}

# Whether each value is no group name: missing, empty, or spaces alone. The one
# test of mesos_df_from_data(), setup_mesos() and setup_mesos_structure() (GH
# #369). setup_mesos() made a group of "" and of spaces, and
# setup_mesos_structure() of spaces, whose page showed the respondents without
# a group under an empty title.
is_no_group_name <- function(x) {
  x <- as.character(x)
  is.na(x) | !nzchar(trimws(x))
}

# Rows without a group name, as one row of `left_out` for each mesos variable
# that has any.
unnamed_left_out <- function(mesos_var, n, reason) {
  keep <- n > 0
  left_out_table(
    mesos_var = mesos_var[keep], group = rep(NA_character_, sum(keep)),
    n = n[keep], reason = rep(reason, sum(keep))
  )
}

# One message for each mesos variable and reason. `unit` is what `n` counts
# for the rows without a group name: respondents in the data, rows of a data
# frame, or values of a vector. `lead` begins the message on the groups.
inform_left_out <- function(left_out, unit = c("respondent", "row", "value"),
                            lead = "Left out") {
  unit <- rlang::arg_match(unit)
  for (mesos_var in unique(left_out$mesos_var)) {
    rows <- left_out[left_out$mesos_var == mesos_var, , drop = FALSE]
    small <- rows[!is.na(rows$group), , drop = FALSE]
    for (reason in unique(small$reason)) {
      these <- small[small$reason == reason, , drop = FALSE]
      items <- paste0(these$group, " (", these$n, ")")
      cli::cli_inform(
        "{lead} {nrow(these)} group{?s} of {.var {mesos_var}} with {reason}: {items}."
      )
    }
    unnamed <- rows[is.na(rows$group), , drop = FALSE]
    for (i in seq_len(nrow(unnamed))) {
      n <- unnamed$n[i]
      what <- if (n == 1) unit else paste0(unit, "s")
      cli::cli_inform("Left out {n} {what} with {unnamed$reason[i]} in {.var {mesos_var}}.")
    }
  }
  invisible(left_out)
}

# The rows dropped in making `mesos_df`, for setup_mesos_structure():
# `n_before` holds the rows or values given for each mesos variable, and each
# data frame of `mesos_df` the ones kept.
mesos_df_left_out <- function(mesos_df, n_before, reason) {
  unnamed_left_out(
    mesos_var = vapply(mesos_df, function(df) names(df)[1], character(1)),
    n = n_before - vapply(mesos_df, nrow, integer(1)),
    reason = reason
  )
}
