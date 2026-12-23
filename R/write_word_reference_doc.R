#' Write a Word Reference Document for Reports
#'
#' Writes a Word file that Quarto takes the styles of a rendered Word report
#' from. It is the default reference document of Pandoc, with other table
#' styles: the tables of the default chunk templates, which are made with
#' `knitr::kable()` when rendered to Word, get a bold header row with a line
#' under it and text of 10.5 points, and are centred on the page.
#'
#' The document is made with the Pandoc that comes with Quarto, so the Quarto
#' command-line tool must be installed.
#'
#' @section Using the document:
#' Name the file as `reference-doc` in `_quarto.yml`, with its path from the
#' folder of `_quarto.yml`. For a project made with
#' [initialize_saros_project()], which has the file in its folder `Resources`,
#' the path may be `../Resources/word_reference.docx`.
#'
#' ```yaml
#' project:
#'   post-render:
#'     - Rscript -e "saros::quarto_docx_post_render()"
#' format:
#'   docx:
#'     reference-doc: word_reference.docx
#' ```
#'
#' The line under `post-render` lets the columns fit their contents and gives
#' them back their alignment, which Quarto replaces in tables with a label. It
#' needs saros 2.x. The quotes around the code must be double quotes, and the
#' line goes before a step that makes PDF files of the Word files.
#'
#' @section Changing the styles:
#' Open the document in Word, change its styles and save it. Quarto puts
#' figures, callouts and tables with a label in a table of their own, in the
#' style "Table", which sets the 10.5 points. The styles "Body Text" and
#' "Caption" therefore set the size of the body text, so that captions and
#' callouts keep it. To change the size of the body text, change it in those
#' two and in the defaults of the document (in Word: Manage Styles, Set
#' Defaults), but not in "Normal", which the text of the tables is based on.
#'
#' Two things follow the tables, as Word cannot tell them apart: callouts are
#' centred on the page, and a list without space between its items has the size
#' of a table when it is in a callout.
#'
#' @param path String. Path of the file to write, which ends in `.docx`. Its
#'   folder is made if it does not exist.
#' @param overwrite Flag. Whether to replace a file that exists. With `FALSE`,
#'   the default, such a file stops the function.
#'
#' @return `path`, invisibly.
#' @export
#' @examplesIf nzchar(Sys.which("quarto"))
#' write_word_reference_doc(file.path(tempdir(), "word_reference.docx"), overwrite = TRUE)
write_word_reference_doc <- function(path, overwrite = FALSE) {
  if (!rlang::is_string(path) || !grepl("\\.docx$", path, ignore.case = TRUE)) {
    cli::cli_abort("{.arg path} must be the path of a file that ends in {.file .docx}, not {.obj_type_friendly {path}}.")
  }
  if (!rlang::is_bool(overwrite)) {
    cli::cli_abort("{.arg overwrite} must be TRUE or FALSE, not {.obj_type_friendly {overwrite}}.")
  }
  if (file.exists(path) && !overwrite) {
    cli::cli_abort(c(
      "{.file {path}} exists.",
      "i" = "Use {.code overwrite = TRUE} to replace it."
    ))
  }

  folder <- tempfile("word_reference_")
  dir.create(folder)
  on.exit(unlink(folder, recursive = TRUE), add = TRUE)
  original <- file.path(folder, "original.docx")
  parts <- file.path(folder, "parts")
  result <- file.path(folder, "result.docx")

  write_pandoc_reference_doc(original)
  zip::unzip(original, exdir = parts)
  styles_file <- file.path(parts, "word", "styles.xml")
  styles <- readChar(styles_file, file.size(styles_file), useBytes = TRUE)
  Encoding(styles) <- "UTF-8"
  writeBin(charToRaw(enc2utf8(set_word_table_styles(styles))), styles_file)
  zip::zip(result, files = list.files(parts, all.files = TRUE, no.. = TRUE), root = parts, include_directories = FALSE)

  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  if (!file.copy(result, path, overwrite = TRUE)) {
    cli::cli_abort("{.file {path}} cannot be written. Is it open in Word?")
  }
  invisible(path)
}

# Helper: The path of the Quarto command-line tool, "" when it is not found
find_quarto_cli <- function() {
  found <- if (rlang::is_installed("quarto")) {
    tryCatch(quarto::quarto_path(), error = function(e) NULL)
  }
  if (rlang::is_string(found) && nzchar(found)) found else unname(Sys.which("quarto"))
}

