# Helper: A path from the top of the site, with `/` between the folders and
# without `.` or empty segments: `./Mesos/./` gives `Mesos`, and `.` gives "".
site_path <- function(x) {
  vapply(strsplit(gsub("\\\\", "/", x), "/", fixed = TRUE), FUN.VALUE = character(1), FUN = function(.x) {
    paste(.x[nzchar(.x) & .x != "."], collapse = "/")
  })
}

# Helper: The restricted folders, and the users who get each of them
#
# The restricted folders are the folders in each parent. A row of
# `username_folder_matching_df` gives its user every restricted folder whose
# name is its `folder`. Without the data frame, the name of the folder is the
# user. The universal users get every folder.
#
# Stops before anything is written when a value is missing or empty, and when
# a folder would have no user.
#
# Returns a data frame with one row per folder: `parent` as given, `name`,
# `path` from the top of the site, and the list column `users`.
restricted_folder_users <- function(local_basepath,
                                    rel_path_base_to_parent_of_user_restricted_folder,
                                    username_folder_matching_df = NULL,
                                    universal_usernames = "admin") {
  parents <- rel_path_base_to_parent_of_user_restricted_folder
  names_by_parent <- lapply(file.path(local_basepath, parents), obtain_mesos_folders_from_parent_folder)
  folders <- data.frame(
    parent = rep(parents, lengths(names_by_parent)),
    name = as.character(unlist(names_by_parent, use.names = FALSE)),
    stringsAsFactors = FALSE
  )
  folders$path <- site_path(file.path(folders$parent, folders$name))

  universal_usernames <- as.character(universal_usernames)
  if (anyNA(universal_usernames) || !all(nzchar(universal_usernames))) {
    cli::cli_abort("{.arg universal_usernames} must hold user names, not missing or empty values.")
  }

  if (is.data.frame(username_folder_matching_df)) {
    map_folder <- as.character(username_folder_matching_df$folder)
    map_user <- as.character(username_folder_matching_df$username)
    if (anyNA(map_folder) || anyNA(map_user) || !all(nzchar(map_folder)) || !all(nzchar(map_user))) {
      cli::cli_abort("{.arg username_folder_matching_df} must have a folder and a username in every row, not missing or empty values.")
    }
    folders$users <- lapply(folders$name, function(.x) map_user[map_folder == .x])
  } else {
    folders$users <- as.list(folders$name)
  }

  folders$users <- lapply(folders$users, function(.x) unique(c(.x, universal_usernames)))
  no_user <- lengths(folders$users) == 0
  if (any(no_user)) {
    cli::cli_abort(c(
      "No user would have access to {.path {folders$path[no_user]}}.",
      "i" = "Give each such folder a user in {.arg username_folder_matching_df}, or name the users who get every folder in {.arg universal_usernames}."
    ))
  }
  folders
}
