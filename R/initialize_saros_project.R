#' Initialize Folder Structure
#'
#' Can be used programatically from the console, or simply use the New Project Wizard.
#'
#' The naming and numbering arguments apply to the folders of `structure_path`.
#' The R files of `r_files_out_path`, and their folders, are named as written
#' in `r_files_source_path` (see [create_r_files()]).
#'
#' @param path String, path to where to create the project files
#' @param structure_path String. Path to the YAML file that defines the folder structure. Defaults to system.file("templates", "_project_structure_en.yaml").
#' @param numbering_prefix String. One of c("none", "max_local", "max_global").
#' @param numbering_inheritance Flag. Whether to inherit numbering from parent folder.
#' @param word_separator String. Replace separators between words in folder names. Defaults to NULL.
#' @param numbering_parent_child_separator String. Defaults to word_separator.
#'   Put between the number of a folder's parent and the number of the folder
#'   itself, so it is not used with `numbering_prefix = "none"` or
#'   `numbering_inheritance = FALSE`.
#' @param numbering_name_separator String. Separator between numbering part and name.
#' @param case String. One of c("asis", "sentence", "lower", "upper", "title", "snake").
#'   `"sentence"` puts the first letter of a name in upper case and the rest in
#'   lower case, as `stringr::str_to_sentence()` does; `"title"` does so for
#'   each word.
#' @param replacement_list named character vector. Each name in this vector will be replaced with its `"{{value}}"` in the structure_path file
#' @param create Flag. Whether to make the folders, and in `initialize_saros_project()`
#'   the R files of `r_files_out_path`. With `FALSE` nothing is written, and the
#'   path of each folder is listed instead.
#' @param count_existing_folders Removed in saros.base 2.x. It never had an
#'   effect: the numbering of the folders starts at 1, whatever is in `path`. A
#'   call that gives it stops, and says so.
#' @param r_files_source_path String, path to where to find CSV-field containing the columns folder_name, folder_scope, file_name, file_scope. If NULL, defaults to system.file("templates", "r_files.csv")).
#' @param r_files_out_path String, path to where to place R placeholder files. If NULL, will not create any.
#'   Each file is placed in the folder named in its `folder_name` column.
#' @param r_add_file_scope Flag. Whether to add value from column 'file_scope' to beginning of each file. Default to TRUE.
#' @param r_prefix_file_scope String to add before file_scope. Defaults to "### "
#' @param r_add_folder_scope_as_README Flag. Whether to create README file in each folder with the folder_scope column cell in r_files_source_path. Defaults to FALSE.
#' @param r_optionals Flag. Whether to add files marked as 1 (or TRUE) in the optional column
#'   (`Optional` in the template). Defaults to TRUE.
#' @param word_reference_folder String. Name of the folder, as written in
#'   `structure_path`, that gets `word_reference.docx`, a reference document for
#'   reports rendered to Word (see [write_word_reference_doc()]). If several
#'   folders have the name, the first gets it. A file that exists is left as it
#'   is. Without the Quarto command-line tool the file is not made, and a message
#'   says so. If NULL, will not create any.
#'
#' @return Returns invisibly `path`
#' @export
#'
#' @examples initialize_saros_project(path = tempdir())
initialize_saros_project <-
  function(path,
           structure_path = NULL,
           numbering_prefix = c("none", "max_local", "max_global"),
           numbering_inheritance = TRUE,
           word_separator = NULL,
           numbering_name_separator = " ",
           replacement_list = NULL,
           numbering_parent_child_separator = word_separator,
           case = c("asis", "sentence", "title", "lower", "upper", "snake"),
           count_existing_folders = NULL,
           r_files_out_path = NULL,
           r_files_source_path = system.file("templates", "r_files.csv", package = "saros.base"),
           r_optionals = TRUE,
           r_add_file_scope = TRUE,
           r_prefix_file_scope = "### ",
           r_add_folder_scope_as_README = FALSE,
           create = TRUE,
           word_reference_folder = "Resources") {
    # Taken and never read (GH #383). It keeps its place among the arguments,
    # so that a 1.x call that gives it by position stops here too, rather than
    # binding its value to `r_files_out_path`.
    check_count_existing_folders_removed(!missing(count_existing_folders), "initialize_saros_project")
    if (missing(structure_path) ||
      !rlang::is_string(structure_path) ||
      structure_path == "") {
      structure_path <- system.file("templates", "_project_structure_en.yaml",
        package = "saros.base"
      )
    }

    if (rlang::is_string(word_separator) && word_separator == "NULL") word_separator <- NULL
    word_separator <- stringi::stri_replace_all_fixed(word_separator, "'", "")
    if (rlang::is_string(numbering_name_separator) && numbering_name_separator == "NULL") numbering_name_separator <- NULL
    numbering_name_separator <- stringi::stri_replace_all_fixed(numbering_name_separator, "'", "")
    if (rlang::is_string(numbering_parent_child_separator) && numbering_parent_child_separator == "NULL") numbering_parent_child_separator <- NULL
    numbering_parent_child_separator <- stringi::stri_replace_all_fixed(numbering_parent_child_separator, "'", "")

    if (!is.null(word_reference_folder) && !rlang::is_string(word_reference_folder)) {
      cli::cli_abort("{.arg word_reference_folder} must be a string or NULL, not {.obj_type_friendly {word_reference_folder}}.")
    }
    # A name that the call gives has to be in the structure. The default need
    # not be, as a structure of your own can lack it.
    if (!missing(word_reference_folder) && !is.null(word_reference_folder) && file.exists(structure_path) &&
      !word_reference_folder %in% names_in_structure(yaml::read_yaml(structure_path))) {
      cli::cli_abort("{.arg word_reference_folder} is {.val {word_reference_folder}}, and {.file {structure_path}} has no folder with that name.")
    }

    folder_structure <-
      create_directory_structure(
        path = path,
        structure_path = structure_path,
        numbering_prefix = numbering_prefix,
        numbering_inheritance = numbering_inheritance,
        word_separator = word_separator,
        numbering_name_separator = numbering_name_separator,
        numbering_parent_child_separator = numbering_parent_child_separator,
        case = case,
        replacement_list = replacement_list,
        create = create
      )



    if (isTRUE(create) && !is.null(r_files_out_path)) {
      create_r_files(
        r_files_out_path = r_files_out_path,
        r_files_source_path = r_files_source_path,
        r_optionals = r_optionals,
        r_add_file_scope = r_add_file_scope,
        r_prefix_file_scope = r_prefix_file_scope,
        r_add_folder_scope_as_README = r_add_folder_scope_as_README
      )
    }
    if (isTRUE(create) && !is.null(word_reference_folder)) {
      folders <- directory_structure_folders(
        folder_structure = folder_structure,
        path = path,
        numbering_prefix = rlang::arg_match(numbering_prefix),
        numbering_inheritance = numbering_inheritance,
        word_separator = word_separator,
        numbering_parent_child_separator = numbering_parent_child_separator,
        numbering_name_separator = numbering_name_separator,
        case = rlang::arg_match(case),
        replacement_list = replacement_list
      )
      add_word_reference_doc(folders$path[folders$name == word_reference_folder])
    }
    new_folder_name <- stringi::stri_extract_last_regex(path, pattern = "([^/]+)$")
    cli::cli_inform(new_folder_name) # Only remove if folder is otherwise empty
    invisible(new_folder_name)
  }

# Helper: The names of all folders in a folder structure
names_in_structure <- function(structure) {
  c(names(structure), unlist(lapply(structure, names_in_structure), use.names = FALSE))
}

# Helper: Write the Word reference document into the first of `folders`
#
# A project can be set up without it, so a missing Quarto does not stop the
# function, which has made the folders by then.
add_word_reference_doc <- function(folders) {
  if (length(folders) == 0) {
    return(invisible())
  }
  file <- file.path(folders[1], "word_reference.docx")
  if (file.exists(file)) {
    return(invisible())
  }
  tryCatch(write_word_reference_doc(file), error = function(e) {
    cli::cli_inform(c(
      "!" = "The reference document for Word reports was not made: {conditionMessage(e)}",
      "i" = "Make it later with {.fn write_word_reference_doc}, as {.file {file}}."
    ))
  })
  invisible()
}