# Helper: Write the default reference document of the Pandoc in Quarto
#
# It is made on the machine of the user and not shipped, as it is under the
# licence of Pandoc, the GPL (GH #405).
write_pandoc_reference_doc <- function(path, call = rlang::caller_env()) {
  quarto <- find_quarto_cli()
  if (!nzchar(quarto)) {
    cli::cli_abort(c(
      "The Quarto command-line tool was not found. The reference document is made with the Pandoc in it.",
      "i" = "Install it from {.url https://quarto.org}."
    ), call = call)
  }
  said <- suppressWarnings(system2(
    quarto, c("pandoc", "-o", shQuote(path), "--print-default-data-file", "reference.docx"),
    stdout = TRUE, stderr = TRUE
  ))
  if (!file.exists(path)) {
    cli::cli_abort(c("Quarto did not write the default reference document.", "x" = "{said}"), call = call)
  }
  invisible(path)
}

# Helper: Give the styles of the default reference document of Pandoc the
# tables of a report (GH #405)
#
# Quarto puts every table and figure with a label, and every callout, in a
# table with one cell in the style "Table". What the whole style sets thus
# reaches captions and callouts too:
# - The line and the bold text are set for the header row. Quarto turns that
#   row off in its own tables, and Pandoc turns it on in those with a header.
# - The size reaches every text whose own style sets none. "Body Text" and
#   "Caption" get the size of the body text. "Compact", the style of the text
#   in the cells, is based on "Body Text", so it is based on "Normal" instead.
#   It has its own spacing, the one thing that "Body Text" gave it.
set_word_table_styles <- function(styles, call = rlang::caller_env()) {
  body_size <- stringi::stri_match_first_regex(
    styles, "(?s)<w:docDefaults>.*?<w:sz w:val=\"([0-9]+)\"\\s*/>.*?</w:docDefaults>"
  )[, 2]
  if (is.na(body_size)) {
    cli::cli_abort("The default reference document of Pandoc sets no size for the body text.", call = call)
  }
  size <- paste0("<w:sz w:val=\"", body_size, "\"/><w:szCs w:val=\"", body_size, "\"/>")

  styles <- change_word_style(styles, "Table", function(.x) word_table_style(), call = call)
  styles <- change_word_style(styles, "Compact", function(.x) {
    sub("<w:basedOn w:val=\"BodyText\"", "<w:basedOn w:val=\"Normal\"", .x, fixed = TRUE)
  }, call = call)
  for (id in c("BodyText", "Caption")) {
    styles <- change_word_style(styles, id, function(.x) {
      if (grepl("</w:rPr>", .x, fixed = TRUE)) {
        sub("</w:rPr>", paste0(size, "</w:rPr>"), .x, fixed = TRUE)
      } else {
        sub("</w:style>", paste0("<w:rPr>", size, "</w:rPr></w:style>"), .x, fixed = TRUE)
      }
    }, call = call)
  }
  styles
}

# Helper: Change the definition of one style, which has to be there once
change_word_style <- function(styles, id, change, call = rlang::caller_env()) {
  pattern <- paste0("(?s)<w:style\\b[^>]*\\bw:styleId=\"", id, "\"[^>]*>.*?</w:style>")
  found <- stringi::stri_extract_all_regex(styles, pattern, omit_no_match = TRUE)[[1]]
  new <- if (length(found) == 1L) change(found)
  if (is.null(new) || identical(new, found)) {
    cli::cli_abort(c(
      "The style {.val {id}} in the default reference document of Pandoc is not as expected.",
      "i" = "Your version of Quarto may be newer than this version of saros.base knows."
    ), call = call)
  }
  stringi::stri_replace_first_fixed(styles, found, new)
}

# Helper: The definition of the style "Table". Sizes are in half points.
word_table_style <- function() {
  paste0(
    "<w:style w:type=\"table\" w:default=\"1\" w:styleId=\"Table\">",
    "<w:name w:val=\"Table\"/><w:basedOn w:val=\"TableNormal\"/><w:qFormat/>",
    "<w:rPr><w:sz w:val=\"21\"/><w:szCs w:val=\"21\"/></w:rPr>",
    "<w:tblPr><w:jc w:val=\"center\"/><w:tblInd w:w=\"0\" w:type=\"dxa\"/><w:tblCellMar>",
    "<w:top w:w=\"0\" w:type=\"dxa\"/><w:left w:w=\"108\" w:type=\"dxa\"/>",
    "<w:bottom w:w=\"0\" w:type=\"dxa\"/><w:right w:w=\"108\" w:type=\"dxa\"/>",
    "</w:tblCellMar></w:tblPr>",
    "<w:tblStylePr w:type=\"firstRow\"><w:rPr><w:b/><w:bCs/></w:rPr><w:tcPr><w:tcBorders>",
    "<w:bottom w:val=\"single\" w:sz=\"4\" w:space=\"0\" w:color=\"auto\"/>",
    "</w:tcBorders><w:vAlign w:val=\"bottom\"/></w:tcPr></w:tblStylePr></w:style>"
  )
}
