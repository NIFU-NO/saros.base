#' Mesos groups from the data, leaving out groups with too few respondents
#'
#' Makes the `mesos_df` that [setup_mesos()] takes, from the data of the
#' survey: one data frame for each mesos variable, with the groups that have
#' at least `min_n` respondents. It says which groups it leaves out, and why,
#' both in a message for each mesos variable and in the table `left_out`.
#'
#' A group is a value of the mesos variable. Its respondents are the rows of
#' `data` with that value. For a factor, every level is a group, so a level
#' that no one has is left out with `n = 0`. Rows where the mesos variable is
#' missing, empty or spaces alone belong to no group, and are counted in
#' `left_out` as one row with `group = NA`.
#'
#' @param data A data frame with one row for each respondent.
#' @param mesos_vars Character vector. The columns of `data` that are mesos
#'   variables. Each is a character or factor column, and its variable label,
#'   if any, is kept for [setup_mesos()], which shows it as the name of the
#'   mesos variable.
#' @param abbreviation_vars Named character vector, or `NULL` (default). For a
#'   mesos variable whose groups have an abbreviation in `data`, which names
#'   the folder of the group, the name is the mesos variable and the value the
#'   column of the abbreviation, such as `c(school = "school_abbr")`. Each
#'   group must have one abbreviation. Mesos variables that are not named here
#'   get abbreviations made from the group names by [setup_mesos()].
#' @param min_n Whole number, at least 1. The fewest respondents a group can
#'   have and still get its pages. Defaults to 1, which leaves out only groups
#'   that no one has, and rows that have no group.
#'
#' @return A list with
#'   \describe{
#'     \item{`mesos_df`}{The list of data frames to pass to [setup_mesos()] as
#'       `mesos_df`, named by mesos variable.}
#'     \item{`left_out`}{A data frame of the groups left out, with the columns
#'       `mesos_var`, `group`, `n` (its respondents) and `reason`.}
#'   }
#' @seealso [setup_mesos()], which also returns `left_out`, for the rows of
#'   `mesos_df` without a group name.
#' @examples
#' data <- data.frame(
#'   school = c("Ashby", "Ashby", "Ashby", "Brook", NA),
#'   region = c("North", "North", "South", "South", "South")
#' )
#' groups <- mesos_df_from_data(data, mesos_vars = c("school", "region"), min_n = 2)
#' groups$left_out
#' groups$mesos_df
#' @export
mesos_df_from_data <- function(data,
                               mesos_vars,
                               abbreviation_vars = NULL,
                               min_n = 1) {
  if (!is.data.frame(data)) {
    cli::cli_abort("{.arg data} must be a data frame, not {.obj_type_friendly {data}}.")
  }
  if (!is.character(mesos_vars) || length(mesos_vars) == 0 || anyNA(mesos_vars) ||
    !all(nzchar(mesos_vars)) || anyDuplicated(mesos_vars)) {
    cli::cli_abort("{.arg mesos_vars} must name one or more columns of {.arg data}, each once.")
  }
  absent <- setdiff(mesos_vars, names(data))
  if (length(absent) > 0) {
    cli::cli_abort("{.arg data} has no column {.val {absent}}, named in {.arg mesos_vars}.")
  }
  if (!is.null(abbreviation_vars)) {
    if (!is.character(abbreviation_vars) || is.null(names(abbreviation_vars)) ||
      anyNA(abbreviation_vars) || !all(nzchar(names(abbreviation_vars))) ||
      anyDuplicated(names(abbreviation_vars))) {
      cli::cli_abort("{.arg abbreviation_vars} must be a named character vector, such as {.code c(school = \"school_abbr\")}.")
    }
    not_mesos <- setdiff(names(abbreviation_vars), mesos_vars)
    if (length(not_mesos) > 0) {
      cli::cli_abort("{.arg abbreviation_vars} names {.val {not_mesos}}, which {?is/are} not in {.arg mesos_vars}.")
    }
    absent <- setdiff(abbreviation_vars, names(data))
    if (length(absent) > 0) {
      cli::cli_abort("{.arg data} has no column {.val {absent}}, named in {.arg abbreviation_vars}.")
    }
  }
  if (!is.numeric(min_n) || length(min_n) != 1 || !is.finite(min_n) || min_n < 1 || min_n != round(min_n)) {
    cli::cli_abort("{.arg min_n} must be a single whole number of at least 1, not {.code {deparse1(min_n)}}.")
  }

  parts <- lapply(mesos_vars, function(mesos_var) {
    mesos_groups_of_var(
      data = data,
      mesos_var = mesos_var,
      abbreviation_var = if (mesos_var %in% names(abbreviation_vars)) abbreviation_vars[[mesos_var]],
      min_n = min_n
    )
  })
  left_out <- do.call(rbind, c(list(left_out_table()), lapply(parts, `[[`, "left_out")))
  rownames(left_out) <- NULL
  inform_left_out(left_out, unit = "respondent")

  list(
    mesos_df = stats::setNames(lapply(parts, `[[`, "df"), mesos_vars),
    left_out = left_out
  )
}

mesos_groups_of_var <- function(data, mesos_var, abbreviation_var, min_n) {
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
  n <- as.integer(table(factor(values[!unnamed], levels = groups)))
  kept <- n >= min_n

  if (!any(kept)) {
    cli::cli_abort(c(
      "No group of {.var {mesos_var}} has at least {min_n} respondent{?s}.",
      "i" = if (length(n) > 0) "The largest has {max(n)}." else "It has no groups."
    ))
  }

  df <- data.frame(groups[kept], stringsAsFactors = FALSE)
  names(df) <- mesos_var
  if (!is.null(label)) attr(df[[1]], "label") <- label

  if (!is.null(abbreviation_var)) {
    abbr <- as.character(data[[abbreviation_var]])
    pairs <- unique(data.frame(group = values, abbr = abbr, stringsAsFactors = FALSE)[!unnamed, , drop = FALSE])
    several <- unique(pairs$group[duplicated(pairs$group)])
    several <- several[several %in% groups[kept]]
    if (length(several) > 0) {
      cli::cli_abort(c(
        "Each group of {.var {mesos_var}} must have one abbreviation in {.var {abbreviation_var}}.",
        "x" = "{.val {several}} {?has/have} more than one."
      ))
    }
    df[[abbreviation_var]] <- pairs$abbr[match(groups[kept], pairs$group)]
  }

  left_out <- rbind(
    left_out_table(
      mesos_var = rep(mesos_var, sum(!kept)), group = groups[!kept], n = n[!kept],
      reason = rep(if (min_n == 1) "no respondents" else paste0("fewer than ", min_n, " respondents"), sum(!kept))
    ),
    unnamed_left_out(mesos_var, sum(unnamed), reason = "no group name (NA or empty)")
  )
  list(df = df, left_out = left_out)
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

# One message for each mesos variable and kind of reason. `unit` is what `n`
# counts for the rows without a group name: respondents in the data, rows of a
# data frame, or values of a vector.
inform_left_out <- function(left_out, unit = c("respondent", "row", "value")) {
  unit <- rlang::arg_match(unit)
  for (mesos_var in unique(left_out$mesos_var)) {
    rows <- left_out[left_out$mesos_var == mesos_var, , drop = FALSE]
    small <- rows[!is.na(rows$group), , drop = FALSE]
    if (nrow(small) > 0) {
      items <- paste0(small$group, " (", small$n, ")")
      cli::cli_inform(
        "Left out {nrow(small)} group{?s} of {.var {mesos_var}} with {small$reason[1]}: {items}."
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
