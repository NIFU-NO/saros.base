#' Propose Indices of Related Questions
#'
#' @description
#' The items of an instrument share the first part of their labels, such as
#' "How confident are you in - Planning". `propose_indices()` finds these sets
#' in the data, says which of them can be averaged into an index, and which
#' items seem to be worded in the opposite direction of the others.
#'
#' The chunk templates of variant 6 and 7 of [get_chunk_template_defaults()]
#' make the same indices without this function. Use it to look at the
#' proposal and change it: rename an index, reverse an item or leave out a
#' set. Then give the table to [refine_chapter_overview()] as `indices`. It
#' can be stored as a spreadsheet in between.
#'
#' @details
#' A set gets `use = FALSE`, with the reason, when
#'
#' - it has a single question,
#' - its questions have different scales, or are neither factors nor numbers,
#' - its questions have fewer than three categories, such as "Yes" and "No".
#'
#' These rules cannot see what the questions mean. Read through the proposal,
#' and set `use` to `FALSE` for
#'
#' - categories without an order, such as regions,
#' - items that do not measure the same thing. A low `alpha` is a sign of it.
#'
#' @param data *Survey data*
#'
#'   `obj:<data.frame>|obj:<tbl_df>` // Required
#'
#' @param label_separator *Variable label separator*
#'
#'   `scalar<character>` // *default:* `" - "` (`optional`)
#'
#' @param categories_treated_as_na *Categories that are not answers*
#'
#'   `vector<character>` // *default:* `NULL` (`optional`)
#'
#'   Such as "Don't know". With `NULL`, the setting of `saros::makeme()`, if
#'   it is set in this session. The report itself uses the setting in effect
#'   when it is rendered.
#'
#' @return A data frame with a row for each question:
#'
#'   \describe{
#'     \item{`index`}{The name of the index, for the reader: the shared part
#'       of the labels.}
#'     \item{`variable`}{The column name of the question.}
#'     \item{`item`}{The rest of the label.}
#'     \item{`use`}{Whether the question goes into the index.}
#'     \item{`reverse`}{Whether to turn the question around. Always `FALSE` in
#'       the proposal, as only you can tell.}
#'     \item{`item_rest`}{The correlation between the question and the average
#'       of the others. A clearly negative one, below -0.2, is a sign that the
#'       question must be reversed.}
#'     \item{`alpha`}{Cronbach's alpha of the set, as its questions are in the
#'       data.}
#'     \item{`reason`}{Why the set is not proposed, or `NA`.}
#'   }
#'
#'   [refine_chapter_overview()] reads `index`, `variable`, `use` and
#'   `reverse`. The last two can be left out.
#' @seealso [refine_chapter_overview()], [get_chunk_template_defaults()]
#' @export
#'
#' @examples
#' indices <- propose_indices(ex_survey)
#' indices[, c("index", "variable", "use", "reason")]
#'
#' # Another name, and a question that is worded the other way around
#' policies <- startsWith(indices$variable, "p_")
#' indices$index[policies] <- "Support of the parties"
#' indices$reverse[indices$variable == "p_2"] <- TRUE
#' structure <- refine_chapter_overview(
#'   chapter_overview = data.frame(chapter = "Politics", dep = "p_1:p_4"),
#'   data = ex_survey,
#'   chunk_templates = get_chunk_template_defaults(variant = 6),
#'   indices = indices
#' )
#' structure[, c(".variable_name_dep", ".index_label", ".index_reverse")]
propose_indices <- function(data,
                            label_separator = " - ",
                            categories_treated_as_na = NULL) {
  if (!is.data.frame(data)) {
    cli::cli_abort("{.arg data} must be a data frame, not {.obj_type_friendly {data}}.")
  }
  check_string(label_separator)
  if (!is.null(categories_treated_as_na) && !is.character(categories_treated_as_na)) {
    cli::cli_abort("{.arg categories_treated_as_na} must be a character vector, not {.obj_type_friendly {categories_treated_as_na}}.")
  }
  labels <- look_for_extended(
    data = data, cols = colnames(data), label_separator = label_separator
  )
  sets <- dplyr::coalesce(labels$.variable_label_prefix, labels$.variable_name)
  out <- lapply(unique(sets), function(set) {
    rows <- which(sets == set)
    variables <- labels$.variable_name[rows]
    judged <- judge_index_set(data[variables], categories_treated_as_na)
    data.frame(
      index = set,
      variable = variables,
      item = labels$.variable_label_suffix[rows],
      use = is.na(judged$reason),
      reverse = FALSE,
      item_rest = round(judged$item_rest, 2),
      alpha = round(judged$alpha, 2),
      reason = judged$reason
    )
  })
  dplyr::bind_rows(out)
}

# Below this correlation with the average of the other questions, a question
# seems to be worded in the opposite direction
index_reverse_below <- -0.2

