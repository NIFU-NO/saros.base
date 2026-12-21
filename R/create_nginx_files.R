# Helper: Check the nginx arguments of setup_access_restrictions() before
# anything is written (GH #285).
#
# The files for nginx do not go into the site: its password files would be
# served with the pages, and nginx reads its configuration from a folder of
# its own. So `nginx_dir` is a local folder outside `local_basepath`, and
# `nginx_server_dir` is where the administrator puts that folder on the
# server, which the configuration names.
validate_nginx_dirs <- function(type, local_basepath, nginx_dir, nginx_server_dir) {
  if (type != "nginx") {
    if (!is.null(nginx_dir)) {
      cli::cli_abort(c(
        "{.arg nginx_dir} is only used with {.code type = \"nginx\"}, not {.val {type}}.",
        "i" = "Leave it out of the call, or give {.code type = \"nginx\"}."
      ))
    }
    return(invisible())
  }
  if (is.null(nginx_dir)) {
    cli::cli_abort(c(
      "{.code type = \"nginx\"} needs {.arg nginx_dir}, a local folder for the configuration and the password files.",
      "i" = "It has to be outside {.arg local_basepath}, as the files in the site are published with it."
    ))
  }
  if (!rlang::is_string(nginx_dir) || is.na(nginx_dir) || !nzchar(nginx_dir)) {
    cli::cli_abort("{.arg nginx_dir} must be a string, the path of a folder.")
  }
  inside <- function(path, parent) {
    path <- as.character(fs::path_abs(path))
    parent <- as.character(fs::path_abs(parent))
    if (.Platform$OS.type == "windows") {
      path <- tolower(path)
      parent <- tolower(parent)
    }
    path == parent || startsWith(path, paste0(sub("/+$", "", parent), "/"))
  }
  if (inside(nginx_dir, local_basepath)) {
    cli::cli_abort(c(
      "{.arg nginx_dir} must be outside {.arg local_basepath}, not {.path {nginx_dir}}.",
      "i" = "Everything in {.path {local_basepath}} is published with the site, the password files too."
    ))
  }
  if (!rlang::is_string(nginx_server_dir) || is.na(nginx_server_dir) || !nzchar(nginx_server_dir)) {
    cli::cli_abort("{.arg nginx_server_dir} must be a string, the folder on the server that holds the files of {.arg nginx_dir}.")
  }
  check_nginx_string(
    nginx_server_dir,
    what = "{.arg nginx_server_dir}",
    hint = "Give the folder with {.code /} between its parts."
  )
  invisible()
}

# Helper: A string that goes into the configuration between double quotes.
# nginx reads a backslash and a double quote in it as an escape and an end,
# and a `$` in a file name as a variable. `what` and `hint` are cli text.
check_nginx_string <- function(x, what, hint) {
  bad <- grepl("[\"\\\\$[:cntrl:]]", x, perl = TRUE)
  if (any(bad)) {
    cli::cli_abort(c(
      paste0(what, " cannot hold a double quote, a backslash, a {.code $} or a control character, as nginx would read them as part of its syntax: {.val {x[bad]}}."),
      "i" = hint
    ))
  }
  invisible()
}

# Helper: Write the configuration and the password files for nginx (GH #285)
#
# `saros_access.conf` in `nginx_dir` has one location block per restricted
# folder, with the path of the folder from the top of the site. Each block
# names the password file of its folder, `<path>.htpasswd`, which is written
# under `nginx_dir` and is read by nginx from under `nginx_server_dir`.
#
# A block is a `^~` prefix location: nginx then uses it for every address in
# the folder, and does not go on to the regular-expression locations of the
# server, such as one for images or `.html` files, which would answer for the
# folder without the password.
#
# The files are written as UTF-8 with a line feed at the end of each line,
# as on the server.
create_nginx_files <- function(local_basepath,
                               rel_path_base_to_parent_of_user_restricted_folder,
                               session,
                               username_folder_matching_df = NULL,
                               universal_usernames = c("admin"),
                               log_rounds = 12,
                               append_users = TRUE,
                               password_input = "prompt",
                               nginx_dir,
                               nginx_server_dir = "/etc/nginx/saros") {
  folders <- restricted_folder_users(
    local_basepath = local_basepath,
    rel_path_base_to_parent_of_user_restricted_folder = rel_path_base_to_parent_of_user_restricted_folder,
    username_folder_matching_df = username_folder_matching_df,
    universal_usernames = universal_usernames
  )
  check_nginx_string(
    folders$path,
    what = "The path of a restricted folder",
    hint = "Nothing was written. Rename the folder, and run the function again."
  )

  # Without a trailing `/`, so that "/" gives "" and the files "/<path>".
  server_dir <- sub("/+$", "", nginx_server_dir)
  blocks <- lapply(seq_len(nrow(folders)), function(k) {
    path <- folders$path[k]
    credentials <- refer_password_store(
      session = session,
      usernames = folders$users[[k]],
      log_rounds = log_rounds,
      append_users = append_users,
      password_input = password_input
    )
    password_file <- paste0(path, ".htpasswd")
    local_file <- file.path(nginx_dir, password_file)
    dir.create(dirname(local_file), recursive = TRUE, showWarnings = FALSE)
    write_lf_lines(paste0(names(credentials), ":", unname(credentials)), local_file)
    list(
      file = local_file,
      lines = c(
        paste0("location ^~ \"/", path, "/\" {"),
        paste0("    auth_basic \"Saros-report access: ", folders$name[k], "\";"),
        paste0("    auth_basic_user_file \"", server_dir, "/", password_file, "\";"),
        "}"
      )
    )
  })

  conf <- c(
    "# Written by saros.base::setup_access_restrictions(type = \"nginx\").",
    paste0("# Put the files of this folder in ", if (nzchar(server_dir)) server_dir else "/", " on the server, and include this file in the server block of the site."),
    unlist(lapply(blocks, `[[`, "lines"))
  )
  out_file <- file.path(nginx_dir, "saros_access.conf")
  dir.create(nginx_dir, recursive = TRUE, showWarnings = FALSE)
  write_lf_lines(conf, out_file)
  # The paths of the files written, which setup_access_restrictions()
  # returns (GH #387).
  c(vapply(blocks, `[[`, character(1), "file"), out_file)
}

# Helper: Write lines as UTF-8 with a line feed after each, on any platform.
write_lf_lines <- function(lines, file) {
  con <- file(file, open = "wb")
  on.exit(close(con))
  writeLines(enc2utf8(lines), con, sep = "\n", useBytes = TRUE)
}
