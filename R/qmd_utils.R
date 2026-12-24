# The setup chunk every generated chapter opens with (GH #119).
#
# The default chunk templates are namespace-qualified as of this change, so
# they no longer need this. It is here for the templates saros.base does not
# control: a project supplying its own `chunk_templates` writes `makeme(...)`
# and `gt(...)` the way the defaults used to, and until now nothing attached
# either package -- not the generated qmd, not this package, not the project
# templates in `inst/`. Such a chapter failed in a *chunk header*
# (`fig.height=fig_height_h_barchart(...)`), which knitr evaluates before the
# chunk body, so it died before running a line of its own code.
#
# Emitted unconditionally rather than alongside the dataset import, which is
# skipped entirely when `attach_chapter_dataset = FALSE`; the packages are
# needed either way.
#
# `include: false` keeps the startup messages out of the rendered chapter,
# which is what the dataset chunk beside it does by way of `echo: false` in
# the YAML.
chapter_setup_chunk <- function(chapter_foldername_clean,
                                packages = c("saros", "gt")) {
  # No packages means no chunk, not an empty one: knitr executes an empty
  # ```{r}``` block and renders a cell for it. `saros` and `gt` are in neither
  # Imports nor Suggests of this package, so a project whose own
  # `chunk_templates` need neither must be able to switch this off rather than
  # gain a hard dependency it never asked for.
  if (length(packages) == 0L) {
    return(NULL)
  }
  stringi::stri_c(
    "```{r}\n",
    "#| label: 'Setup for ", chapter_foldername_clean, "'\n",
    "#| include: false\n",
    stringi::stri_c("library(", packages, ")", collapse = "\n"),
    "\n```",
    ignore_null = TRUE
  )
}

# The chunk that establishes `parameters` for the chapter (GH #270).
#
# `parameters` was assigned nowhere in this package -- it came from an
# organization's `general_formatting.R`, sourced in by a start section the
# caller had to supply, so a chapter generated without one referenced a symbol
# nothing bound.
#
# Which templates that reaches, counted rather than assumed: variants 4 and 5
# read `parameters$` at four sites each, variants 2 and 3 read only `params`,
# and variant 1 reads neither. So this is not a mesos-only concern -- variant
# 5 is the non-mesos variant and reads it, while the mesos variants 2 and 3 do
# not.
#
# The last line is for those mesos variants (GH #275). They read
# `params$mesos_var` and `params$mesos_group`, and knitr makes `params` from
# the YAML of the page alone. `setup_mesos()` writes the values to the
# `_metadata.yml` files, so that they are neither repeated in every page nor
# need a copy of the chapter for every group, and Quarto does not hand those on
# as `params` (quarto-dev/quarto-cli#3663). `parameters` has them, so it stands
# in. A page that has `params` in its own YAML keeps it: that is how a chapter
# renders by itself, and knitr locks the binding.
#
# Separate from the packages chunk on purpose: `chapter_setup_packages = NULL`
# is the documented escape hatch for a project needing neither `saros` nor
# `gt`, and it must not silently take `parameters` with it.
#
# The `exists()` guard makes this a floor, not an override. A project whose
# `general_formatting.R` runs first -- in `report.qmd`, ahead of the chapter
# includes -- keeps its own object; one that runs afterwards overwrites this
# unconditionally, exactly as it did before. `inherits = FALSE` restricts the
# question to the document's own environment, so an unrelated `parameters`
# exported by an attached package cannot suppress the assignment.
#
# `save` is floored rather than assigned, which is the half of #270 the
# external file gets wrong: it assigns `parameters$save <- TRUE`
# unconditionally *after* aggregating, so `save` is the one key its own
# inheritance chain cannot carry. Here `_metadata.yml` wins and the default
# only applies when nothing in the chain set it.
chapter_parameters_chunk <- function(chapter_foldername_clean,
                                     enabled = TRUE) {
  if (!isTRUE(enabled)) {
    return(NULL)
  }
  stringi::stri_c(
    "```{r}\n",
    "#| label: 'Parameters for ", chapter_foldername_clean, "'\n",
    "#| include: false\n",
    'if (!exists("parameters", inherits = FALSE)) {\n',
    '  parameters <- saros.base::aggregate_metadata_yml()[["params"]]\n',
    "  if (is.null(parameters$save)) parameters$save <- TRUE\n",
    "}\n",
    'if (!exists("params", inherits = FALSE)) params <- parameters\n',
    "```",
    ignore_null = TRUE
  )
}