# Whether the columns of `items` can be averaged into an index: `reason` is NA
# when they can. `item_rest` has a correlation for each question, and `alpha`
# is Cronbach's alpha of the set, both NA when they cannot be computed.
judge_index_set <- function(items, categories_treated_as_na = NULL) {
  if (is.null(categories_treated_as_na)) {
    # The setting of saros, which need not be installed
    categories_treated_as_na <-
      getOption("saros")[["makeme_defaults"]][["categories_treated_as_na"]]
  }
  out <- list(
    reason = NA_character_,
    item_rest = rep(NA_real_, ncol(items)),
    alpha = NA_real_
  )
  is_factor <- vapply(items, is.factor, logical(1))
  is_number <- !is_factor & vapply(items, is.numeric, logical(1))
  scales <- unique(lapply(items, function(x) {
    if (is.factor(x)) setdiff(levels(x), categories_treated_as_na)
  }))
  out$reason <- if (!all(is_factor | is_number)) {
    "neither factors nor numbers"
  } else if (ncol(items) < 2) {
    "a single question"
  } else if (length(scales) > 1) {
    "different scales"
  } else if (all(is_factor) && length(scales[[1]]) < 3) {
    "fewer than three categories"
  } else {
    NA_character_
  }
  if (!is.na(out$reason)) {
    return(out)
  }

  values <- vapply(items, function(x) {
    if (is.factor(x)) {
      as.numeric(match(as.character(x), scales[[1]]))
    } else {
      as.numeric(x)
    }
  }, numeric(nrow(items)))
  values <- matrix(values, nrow = nrow(items))
  k <- ncol(values)
  # A question everyone answers alike has no correlation, and one hardly
  # anyone answers may lack pairs: NA, without a warning
  correlation <- function(x, y) {
    both <- !is.na(x) & !is.na(y)
    if (sum(both) < 3 || stats::sd(x[both]) == 0 || stats::sd(y[both]) == 0) {
      return(NA_real_)
    }
    stats::cor(x[both], y[both])
  }
  out$item_rest <- vapply(seq_len(k), function(i) {
    correlation(values[, i], rowMeans(values[, -i, drop = FALSE], na.rm = TRUE))
  }, numeric(1))
  complete <- values[stats::complete.cases(values), , drop = FALSE]
  if (nrow(complete) >= 3) {
    total <- stats::var(rowSums(complete))
    if (total > 0) {
      out$alpha <- k / (k - 1) * (1 - sum(apply(complete, 2, stats::var)) / total)
    }
  }
  out
}

# Whether each template makes an index: it uses `{.index_label}` or
# `{.index_reverse}`
makes_index <- function(templates) {
  templates <- as.character(templates)
  !is.na(templates) & grepl("{.index_", templates, fixed = TRUE)
}

# `indices` of refine_chapter_overview(), checked: the columns `index`,
# `variable` and `reverse`, and only the rows to use
validate_indices <- function(indices, data) {
  if (is.null(indices)) {
    return(NULL)
  }
  if (!is.data.frame(indices) || !all(c("index", "variable") %in% names(indices))) {
    cli::cli_abort(c(
      "{.arg indices} must be a data frame with the columns {.var index} and {.var variable}.",
      i = "{.fn propose_indices} makes one."
    ))
  }
  flag <- function(column, default) {
    x <- indices[[column]]
    if (is.null(x)) {
      return(rep(default, nrow(indices)))
    }
    # A spreadsheet may hold them as text, as numbers, or empty
    flag <- as.logical(if (is.factor(x)) as.character(x) else x)
    if (any(is.na(flag) & !is.na(x) & !as.character(x) %in% "")) {
      cli::cli_abort("The column {.var {column}} of {.arg indices} must be {.val {TRUE}} or {.val {FALSE}}.")
    }
    flag[is.na(flag)] <- default
    flag
  }
  out <- data.frame(
    index = as.character(indices$index),
    variable = as.character(indices$variable),
    reverse = flag("reverse", FALSE)
  )
  out <- out[flag("use", TRUE), , drop = FALSE]
  if (anyNA(out$variable) || anyNA(out$index) || any(!nzchar(out$index))) {
    cli::cli_abort("Each row of {.arg indices} in use must have a name in {.var index} and in {.var variable}.")
  }
  unknown <- setdiff(out$variable, colnames(data))
  if (length(unknown) > 0) {
    cli::cli_abort("{.arg indices} names {cli::qty(unknown)}{?a variable that is/variables that are} not in {.arg data}: {.var {unknown}}.")
  }
  twice <- unique(out$variable[duplicated(out$variable)])
  if (length(twice) > 0) {
    cli::cli_abort("{.arg indices} has more than one row in use for {.var {twice}}.")
  }
  numbers <- out$variable[out$reverse & vapply(data[out$variable], is.numeric, logical(1))]
  if (length(numbers) > 0) {
    cli::cli_abort(c(
      "Numbers cannot be reversed in {.arg indices}, as the ends of their scale are not known: {.var {numbers}}.",
      i = "Turn them around in {.arg data} first."
    ))
  }
  out
}

