remove_from_chapter_structure_if_no_type_match <-
  function(chapter_structure, log_file = NULL) {
    out <-
      chapter_structure |>
      tidyr::separate_wider_delim(
        cols = tidyselect::starts_with(".template_variable_type_dep"),
        delim = ";", names_sep = "_", names_repair = "universal",
        too_few = "align_start",
        cols_remove = TRUE
      ) |>
      tidyr::separate_wider_delim(
        cols = tidyselect::starts_with(".template_variable_type_indep"),
        delim = ";", names_sep = "_", names_repair = "universal",
        too_few = "align_start",
        cols_remove = TRUE
      )
    # Temporarily fixing a bug in tidyr (https://github.com/tidyverse/tidyr/issues/1499)
    colnames(out)[colnames(out) %in% ".template_variable_type_dep_.template_variable_type_dep"] <- ".template_variable_type_dep"
    colnames(out)[colnames(out) %in% ".template_variable_type_indep_.template_variable_type_indep"] <- ".template_variable_type_indep"
    out <-
      out |>
      dplyr::rowwise() |>
      dplyr::mutate(
        .keep_row =
          (is.na(.data$.variable_type_dep) & is.na(.data$.variable_type_dep)) |
            (.data$.variable_type_dep %in%
              dplyr::c_across(tidyselect::starts_with(".template_variable_type_dep")) &
              indep_type_is_listed(
                .data$.variable_type_indep,
                dplyr::c_across(tidyselect::starts_with(".template_variable_type_indep"))
              ))
      ) |>
      dplyr::ungroup()

    # Say what is gone, apart from what merely did not match (GH #310). Each
    # row pairs an entry -- a variable, or a variable by an independent one --
    # with one template. An entry that some template matches is drafted with
    # it, and its other rows are left out as a matter of course. An entry that
    # no template matches is gone from the report. The message used to count
    # all such rows and name every variable in them, so a variable still in the
    # report and one that was gone read the same.
    if (any(!out$.keep_row) &&
      ".variable_name_dep" %in% colnames(out) &&
      ".variable_type_dep" %in% colnames(out)) {
      entries <- type_match_entries(out)
      matched <- unique(entries[out$.keep_row])
      gone <- unique(entries[!out$.keep_row & !entries %in% matched])
      n_unmatched <- sum(!out$.keep_row & entries %in% matched)

      if (length(gone) > 0) {
        cli::cli_inform("Hiding {length(gone)} entr{?y/ies} that no chunk template matches by type: {.var {cli::ansi_collapse(gone, trunc = 100)}}.")
      }
      if (n_unmatched > 0) {
        cli::cli_inform("Skipping {n_unmatched} pair{?s} of an entry and a chunk template whose types do not match. Each entry is drafted with the templates that match it.")
      }
      if (is_string(log_file)) {
        if (length(gone) > 0) {
          cat("\nHiding entries due to no type match:\n", file = log_file, append = TRUE)
          cat(gone, sep = "; ", file = log_file, append = TRUE)
          cat("\n", file = log_file, append = TRUE)
        }
        if (n_unmatched > 0) {
          cat("\nSkipping ", n_unmatched, " pairs of an entry and a chunk template due to no type match.\n",
            file = log_file, append = TRUE, sep = ""
          )
        }
      }
    }

    out <- vctrs::vec_slice(out, out$.keep_row)
    out$.keep_row <- NULL
    out <- dplyr::grouped_df(out, vars = dplyr::group_vars(chapter_structure))
    out
  }

# Whether a chunk template is for an entry whose independent variable has the
# type `type`. `listed` holds the independent types of the template, one to a
# column, padded with NA up to the longest list of the set.
#
# An entry without an independent variable has NA as `type`. It belongs to a
# template that lists no independent type, and not to one whose list is only
# shorter than the longest of the set: `NA %in% c("fct", NA)` is TRUE, which
# gave such an entry a template written for two variables (GH #309).
indep_type_is_listed <- function(type, listed) {
  if (is.na(type)) all(is.na(listed)) else type %in% listed
}

