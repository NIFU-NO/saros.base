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

    # Log removed entries
    removed_entries <- out[!out$.keep_row, ]
    if (nrow(removed_entries) > 0 &&
      ".variable_name_dep" %in% colnames(removed_entries) &&
      ".variable_type_dep" %in% colnames(removed_entries)) {
      removed_vars_dep <- unique(paste0(
        removed_entries$.variable_name_dep,
        " (",
        removed_entries$.variable_type_dep,
        ")"
      ))

      all_removed <- removed_vars_dep

      if (".variable_name_indep" %in% colnames(removed_entries) &&
        ".variable_type_indep" %in% colnames(removed_entries)) {
        removed_vars_indep <- unique(paste0(
          removed_entries$.variable_name_indep,
          " (",
          removed_entries$.variable_type_indep,
          ")"
        ))
        removed_vars_indep <- removed_vars_indep[removed_vars_indep != "NA (NA)"]

        if (length(removed_vars_indep) > 0) {
          all_removed <- c(removed_vars_dep, removed_vars_indep)
        }
      }

      cli::cli_inform("Hiding {nrow(removed_entries)} entr{?y/ies} due to no type match: {.var {cli::ansi_collapse(all_removed, trunc = 100)}}.")
      if (is_string(log_file)) {
        cat("\nHiding entries due to no type match:\n", file = log_file, append = TRUE)
        cat(all_removed, sep = "; ", file = log_file, append = TRUE)
        cat("\n", file = log_file, append = TRUE)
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

# Says that no variable is left to draft, and why (GH #299).
#
# `chapter_structure` holds the names and types of the variables that were
# handed to remove_from_chapter_structure_if_no_type_match(), for a call that
# left no row. The "Hiding ... entries" message of that function is not enough
# here: it counts pairs of variable and template, so it reads the same whether
# a variable is still in the report or gone from it.
#
# A warning and not an error, since the caller may only want to look at the
# structure. draft_report() stops on a structure without rows.
warn_no_chunk_template_matched <- function(chapter_structure) {
  named_with_type <- function(role) {
    name <- as.character(chapter_structure[[paste0(".variable_name_", role)]])
    type <- as.character(chapter_structure[[paste0(".variable_type_", role)]])
    unique(paste0(name, " (", type, ")")[!is.na(name)])
  }
  dep <- named_with_type("dep")
  indep <- named_with_type("indep")
  if (length(dep) == 0) {
    return(invisible(chapter_structure))
  }

  # The nouns are counted here and not with the plural markup of cli, which
  # stops with "Multiple quantities for pluralization" on a text that holds
  # two vectors and a plural ahead of the first.
  dep_noun <- if (length(dep) == 1) "dependent variable" else "dependent variables"
  indep_noun <- if (length(indep) == 1) "independent variable" else "independent variables"
  lacking <-
    if (length(indep) == 0) {
      "No chunk template matches the type of the {dep_noun} {.var {dep}}."
    } else {
      "No chunk template matches the type of the {dep_noun} {.var {dep}}, alone or by the {indep_noun} {.var {indep}}."
    }
  cli::cli_warn(c(
    "No variable is left to draft, so the chapter structure has no rows.",
    x = lacking,
    i = "A chunk template is used for a variable when its {.var .template_variable_type_dep} and {.var .template_variable_type_indep} list the type of the dependent and of the independent variable ({.code NA} for none).",
    i = "{.fun draft_report} stops on a chapter structure without rows."
  ))
  invisible(chapter_structure)
}