# The columns `.index_label` and `.index_reverse` for the rows of templates
# that make an index, and only the rows of questions that go into one.
#
# A set is the questions of a chapter that share the first part of their
# labels, which is what a section is made of. Without `indices`, the rules of
# propose_indices() decide, for the questions the chapter has.
#
# `.index_reverse` names the question on the rows of those to reverse, and is
# NA on the others, so that the template gets the names of those that are left
# after the later filters.
add_index_to_chapter_structure <- function(chapter_structure,
                                           data,
                                           indices = NULL,
                                           log_file = NULL) {
  is_index <- makes_index(chapter_structure$.template)
  if (!any(is_index)) {
    if (!is.null(indices)) {
      cli::cli_warn(c(
        "{.arg indices} is not used, as no template in {.arg chunk_templates} makes an index of these questions.",
        i = "Those of {.code get_chunk_template_defaults(variant = 6)} and {.code 7} do."
      ))
    }
    return(chapter_structure)
  }
  chapter_structure$.index_label <- NA_character_
  chapter_structure$.index_reverse <- NA_character_
  variable <- as.character(chapter_structure$.variable_name_dep)
  prefix <- as.character(chapter_structure$.variable_label_prefix_dep)
  chapter <- as.character(chapter_structure$chapter)
  keep <- rep(TRUE, nrow(chapter_structure))
  made <- skipped <- against <- character()
  made_in <- data.frame(chapter = character(), label = character())

  sets <- unique(data.frame(chapter, prefix)[is_index, , drop = FALSE])
  for (i in seq_len(nrow(sets))) {
    rows <- which(
      is_index & chapter %in% sets$chapter[i] & prefix %in% sets$prefix[i]
    )
    items <- unique(variable[rows])
    set_name <- dplyr::coalesce(sets$prefix[i], items[1])
    if (is.null(indices)) {
      judged <- judge_index_set(data[items])
      reason <- judged$reason
      label <- set_name
      reverse <- character()
      if (is.na(reason)) {
        against <- c(against, items[which(judged$item_rest < index_reverse_below)])
      }
    } else {
      chosen <- indices[indices$variable %in% items, , drop = FALSE]
      label <- unique(chosen$index)
      reason <- if (nrow(chosen) == 0) {
        "not in use in `indices`"
      } else if (nrow(chosen) == 1) {
        "a single question"
      } else {
        NA_character_
      }
      if (length(label) > 1) {
        cli::cli_abort(c(
          "{.arg indices} splits the questions of one section into {length(label)} indices: {.val {label}}.",
          i = "A section has one index. To split them, give the questions labels with different first parts."
        ))
      }
      spread <- made_in$label %in% label & made_in$chapter %in% sets$chapter[i]
      if (any(spread) && is.na(reason)) {
        cli::cli_abort(c(
          "{.arg indices} has the index {.val {label}} in more than one section of a chapter.",
          i = "An index has the questions of one section. Give the questions labels with the same first part to join them."
        ))
      }
      judged <- judge_index_set(data[chosen$variable])
      if (judged$reason %in% c("neither factors nor numbers", "different scales")) {
        cli::cli_abort(c(
          "The questions of the index {.val {label}} cannot be averaged: {judged$reason}.",
          i = "See {.var {chosen$variable}} in {.arg indices}."
        ))
      }
      items <- chosen$variable
      reverse <- chosen$variable[chosen$reverse]
    }

    if (!is.na(reason)) {
      keep[rows] <- FALSE
      skipped <- c(skipped, paste0(set_name, " (", reason, ")"))
      next
    }
    made <- c(made, label)
    made_in <- rbind(made_in, data.frame(chapter = sets$chapter[i], label = label))
    keep[rows] <- variable[rows] %in% items
    chapter_structure$.index_label[rows] <- label
    chapter_structure$.index_reverse[rows] <-
      ifelse(variable[rows] %in% reverse, variable[rows], NA_character_)
  }

  made <- unique(made)
  skipped <- unique(skipped)
  if (length(made) > 0) {
    cli::cli_inform("Making {length(made)} ind{?ex/ices}, the average of related questions: {.val {made}}.")
  }
  if (length(skipped) > 0) {
    cli::cli_inform(c(
      "No index for {length(skipped)} set{?s} of questions: {.val {skipped}}.",
      i = "The templates that make indices leave them out. Change this with {.arg indices}, see {.fn propose_indices}."
    ))
  }
  against <- unique(against)
  if (length(against) > 0) {
    cli::cli_warn(c(
      "{length(against)} question{?s} go{?es/} against the others of the same index: {.var {against}}.",
      i = "Questions worded in the opposite direction must be reversed, or the average is misleading.",
      i = "Set {.code reverse = TRUE} for them in the table of {.fn propose_indices}, and give it as {.arg indices}."
    ))
  }
  if (is_string(log_file) && (length(made) > 0 || length(skipped) > 0)) {
    cat(
      if (length(made) > 0) c("\nIndices made:\n", paste0(made, "\n")),
      if (length(skipped) > 0) c("\nSets of questions without an index:\n", paste0(skipped, "\n")),
      if (length(against) > 0) c("\nQuestions that go against the others of their index:\n", paste0(against, "\n")),
      file = log_file, append = TRUE, sep = ""
    )
  }
  vctrs::vec_slice(chapter_structure, keep)
}
