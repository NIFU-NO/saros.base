#' Add a Quarto Format for Slides to a Project
#'
#' Writes the Quarto format `saros-pptx` into a project. With it, a chapter that
#' [draft_report()] wrote, or any other `.qmd` file, is rendered to PowerPoint
#' with a slide for each figure. The chapter itself is not changed, and its
#' other formats are rendered as before.
#'
#' Rendered with the format `pptx` of Quarto, a report loses its tables, and all
#' figures of the mesos chapters, as Quarto leaves out every figure or table
#' with a label that is not a single image. Other slides have no title, and
#' figures that are too small to read.
#'
#' @section Using the format:
#' Render a chapter with the format in the terminal:
#'
#' ```
#' quarto render 1_Chapter.qmd --to saros-pptx
#' ```
#'
#' To use a PowerPoint template of your own, name it as `reference-doc`, with its
#' path from the folder of the chapter:
#'
#' ```
#' quarto render 1_Chapter.qmd --to saros-pptx -M reference-doc:template.pptx
#' ```
#'
#' The figures are made for the slides that Quarto uses, which are 10 by 5.6
#' inches. For a template with more or less room for a figure, change `fig-width`
#' and `fig-height` in `_extensions/saros/_extension.yml`.
#'
#' @section What the slides show:
#' * **Titles.** The title is the headings above the figure, below the one of the
#'   chapter, such as "Working hours - Gender". Tabs, such as those of the target
#'   group and the others, become slides, with the name of the tab in the title.
#' * **Tall charts.** `saros::girafe()` divides a bar chart that is too tall for
#'   a slide over several slides, numbered (1/2) and (2/2). This needs saros 2.x.
#' * **Tables.** Tables with a `tbl-` label, as the default chunk templates
#'   write, are left out, and a message says how many. Set `saros-tables: true`
#'   in the YAML of the chapter, or add `-M saros-tables:true` to the command, to
#'   include them. A long table does not fit a slide. A reference such as
#'   `@tbl-one` in the text does not work without its table.
#' * **Numbers.** The figures have the same numbers as in the report. When a
#'   figure has several slides, the first of them has the number.
#' * **Text.** Text between the figures gets a slide of its own, which a long
#'   text does not fit. Speaker notes, in `::: {.notes}`, go with the slide
#'   before them.
#' * **Links.** The links to download data and figures point to files next to
#'   the chapter, and do not work when the presentation is moved.
#'
#' @param path String. The folder of the Quarto project, with `_quarto.yml`, or
#'   the folder of the chapters when they are in no project. The format is
#'   written to `_extensions/saros` in it.
#' @param overwrite Flag. Whether to replace the format when the folder has it,
#'   as after an update of saros.base. With `FALSE`, the default, that stops the
#'   function.
#'
#' @return The path of the folder of the format, invisibly.
#' @export
#' @examples
#' project <- tempfile("project_")
#' dir.create(project)
#' write_pptx_format(project)
#' list.files(project, recursive = TRUE)
write_pptx_format <- function(path, overwrite = FALSE) {
  if (!rlang::is_string(path)) {
    cli::cli_abort("{.arg path} must be the path of a folder, not {.obj_type_friendly {path}}.")
  }
  if (!rlang::is_bool(overwrite)) {
    cli::cli_abort("{.arg overwrite} must be TRUE or FALSE, not {.obj_type_friendly {overwrite}}.")
  }
  if (!dir.exists(path)) {
    cli::cli_abort("The folder {.file {path}} does not exist.")
  }

  folder <- file.path(path, "_extensions", "saros")
  source <- system.file("quarto", "saros", package = "saros.base", mustWork = TRUE)
  files <- list.files(source)
  if (any(file.exists(file.path(folder, files))) && !overwrite) {
    cli::cli_abort(c(
      "{.file {folder}} has the format.",
      "i" = "Use {.code overwrite = TRUE} to replace it. Changes made to its files are then lost."
    ))
  }

  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  copied <- file.copy(file.path(source, files), folder, overwrite = TRUE)
  if (!all(copied)) {
    cli::cli_abort("{.file {file.path(folder, files[!copied])}} cannot be written.")
  }
  invisible(folder)
}
