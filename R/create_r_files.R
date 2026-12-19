#' Create Folder with Placeholder R-files Based on Structure in CSV-file
#'
#' @inheritParams initialize_saros_project
#'
#' @return No return value, called for side effects
#' @export
#'
#' @examples create_r_files(r_files_out_path = tempdir())
create_r_files <- function(r_files_out_path,
                           r_files_source_path = system.file("templates", "r_files.csv", package = "saros.base"),
                           r_optionals = TRUE,
                           r_add_file_scope = TRUE,
                           r_prefix_file_scope = "### ",
                           r_add_folder_scope_as_README = FALSE,
                           word_separator = NULL,
                           case = c("asis", "sentence", "title", "lower", "upper", "snake"),
                           numbering_prefix = c("none", "max_local", "max_global"),
                           numbering_inheritance = TRUE,
                           numbering_parent_child_separator = word_separator,
                           numbering_name_separator = " ") {
  numbering_prefix <- rlang::arg_match(numbering_prefix)
  data <- utils::read.csv2(file = r_files_source_path)
  if (!all(c("folder_name", "file_name") %in% colnames(data))) cli::cli_abort("Cannot find columns {.var {c('folder_name', 'file_name')}} in {.file {r_files_source_path}}.")
  # A row is a file in a folder. Rows without both, such as the empty rows
  # between the groups of the template, are left out (#359).
  has_text <- function(x) !is.na(x) & nzchar(trimws(x))
  data <- data[has_text(data$folder_name) & has_text(data$file_name), , drop = FALSE]
  if (isFALSE(r_optionals)) {
    # The template names the column `Optional`.
    optional_col <- intersect(c("Optional", "optional"), colnames(data))
    if (length(optional_col) > 0) {
      optional <- toupper(trimws(as.character(data[[optional_col[1]]])))
      data <- data[is.na(optional) | !optional %in% c("1", "TRUE"), , drop = FALSE]
    }
  }

  data$folder_name <- handle_naming_conventions(data$folder_name)
  data$file_name <- handle_naming_conventions(data$file_name)

  # Folder stuff
  for (folder in unique(data$folder_name)) {
    dir.create(path = file.path(r_files_out_path, folder), showWarnings = FALSE, recursive = TRUE)
    README_filepath <- file.path(r_files_out_path, folder, "README.txt")
    if (isTRUE(r_add_folder_scope_as_README) && !file.exists(README_filepath)) {
      cat(data$folder_scope[data$folder_name == folder][1], "\n", file = README_filepath)
    }
  }

  # Files stuff: each file goes in the folder of its row.
  for (i in seq_len(nrow(data))) {
    r_filepath <- file.path(r_files_out_path, data[i, "folder_name"], paste0(data[i, "file_name"], ".R"))
    if (file.exists(r_filepath)) next

    # The placeholder file is always created; `r_add_file_scope` controls only
    # whether the 'file_scope' column is written into it. Previously the flag
    # was accepted and ignored, so the scope was written either way.
    if (isTRUE(r_add_file_scope)) {
      cat(r_prefix_file_scope, data[i, "file_scope"], "\n", file = r_filepath)
    } else {
      file.create(r_filepath)
    }
  }
}