# The entry of each row of a chapter structure, as the messages name it: the
# dependent variable with its type, and the independent one after a multiplication sign (\u00D7) when
# there is one, as the other "Hiding" messages write a pair.
type_match_entries <- function(chapter_structure) {
  with_type <- function(role) {
    paste0(
      chapter_structure[[paste0(".variable_name_", role)]], " (",
      chapter_structure[[paste0(".variable_type_", role)]], ")"
    )
  }
  entries <- with_type("dep")
  if (all(c(".variable_name_indep", ".variable_type_indep") %in% colnames(chapter_structure))) {
    by <- !is.na(chapter_structure$.variable_name_indep)
    entries[by] <- paste0(entries[by], " \u00D7 ", with_type("indep")[by])
  }
  entries[is.na(chapter_structure$.variable_name_dep)] <- NA_character_
  entries
}

# What no chunk template matches, as a sentence: the dependent variables of
# `chapter_structure`, and the independent ones if there are any. Formatted
# here, so that it can be put into another cli message as it is.
no_template_matches <- function(chapter_structure) {
  named_with_type <- function(role) {
    name <- as.character(chapter_structure[[paste0(".variable_name_", role)]])
    type <- as.character(chapter_structure[[paste0(".variable_type_", role)]])
    unique(paste0(name, " (", type, ")")[!is.na(name)])
  }
  dep <- named_with_type("dep")
  indep <- named_with_type("indep")

  # The nouns are counted here and not with the plural markup of cli, which
  # stops with "Multiple quantities for pluralization" on a text that holds
  # two vectors and a plural ahead of the first.
  dep_noun <- if (length(dep) == 1) "dependent variable" else "dependent variables"
  indep_noun <- if (length(indep) == 1) "independent variable" else "independent variables"
  if (length(indep) == 0) {
    cli::format_inline("No chunk template matches the type of the {dep_noun} {.var {dep}}.")
  } else {
    cli::format_inline("No chunk template matches the type of the {dep_noun} {.var {dep}}, alone or by the {indep_noun} {.var {indep}}.")
  }
}

# How a chunk template is chosen, for the warnings below.
template_choice_hint <- "A chunk template is used for a variable when its {.var .template_variable_type_dep} and {.var .template_variable_type_indep} list the type of the dependent and of the independent variable ({.code NA} for none)."

# Says that no variable is left to draft, and why (GH #299).
#
# `chapter_structure` holds the names and types of the variables that were
# handed to remove_from_chapter_structure_if_no_type_match(), for a call that
# left no row. The "Hiding ... entries" message of that function is not enough
# here: it says what is gone, but not that nothing is left.
#
# A warning and not an error, since the caller may only want to look at the
# structure. draft_report() stops on a structure without rows.
warn_no_chunk_template_matched <- function(chapter_structure) {
  if (all(is.na(chapter_structure$.variable_name_dep))) {
    return(invisible(chapter_structure))
  }
  lacking <- no_template_matches(chapter_structure)
  cli::cli_warn(c(
    "No variable is left to draft, so the chapter structure has no rows.",
    x = "{lacking}",
    i = template_choice_hint,
    i = "{.fun draft_report} stops on a chapter structure without rows."
  ))
  invisible(chapter_structure)
}

# Says which chapters of the chapter overview no chunk template is left for,
# and why (GH #310).
#
# `before` holds the chapter and the names and types of the variables that
# were handed to remove_from_chapter_structure_if_no_type_match(), and
# `after` is what that function returned. A chapter none of whose variables a
# template matches is not drafted at all, and the "Hiding" message alone did
# not say so. When no row is left at all, warn_no_chunk_template_matched()
# says that instead.
warn_chapters_without_chunk_template <- function(before, after) {
  with_variables <- before[!is.na(before$.variable_name_dep), , drop = FALSE]
  lost <- setdiff(
    unique(as.character(with_variables$chapter)),
    unique(as.character(after$chapter))
  )
  if (length(lost) == 0) {
    return(invisible(before))
  }
  lacking <- vapply(
    lost,
    function(chapter) {
      no_template_matches(with_variables[as.character(with_variables$chapter) == chapter, , drop = FALSE])
    },
    character(1)
  )
  chapter_noun <- if (length(lost) == 1) "chapter" else "chapters"
  verb <- if (length(lost) == 1) "is" else "are"
  per_chapter <- stats::setNames(
    paste0("{.val {lost[", seq_along(lost), "]}}: {lacking[", seq_along(lost), "]}"),
    rep("x", length(lost))
  )
  cli::cli_warn(c(
    "The {chapter_noun} {.val {lost}} of the chapter overview {verb} left out, as no chunk template matches any of {if (length(lost) == 1) 'its' else 'their'} variables.",
    per_chapter,
    i = template_choice_hint
  ))
  invisible(before)
}