# Does `text` hold a call of `n_range()` that names a crowd? (GH #308)
#
# The crowd has to be among the arguments of that call. A chunk of a mesos
# template also passes `crowd = ` to `makeme()`, next to a call of `n_range()`
# that may have none, so the calls are cut out with their parentheses balanced
# before they are searched. The character class in front keeps `n_range2()` and
# a project's own `my_n_range()` out; `saros::n_range()` is in, since a colon
# is not in the class.
calls_n_range_with_crowd <- function(text) {
  text <- text[!is.na(text)]
  if (length(text) == 0L) {
    return(FALSE)
  }
  calls <- extract_calls(
    stringi::stri_c(text, collapse = "\n"),
    fn = "(^|[^[:alnum:]_.])n_range"
  )
  # An argument named `crowd`: not `data$crowd`, and not a comparison.
  any(grepl("[^[:alnum:]_.$]crowd[[:space:]]*=[^=]", calls))
}

# Does `text` hold a call of `hidden_note()`? (GH #339)
#
# The mesos templates write a note where the `hide_for_crowd_if_*` rules leave
# a figure or table with nothing to show, and `saros::hidden_note()` gives it.
# saros has it since 2.0.0.9000. As for `n_range()`, the character class in
# front keeps a project's own `my_hidden_note()` out, and the parenthesis keeps
# out `translations$hidden_note`, the setting that holds its text.
calls_hidden_note <- function(text) {
  text <- text[!is.na(text)]
  any(grepl("(^|[^[:alnum:]_.$])hidden_note[[:space:]]*\\(", text))
}

# Does `text` hold a call of `add_index()`? The templates that make an index
# call it, and saros 1.x does not have it.
calls_add_index <- function(text) {
  text <- text[!is.na(text)]
  any(grepl("(^|[^[:alnum:]_.$])add_index[[:space:]]*\\(", text))
}

