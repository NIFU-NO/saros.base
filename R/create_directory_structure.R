#' Handle Naming Conventions
#'
#' @param name String. Original folder name.
#' @param case String. One of c("asis", "sentence", "lower", "upper", "title", "snake").
#' @param word_separator String.
#' @param replacement_list Character vector, named.
#' @return String. Modified folder name.
#' @keywords internal
handle_naming_conventions <- function(name = "Journal manuscripts",
                                      case = "asis",
                                      word_separator = NULL,
                                      replacement_list = NULL) {
  # Apply case transformations
  name <-
    switch(case,
      "asis" = name,
      # Upper case at the start of each sentence, lower case elsewhere, as
      # stringr::str_to_sentence() (#382). Without the sentence break iterator
      # this is title case.
      "sentence" = stringi::stri_trans_totitle(name,
        opts_brkiter = stringi::stri_opts_brkiter(type = "sentence")
      ),
      "lower" = stringi::stri_trans_tolower(name),
      "upper" = stringi::stri_trans_toupper(name),
      "title" = stringi::stri_trans_totitle(name),
      "snake" =
        stringi::stri_replace_all_regex(stringi::stri_trans_tolower(name),
          pattern = "[[:space:]]+", replacement = "_"
        )
    )

  # Replace whitespace runs with word_separator
  if (rlang::is_string(word_separator)) {
    # Escape $ and \ so they are treated literally in ICU regex replacement
    escaped_sep <- stringi::stri_replace_all_fixed(word_separator, "\\", "\\\\")
    escaped_sep <- stringi::stri_replace_all_fixed(escaped_sep, "$", "\\$")
    name <- stringi::stri_replace_all_regex(name, pattern = "[[:space:]]+", replacement = escaped_sep)
  }
  for (i in seq_along(replacement_list)) {
    name <- stringi::stri_replace_all_fixed(name,
      pattern = paste0("{{", names(replacement_list)[i], "}}"),
      replacement = unname(replacement_list)[i]
    )
  }

  name
}


#' Stop a call that gives `count_existing_folders`
#'
#' The argument was taken by [create_directory_structure()] and
#' [initialize_saros_project()] and never read (GH #383): the numbering of the
#' folders started at 1 whatever was in `path`.
#'
#' @param given Flag. Whether the call gave the argument.
#' @param fn String. The name of the function that was called.
#' @param call The environment of that function, for the error.
#' @return `NULL`, invisibly, when `given` is `FALSE`.
#' @keywords internal
check_count_existing_folders_removed <- function(given, fn, call = rlang::caller_env()) {
  if (!isTRUE(given)) {
    return(invisible(NULL))
  }
  cli::cli_abort(c(
    "{.arg count_existing_folders} was removed from {.fn {fn}} in saros.base 2.x.",
    "i" = "It never had an effect: the numbering of the folders starts at 1, whatever is in {.arg path}. Leave it out of the call.",
    "i" = "To stay on the 1.x line of saros.base instead, install it with {.code pak::pak(\"NIFU-NO/saros.base@v1\")}."
  ), call = call)
}

#' Handle numbering inheritance
#'
#' @param counter digit
#' @param numbering_prefix One of "none" (no zero-leading prefix), "max_global"
#'        (counts with leading zeroes matching the maximally observed items in any
#'        of the subfolders), "max_local" (same as max_global, but only considering the
#'        current folder of the item)
#' @param parent_numbering String, or NA. If not NA, adds the parent_numbering
#'        to the left side of the counter.
#' @param numbering_parent_child_separator String, separates the parent number from
#'        the child number, if parent_numbering is not NA.
#' @param max_folder_count_digits Integer. The fixed width of the counting.
#'
#' @return String
#' @keywords internal
handle_numbering_inheritance <- function(counter = 1,
                                         numbering_prefix = c("none", "max_global", "max_local"),
                                         max_folder_count_digits = 0,
                                         parent_numbering = NA,
                                         numbering_parent_child_separator = "_") {
  # Generate numbering based on prefix
  numbering <- switch(numbering_prefix,
    "none" = "",
    "max_local" = sprintf(paste0("%0", max_folder_count_digits, "d"), counter),
    "max_global" = sprintf(paste0("%0", max_folder_count_digits, "d"), counter)
  )

  # Combine with parent numbering. A top folder has no parent number, and with
  # "none" no folder has one: both come as "" from create_directory_structure().
  # Joining "" put the separator in front of the names (#381).
  if (!is.na(parent_numbering) && nzchar(parent_numbering)) {
    stringi::stri_c(parent_numbering, numbering_parent_child_separator, numbering, ignore_null = TRUE)
  } else {
    numbering
  }
}

# Recursive function to find the length of the longest list in a nested list
find_longest_list_length <- function(lst) {
  max_length <- 0

  for (item in lst) {
    if (is.list(item) && length(item) > 0) {
      # Recursive call if the item is a list
      candidate_length <- find_longest_list_length(item)
    } else {
      # If the item is not a list, consider the length of the parent list
      candidate_length <- length(lst)
    }

    # Update max_length if a longer list is found
    if (candidate_length > max_length) {
      max_length <- candidate_length
    }
  }

  max_length
}


