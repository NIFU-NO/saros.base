#' Make the Tables of the Chunk Templates Interactive
#'
#' @description
#' Changes a set of chunk templates so that the tables of an HTML report can be
#' sorted and filtered by the reader, with `gt::opt_interactive()`. It is of use
#' for long tables, such as one with a row for each municipality.
#'
#' Pass the result to [refine_chapter_overview()] as `chunk_templates`.
#'
#' @details
#' `gt::opt_interactive()` is added after each `gt::gt()` in the templates. A
#' template that already calls `opt_interactive()` is not changed, nor is one
#' without a table.
#'
#' Reports in Word, PDF and PowerPoint get the ordinary tables, from the same
#' chapter files.
#'
#' gt shows ten rows of an interactive table at a time, with buttons to the next
#' ones. `use_pagination = FALSE` shows all rows.
#'
#' @param chunk_templates *The templates to change*
#'
#'   `obj:<data.frame>` // Required
#'
#'   A set of chunk templates, from [get_chunk_template_defaults()] or of your
#'   own. See [get_chunk_template_defaults()] for its columns.
#'
#' @param ... *More options of the tables*
#'
#'   Named arguments of `gt::opt_interactive()`, such as `use_search = TRUE`,
#'   `use_pagination = FALSE` or `page_size_default = 25`. Their values are
#'   written into the chapter files, so they have to be numbers, strings or
#'   `TRUE` and `FALSE`. The report uses the gt that is installed when it is
#'   rendered, and stops at an argument that this gt does not have.
#'
#' @param use_filters,use_highlight *Filters, and the row under the pointer*
#'
#'   `scalar<logical>` // *default:* `TRUE` (`optional`)
#'
#'   Whether each column has a filter below its heading, and whether the row
#'   under the pointer is highlighted.
#'
#' @param locale *Language of the buttons*
#'
#'   `scalar<character>` // *default:* `NULL` (`optional`)
#'
#'   Passed on to `gt::gt()`, such as `"nb"` for Norwegian. With `NULL`, the
#'   texts are in English.
#'
#' @return `chunk_templates` with the column `.template` changed.
#' @seealso [get_chunk_template_defaults()] for the templates, and
#'   [refine_chapter_overview()], which takes them.
#' @export
#'
#' @examples
#' templates <- make_tables_interactive(
#'   get_chunk_template_defaults(variant = 1),
#'   use_pagination = FALSE
#' )
#'
#' chapter_structure <- refine_chapter_overview(
#'   chapter_overview = ex_survey_ch_overview,
#'   data = ex_survey,
#'   chunk_templates = templates
#' )
make_tables_interactive <- function(chunk_templates,
                                    ...,
                                    use_filters = TRUE,
                                    use_highlight = TRUE,
                                    locale = NULL) {
  call <- rlang::current_env()
  if (!is.data.frame(chunk_templates) || !is.character(chunk_templates[[".template"]])) {
    cli::cli_abort(c(
      "{.arg chunk_templates} must be a data frame with the text of the templates in the column {.var .template}.",
      i = "{.run saros.base::get_chunk_template_defaults()} returns one."
    ))
  }
  if (!is.null(locale) && !(rlang::is_string(locale) && nzchar(locale))) {
    cli::cli_abort("{.arg locale} must be a string such as {.val nb}, or {.code NULL}.")
  }
  options <- c(
    list(use_filters = use_filters, use_highlight = use_highlight),
    rlang::list2(...)
  )
  if (!rlang::is_named(options) || anyDuplicated(names(options)) || "active" %in% names(options)) {
    cli::cli_abort(c(
      "The arguments in {.arg ...} must be named, each name once, as those of {.fn gt::opt_interactive}.",
      i = "{.arg active} is set by {.fn make_tables_interactive}, for only the HTML report has interactive tables."
    ))
  }
  # Written so that widgets are made for HTML alone. gt makes them for Typst and
  # PowerPoint too, which stops the rendering (GH #258).
  options <- c(
    vapply(names(options), function(name) option_as_code(options[[name]], name, call = call), character(1)),
    active = "knitr::is_html_output()"
  )
  interactive <- paste0(
    " |> gt::opt_interactive(", paste(names(options), "=", options, collapse = ", "), ")"
  )
  locale <- if (!is.null(locale)) paste("locale =", option_as_code(locale, "locale", call = call))

  templates <- chunk_templates[[".template"]]
  to_change <- !is.na(templates) & !grepl("opt_interactive(", templates, fixed = TRUE)
  changed <- templates
  changed[to_change] <- vapply(
    templates[to_change], add_to_gt_calls, character(1),
    after = interactive, argument = locale, USE.NAMES = FALSE
  )
  if (identical(changed, templates)) {
    cli::cli_warn(c(
      "No template in {.arg chunk_templates} was changed.",
      i = "None calls {.fn gt::gt}, or those that do already call {.fn gt::opt_interactive}."
    ))
  }
  chunk_templates[[".template"]] <- changed
  chunk_templates
}

# A value as R code that can stand in a chunk template. A template can hold code
# in a string of its own, in single quotes, and braces mean something to glue.
option_as_code <- function(value, name, call = rlang::caller_env()) {
  if (!(is.logical(value) || is.numeric(value) || is.character(value)) ||
    length(value) == 0 || anyNA(value) || any(grepl("['\"\\\\{}]", value))) {
    cli::cli_abort(
      c(
        "{.arg {name}} must be {.code TRUE}, {.code FALSE}, a number or a string, not {.obj_type_friendly {value}}.",
        i = "A string cannot have quotes, braces or backslashes in it."
      ),
      call = call
    )
  }
  paste(deparse(unname(value), width.cutoff = 500L), collapse = "")
}

# `after` behind every call of gt() in `text`, and `argument` in the call when it
# has no such argument. The parentheses of a call can hold others, as in
# `gt(head(x))`.
add_to_gt_calls <- function(text, after, argument = NULL) {
  calls <- gregexpr("(?<![\\w.:])(?:gt::)?gt(\\((?:[^()]++|(?1))*+\\))", text, perl = TRUE)
  regmatches(text, calls) <- list(vapply(regmatches(text, calls)[[1]], function(call) {
    if (!is.null(argument) && !grepl("\\blocale\\s*=", call)) {
      separator <- if (grepl("\\(\\s*\\)$", call)) "" else ", "
      call <- sub("\\s*\\)$", paste0(separator, argument, ")"), call)
    }
    paste0(call, after)
  }, character(1), USE.NAMES = FALSE))
  text
}