# The chunk that stops a chapter when the installed saros is too old for it,
# and says what to install (GH #308).
#
# Since #280 the tables of the mesos templates call `saros::n_range(crowd = )`.
# saros 1.6.2 from CRAN lacks the argument, and neither package lists the other
# in DESCRIPTION, so nothing checks the pair at install time. Such a chapter
# stopped at its first table with `unused argument (crowd = ...)`, which says
# neither that saros is too old nor how to get one that is not.
#
# Since #339 every template of the mesos variants also calls
# `saros::hidden_note()`, which saros has since 2.0.0.9000 and saros 1.6.3 does
# not. A chapter that calls it asks for it as well, and the message names what
# the chapter needs.
#
# It asks for the function and the argument and not for a version number. 1.6.3
# is carried by development builds of saros that have the argument and by older
# ones that do not, so no comparison of versions is exact.
#
# Only a chapter whose own contents make such a call gets the chunk. A report
# drafted with variants 1 or 5 still renders with saros 1.6.2 and is left
# alone, and a project's own templates are covered by what they call, not by
# which variant they started from.
#
# A chunk of its own, for the reason `chapter_parameters_chunk()` is one:
# `chapter_setup_packages = NULL` must not take it away.
#
# It is the first chunk of the chapter, ahead of the one that attaches saros,
# and it also answers for a saros that is not installed at all. R's own
# "there is no package called 'saros'" leads to `install.packages("saros")`,
# which gives 1.6.2 from CRAN, which this check then refuses: two rounds where
# one message can name the saros that is needed.
#
# The hint for saros.base names the `v1` branch and no tag. A chapter file
# lives longer than any 1.x release, and the branch is where the latest one is.
chapter_saros_check_chunk <- function(chapter_foldername_clean,
                                      chapter_contents) {
  needs_crowd <- calls_n_range_with_crowd(chapter_contents)
  needs_note <- calls_hidden_note(chapter_contents)
  needs_index <- calls_add_index(chapter_contents)
  if (!needs_crowd && !needs_note && !needs_index) {
    return(NULL)
  }
  tests <- c(
    if (needs_crowd) {
      c(
        '!"n_range" %in% getNamespaceExports("saros")',
        '!"crowd" %in% names(formals(saros::n_range))'
      )
    },
    if (needs_note) '!"hidden_note" %in% getNamespaceExports("saros")',
    if (needs_index) '!"add_index" %in% getNamespaceExports("saros")'
  )
  needed <- c(
    if (needs_crowd) "`n_range(crowd = )`",
    if (needs_note) "`hidden_note()`",
    if (needs_index) "`add_index()`"
  )
  lacks <- paste(
    "does not have", c("it", "both", "all of them")[length(needed)]
  )
  stringi::stri_c(
    "```{r}\n",
    "#| label: 'Check of saros for ", chapter_foldername_clean, "'\n",
    "#| include: false\n",
    'if (!requireNamespace("saros", quietly = TRUE) ||\n',
    stringi::stri_c("  ", tests, collapse = " ||\n"), ") {\n",
    "  stop(\n",
    '    "This chapter was drafted with saros.base 2.x and needs a saros that has ',
    cli::ansi_collapse(needed, last = " and "), '.\\n",\n',
    '    if (requireNamespace("saros", quietly = TRUE)) {\n',
    '      paste0("The installed saros (", as.character(utils::packageVersion("saros")), ") ', lacks, '.\\n")\n',
    "    } else {\n",
    '      "saros is not installed, or does not load.\\n"\n',
    "    },\n",
    '    "Install the development version of saros: pak::pak(\\"NIFU-NO/saros\\")\\n",\n',
    '    "Or draft the report again with the 1.x line of saros.base: pak::pak(\\"NIFU-NO/saros.base@v1\\")",\n',
    "    call. = FALSE\n",
    "  )\n",
    "}\n",
    "```",
    ignore_null = TRUE
  )
}

# Helper: Process template section file with optional glue templating
process_template_section <- function(filepath, chapter_structure = NULL, arg_name) {
  if (is.null(filepath) || !rlang::is_string(filepath)) {
    return(NULL)
  }

  # Read the template file
  content <- stringi::stri_c(
    collapse = "\n",
    ignore_null = TRUE,
    readLines(con = filepath)
  )

  # Apply glue templating if chapter_structure is provided
  if (inherits(chapter_structure, "data.frame")) {
    chapter_structure_simplified <- collapse_chapter_structure_to_chr(chapter_structure)
    tryCatch(
      glue::glue_data(chapter_structure_simplified, content, .na = ""),
      error = function(cnd) glue_err(cnd = cnd, arg_name = arg_name)
    )
  } else {
    content
  }
}

# Helper: Finalize QMD content by removing NAs and normalizing newlines
finalize_qmd_content <- function(sections) {
  out <- stringi::stri_remove_na(sections)
  out <- stringi::stri_c(out, collapse = "\n", ignore_null = TRUE)
  out <- stringi::stri_replace_all_regex(out,
    pattern = "\n{3,}",
    replacement = "\n\n\n"
  )
  out
}

# Helper: Generate markdown links to output files in different formats
generate_report_links <- function(output_filename, output_formats) {
  if (!is.character(output_filename) || !is.character(output_formats)) {
    return(NULL)
  }

  stringi::stri_c(
    lapply(output_formats, function(frmt) {
      # Convert typst to pdf for link purposes
      display_format <- if (frmt == "typst") "pdf" else frmt

      stringi::stri_c(
        "-\t[(", toupper(display_format), ")](",
        output_filename, ".", display_format, ")"
      )
    }),
    collapse = "\n"
  )
}
