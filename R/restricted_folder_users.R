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
# `username_folder_matching_df` gives its user a folder when its `folder` is
# the path of that folder from `local_basepath`, or the name of the folder
# alone. Without the data frame, the name of the folder is the user. The
# universal users get every folder.
#
# Stops before anything is written when a name alone fits more than one of the
# folders, since each of them would then let in the users of all of them, and
# when a folder would have no user.
#
# Returns a data frame with one row per folder: `parent` as given, `name`,
# `path` from the top of the site, and the list column `users`. Its attribute
# `unmatched` holds the rows of `username_folder_matching_df` that fit none of
# the folders (`folder` and `username`), or NULL without the data frame.
restricted_folder_users <- function(local_basepath,
                                    rel_path_base_to_parent_of_user_restricted_folder,
                                    username_folder_matching_df = NULL,
                                    universal_usernames = "admin") {
  parents <- rel_path_base_to_parent_of_user_restricted_folder
  # Named here, as obtain_mesos_folders_from_parent_folder() can only say that
  # its `x` does not exist (GH #368).
  parent_dirs <- file.path(local_basepath, parents)
  absent <- !dir.exists(parent_dirs)
  if (any(absent)) {
    cli::cli_abort(c(
      "{.arg rel_path_base_to_parent_of_user_restricted_folder} names {cli::qty(sum(absent))}{?a folder/folders} that {?does/do} not exist: {.path {parent_dirs[absent]}}.",
      "i" = "It is the path from {.arg local_basepath} to the folder that holds the restricted folders."
    ))
  }
  names_by_parent <- lapply(parent_dirs, obtain_mesos_folders_from_parent_folder)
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
    map_path <- site_path(map_folder)
    by_name <- !grepl("/", map_path, fixed = TRUE)

    names_used <- unique(map_path[by_name])
    fits <- lapply(names_used, function(.x) unique(folders$path[folders$name == .x]))
    ambiguous <- which(lengths(fits) > 1)
    if (length(ambiguous) > 0) {
      lines <- vapply(ambiguous, FUN.VALUE = character(1), FUN = function(k) {
        cli::format_inline("{.val {names_used[k]}} fits {.path {fits[[k]]}}.")
      })
      example <- fits[[ambiguous[1]]][1]
      cli::cli_abort(c(
        "A folder name in {.arg username_folder_matching_df} must fit only one of the restricted folders.",
        rlang::set_names(gsub("([{}])", "\\1\\1", lines), rep("x", length(lines))),
        "i" = "Write the path of each folder from {.arg local_basepath} in {.field folder} instead, such as {.val {example}}."
      ))
    }

    folders$users <- lapply(seq_len(nrow(folders)), function(i) {
      map_user[map_path == folders$path[i] | (by_name & map_path == folders$name[i])]
    })
    fits_a_folder <- map_path %in% folders$path | (by_name & map_path %in% folders$name)
    unmatched <- data.frame(folder = map_folder[!fits_a_folder], username = map_user[!fits_a_folder],
                            stringsAsFactors = FALSE)
  } else {
    folders$users <- as.list(folders$name)
    unmatched <- NULL
  }

  folders$users <- lapply(folders$users, function(.x) unique(c(.x, universal_usernames)))
  no_user <- lengths(folders$users) == 0
  if (any(no_user)) {
    cli::cli_abort(c(
      "No user would have access to {.path {folders$path[no_user]}}.",
      "i" = "Give each such folder a user in {.arg username_folder_matching_df}, or name the users who get every folder in {.arg universal_usernames}."
    ))
  }
  attr(folders, "unmatched") <- unmatched
  folders
}

# Helper: Warn about the rows of `username_folder_matching_df` that fit none of
# the restricted folders, as restricted_folder_users() leaves them out (GH
# #211). Such a row may be meant, for a group that got no folder, or a typing
# error that leaves its user without the folder.
warn_unmatched_folder_rows <- function(unmatched, max_shown = 10L) {
  if (is.null(unmatched) || nrow(unmatched) == 0) {
    return(invisible(unmatched))
  }
  shown <- utils::head(unmatched, max_shown)
  lines <- vapply(seq_len(nrow(shown)), FUN.VALUE = character(1), FUN = function(k) {
    cli::format_inline("{.val {shown$folder[k]}} for {.val {shown$username[k]}}")
  })
  lines <- gsub("([{}])", "\\1\\1", lines)
  if (nrow(unmatched) > max_shown) {
    lines <- c(lines, paste0("and ", nrow(unmatched) - max_shown, " more"))
  }
  cli::cli_warn(c(
    "{nrow(unmatched)} row{?s} of {.arg username_folder_matching_df} fit{?s/} none of the restricted folders, and {?is/are} left out:",
    rlang::set_names(lines, rep("*", length(lines))),
    "i" = "A {.field folder} is the path of a folder from {.arg local_basepath}, such as {.val Reports/2022/Mesos/unit_a}, or the name of the folder alone."
  ))
  invisible(unmatched)
}
