create__headers_file <- function(remote_basepath = "/home/", # Not used in this function, included for consistency
                                 local_basepath = fs::path(tempdir(), "_site"),
                                 rel_path_base_to_parent_of_user_restricted_folder = fs::path(tempdir(), "Reports", "2022", "Mesos"),
                                 local_main_password_path = ".main_htpasswd_public",
                                 username_folder_matching_df = NULL,
                                 universal_usernames = c("admin"),
                                 log_rounds = 12,
                                 append_users = TRUE,
                                 password_input = "prompt") {
  folders <- restricted_folder_users(
    local_basepath = local_basepath,
    rel_path_base_to_parent_of_user_restricted_folder = rel_path_base_to_parent_of_user_restricted_folder,
    username_folder_matching_df = username_folder_matching_df,
    universal_usernames = universal_usernames
  )

  out <-
    lapply(seq_len(nrow(folders)), FUN = function(k) {
      user_names <- folders$users[[k]]

      credentials <- refer_main_password_file(
        x = local_main_password_path,
        usernames = user_names,
        log_rounds = log_rounds,
        append_users = append_users,
        password_input = password_input
      )

      # The rule is a URL path: `/` between folders, whatever way the parent is written.
      path <- folders$path[k]
      credentials_flattened <- stringi::stri_c(user_names,
        ":", unname(credentials[user_names]),
        collapse = " ", ignore_null = TRUE
      )
      stringi::stri_c(path, "/*\n  Basic-Auth: ", credentials_flattened)
    })

  out_file <- stringi::stri_c(local_basepath, .Platform$file.sep, "_headers") # No file.path because of _headers lacking extension
  out <- unlist(out)
  # Written as UTF-8 bytes (#362). cat() went through the native encoding, so
  # in a locale that is not UTF-8 the file was in the encoding of the locale,
  # and a letter of a username that the locale lacks became the text
  # "<U+00E5>". For ASCII text the bytes are those cat(sep = "\n") wrote,
  # which is a newline alone when there are no folders.
  if (length(out) == 0) out <- ""
  writeLines(enc2utf8(out), out_file, useBytes = TRUE)

  out_file
}