#' Create a Pre-defined Directory Hierarchy on Disk
#'
#' @inheritParams initialize_saros_project
#' @return No return value, called for side effects
#'
#' @export
#' @examples
#' struct <- create_directory_structure(path = tempdir(), create = FALSE)
create_directory_structure <- function(
    path,
    structure_path = system.file("templates", "_project_structure_en.yaml", package = "saros.base"),
    numbering_prefix = c("none", "max_local", "max_global"),
    numbering_inheritance = TRUE,
    word_separator = NULL,
    numbering_parent_child_separator = word_separator,
    numbering_name_separator = " ",
    case = c("asis", "sentence", "title", "lower", "upper", "snake"),
    replacement_list = c(project_initials = "SSN"),
    create = FALSE,
    count_existing_folders = NULL) {
  # Taken and never read (GH #383). It keeps its place among the arguments, so
  # that a 1.x call that gives it by position stops here too.
  check_count_existing_folders_removed(!missing(count_existing_folders), "create_directory_structure")
  if (!file.exists(structure_path)) cli::cli_abort(message = c(x = "{.arg structure_path} not found: {.file {structure_path}}"))
  numbering_prefix <- rlang::arg_match(numbering_prefix)
  case <- rlang::arg_match(case)
  # Read the YAML file to get the folder structure
  folder_structure <- yaml::read_yaml(structure_path)
  if (length(folder_structure) == 0) cli::cli_abort("{.arg structure_path} has a zero-length list structure: {.file {structure_path}}.")

  folders <- directory_structure_folders(
    folder_structure = folder_structure,
    path = path,
    numbering_prefix = numbering_prefix,
    numbering_inheritance = numbering_inheritance,
    word_separator = word_separator,
    numbering_parent_child_separator = numbering_parent_child_separator,
    numbering_name_separator = numbering_name_separator,
    case = case,
    replacement_list = replacement_list
  )
  # Print or create each folder
  for (full_path in folders$path) {
    if (create) {
      if (!dir.exists(full_path)) {
        dir.create(full_path, recursive = TRUE, showWarnings = FALSE)
      }
    } else {
      cli::cli_inform(full_path)
    }
  }
  invisible(folder_structure)
}

#' The folders of a folder structure
#'
#' @inheritParams create_directory_structure
#' @param folder_structure List. The structure, as read from its YAML file.
#' @return Data frame with a row for each folder, a folder before those in it:
#'   `name`, as written in the structure, and `path`.
#' @keywords internal
directory_structure_folders <- function(folder_structure,
                                        path,
                                        numbering_prefix,
                                        numbering_inheritance,
                                        word_separator,
                                        numbering_parent_child_separator,
                                        numbering_name_separator,
                                        case,
                                        replacement_list) {
  if (numbering_prefix == "max_global") {
    max_folder_count_digits <- find_longest_list_length(folder_structure)
    max_folder_count_digits <- floor(log10(max_folder_count_digits)) + 1
    if (max_folder_count_digits == -Inf) {
      cli::cli_abort("Internal error: {.arg max_folder_count_digits} is {.val -Inf}, indicating an empty folder structure.")
    }
  } else {
    max_folder_count_digits <- 0
  }

  counter <- 1
  # Recursive function to traverse the folders
  list_folders_recursive <- function(folder_list, parent_path, parent_numbering = "") {
    out <- list()
    for (name in names(folder_list)) {
      # Apply naming conventions
      modified_name <- handle_naming_conventions(
        name = name, case = case, word_separator = word_separator,
        replacement_list = replacement_list
      )

      # Handle numbering inheritance
      if (numbering_prefix == "max_local") {
        max_folder_count_digits <- floor(log10(length(folder_list))) + 1
      }
      numbering <- handle_numbering_inheritance(
        counter = counter,
        numbering_prefix = numbering_prefix,
        max_folder_count_digits = max_folder_count_digits,
        parent_numbering = if (numbering_inheritance) parent_numbering else NA,
        numbering_parent_child_separator = numbering_parent_child_separator
      )

      # Full folder name
      full_name <- stringi::stri_c(numbering,
        if (numbering != "") numbering_name_separator,
        modified_name,
        ignore_null = TRUE
      )

      # Full path
      full_path <- file.path(parent_path, full_name)

      out <- c(out, list(data.frame(name = name, path = full_path)))

      counter <- counter + 1
      # Recursive call for sub-folders
      if (is.list(folder_list[[name]])) {
        out <- c(out, list_folders_recursive(
          folder_list = folder_list[[name]],
          parent_path = full_path,
          parent_numbering = numbering
        ))
      }
    }
    out
  }

  do.call(rbind, list_folders_recursive(folder_list = folder_structure, parent_path = path))
}
