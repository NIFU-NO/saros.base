
# Checks the paths given to setup_access_restrictions(). Whether the folders
# exist is checked where they are listed, in restricted_folder_users().
#
# It had a `warn` argument that turned the checks into warnings, but no caller
# ever passed it (GH #368), and its first check called the warning or error
# function before choosing it.
validate_access_folder_paths <- function(remote_basepath,
                                         local_basepath = "_site",
                                         rel_path_base_to_parent_of_user_restricted_folder =
                                           file.path( "Reports",
                                                      "2023",
                                                      "Mesos")) {
  if(!is.character(rel_path_base_to_parent_of_user_restricted_folder)) {
    cli::cli_abort("{.arg rel_path_base_to_parent_of_user_restricted_folder} must be a character vector of paths, not {.obj_type_friendly {rel_path_base_to_parent_of_user_restricted_folder}}.")
  }
  if(!rlang::is_string(remote_basepath)) {
    cli::cli_abort("{.arg remote_basepath} must be a string.")
  }
  if(!rlang::is_string(local_basepath)) {
    cli::cli_abort("{.arg local_basepath} must be a string.")
  }
}

