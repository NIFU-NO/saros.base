# Sections as tabs (GH #50) and collapsible sections (GH #72).
#
# `section_layout` is what gen_qmd_structure() gets from draft_report(): the
# groups shown as tabs, those that can be collapsed, whether these are closed at
# first, and the texts. Both traversal engines in gen_qmd_structure.R use the
# functions here, so that an opening line and its closing line are always decided
# by the same code: a `<details>` or `:::` that is never closed hides the rest of
# the chapter, with nothing but a line in the log of Quarto.

section_layout <- function(tabset = NULL, collapsible = NULL, collapsed = TRUE, labels = NULL) {
  defaults <- eval(formals(draft_report)$section_labels)
  list(
    tabset = tabset,
    collapsible = collapsible,
    collapsed = collapsed,
    labels = c(labels, defaults[setdiff(names(defaults), names(labels))])
  )
}

# Stops draft_report() before it writes anything.
check_section_layout <- function(tabset_heading_for_group,
                                 collapsible_heading_for_group,
                                 all_collapsed,
                                 section_labels,
                                 prefix_heading_for_group,
                                 chapter_structure,
                                 call = rlang::caller_env()) {
  groups <- dplyr::group_vars(chapter_structure)
  check_groups <- function(x, arg) {
    if (is.null(x)) {
      return(invisible(NULL))
    }
    if (!is.character(x) || anyNA(x)) {
      cli::cli_abort("{.arg {arg}} must be a character vector or {.code NULL}, not {.obj_type_friendly {x}}.", call = call)
    }
    unknown <- setdiff(x, groups[-1])
    if (length(unknown) > 0) {
      cli::cli_abort(
        c(
          "{.val {unknown}} in {.arg {arg}} {cli::qty(length(unknown))}{?is/are} not {?a section/sections} of the chapters.",
          i = "The sections are made from {.val {groups[-1]}}, set with {.arg organize_by} in {.fn refine_chapter_overview}.",
          if (groups[1] %in% unknown) c(i = "{.val {groups[1]}} divides the report into chapters, which are files of their own.")
        ),
        call = call
      )
    }
  }
  check_groups(tabset_heading_for_group, "tabset_heading_for_group")
  check_groups(collapsible_heading_for_group, "collapsible_heading_for_group")

  both <- intersect(tabset_heading_for_group, collapsible_heading_for_group)
  if (length(both) > 0) {
    cli::cli_abort(
      "{.val {both}} cannot be in both {.arg tabset_heading_for_group} and {.arg collapsible_heading_for_group}.",
      call = call
    )
  }
  prefixed <- intersect(tabset_heading_for_group, names(prefix_heading_for_group))
  if (length(prefixed) > 0) {
    cli::cli_abort(
      c(
        "{.val {prefixed}} cannot be in both {.arg tabset_heading_for_group} and {.arg prefix_heading_for_group}.",
        i = "A prefix stands above the heading. Quarto leaves out what stands above the first tab."
      ),
      call = call
    )
  }
  if (!is_bool(all_collapsed)) {
    cli::cli_abort("{.arg all_collapsed} must be {.code TRUE} or {.code FALSE}, not {.obj_type_friendly {all_collapsed}}.", call = call)
  }
  if (!is.null(section_labels) &&
    !(is.character(section_labels) && rlang::is_dictionaryish(section_labels) &&
      !anyNA(section_labels) && all(nzchar(section_labels)))) {
    cli::cli_abort(
      "{.arg section_labels} must be a character vector with a name for each text, as {.code c(cat_plot_html = \"Figure\")}.",
      call = call
    )
  }
  invisible(NULL)
}

# Whether the sections at a level are tabs. A single section is not: a tab with
# nothing beside it only hides that there is one.
is_tabset_level <- function(grouped_data, level, section_layout) {
  colnames(grouped_data)[level] %in% section_layout$tabset &&
    length(level_values(grouped_data, level)) > 1
}

# The name of a section that has to have one: a text of `section_labels`, or the
# heading that the section would have. Results without an independent variable
# have no value in its column. Quarto leaves out what stands above the first tab,
# so these need a name too, or they would be gone from the report.
section_label <- function(value, heading, group, section_layout) {
  labels <- section_layout$labels
  heading <- stringi::stri_remove_empty_na(as.character(heading))
  if (is.na(value) && endsWith(group, "_indep")) {
    labels[[".no_indep"]]
  } else if (value %in% names(labels)) {
    labels[[value]]
  } else if (length(heading) > 0) {
    heading[1]
  } else {
    if (is.na(value)) "NA" else as.character(value)
  }
}

# All sections of a level, in a tabset where they are tabs
wrap_level <- function(output, grouped_data, level, section_layout) {
  if (!is_tabset_level(grouped_data, level, section_layout) || !any(nzchar(output))) {
    return(output)
  }
  stringi::stri_c("::: {.panel-tabset}\n\n", stringi::stri_trim_both(output), "\n\n:::\n")
}

# The lines around the content of a collapsible section. Raw HTML, and not a
# callout of Quarto, which other formats show as a box. They leave out raw HTML.
#
# The content is in a div, so that the section elements that pandoc makes of the
# headings in it end before `</details>` does. Without it, a browser ends the
# elements around the section too, such as a tab.
collapsible_lines <- function(label, collapsed) {
  label <- stringi::stri_replace_all_fixed(
    label, c("&", "<", ">"), c("&amp;", "&lt;", "&gt;"),
    vectorize_all = FALSE
  )
  html <- function(x) stringi::stri_c("```{=html}\n", x, "\n```")
  details <- stringi::stri_c("<details class=\"saros-collapsible\"", if (!collapsed) " open" else "", ">")
  list(
    open = stringi::stri_c(
      html(stringi::stri_c(details, "\n<summary>", label, "</summary>")),
      "\n\n::: {.saros-collapsible-content}"
    ),
    close = stringi::stri_c(":::\n\n", html("</details>"))
  )
}
