#' Setup files needed for basic password-based access restriction for website
#'
#' Create a _headers file for 'Netlify' publishing, a set of .htaccess and .htpasswd files (FTP)
#'  placed in the specific subfolders, a configuration and password files
#'  for 'nginx', or a web.config in each restricted folder for 'IIS'.
#'
#' @param remote_basepath String. Folder where site will be located if using FTP-server. Needed for .htaccess-files.
#' @param local_basepath String. Local folder for website, typically "_site".
#' @param rel_path_base_to_parent_of_user_restricted_folder String, relative path
#'        from basepath to the folder where the restricted folders are located. (E.g. the "mesos"-folder)
#' @param warn Removed in saros.base 2.x. It never had an effect: a folder in
#'        `rel_path_base_to_parent_of_user_restricted_folder` that does not
#'        exist stops the function. A call that gives it stops, and says so.
#' @param password_store The encrypted store that holds the usernames and
#'        passwords, made with [password_store_keepassxc()] or
#'        [password_store_keyring()]. It is read once per call, when the first
#'        password is needed, and new users are added to it (see
#'        `append_users`). A user with an empty password stops the function.
#'        [copy_passwords_to_store()] copies the users of a plain-text
#'        password file into a store. Not used with `type = "iis"`, where
#'        giving one stops the function.
#' @param local_main_password_path Removed in saros.base 2.x, which no longer
#'        reads the passwords from a plain-text file. A call that gives it
#'        stops, and says how to copy the users of the file into a
#'        `password_store` and how to install the 1.x line instead.
#' @param username_folder_matching_df Data frame. If NULL (default), will use
#'        folder names as usernames. Otherwise, a data frame with two columns:
#'        "folder" and "username", where "username" is a user who gets that
#'        folder. "folder" is the path of the folder from `local_basepath`,
#'        such as `"Reports/2022/Mesos/unit_a"`, or the name of the folder
#'        alone, such as `"unit_a"`. A name alone must fit only one of the
#'        restricted folders: where several parents have a folder of that
#'        name, the function stops, and the path tells them apart. A folder
#'        can have several rows, one for each user, and a user can have
#'        several folders. A missing or empty value stops the function. A row
#'        that fits none of the restricted folders is left out, with a warning
#'        that lists it. With `type = "iis"` the usernames are Windows or
#'        Active Directory accounts, such as `"DOMAIN\\user"`, and with `NULL`
#'        a folder gets only the `universal_usernames`: its name is not taken
#'        as an account.
#' @param universal_usernames Character vector. Usernames in `password_store`
#'        who have access to every restricted folder. A restricted folder that
#'        would have no user at all stops the function. With `type = "iis"`
#'        they are Windows or Active Directory accounts, and the default
#'        `"admin"` is not used: only the names that the call gives count.
#' @param log_rounds Integer, number of rounds in the bcrypt algorithm. The higher the
#'        more time consuming and harder to brute-force. Not used with
#'        `type = "iis"`.
#' @param append_users Boolean, if TRUE (default) will create new users and add them
#'        to `password_store`. See also password_input. Not used with
#'        `type = "iis"`.
#' @param password_input String, either "prompt" which asks the user for input.
#'        Alternatively, a number stored as string for a generated random password of
#'        said length: "8", "10", "12", "16". Generated passwords come from the
#'        operating system's cryptographic random number generator, so they do
#'        not depend on `set.seed()` and differ on every run. Not used with
#'        `type = "iis"`.
#' @param type String, the server of the site, which has to be given.
#'        "netlify" will create _headers file used for Netlify.
#'        "apache" will create .htaccess and .htpasswd files used for general FTP-servers.
#'        "nginx" will create `saros_access.conf` and a password file for each
#'        restricted folder in `nginx_dir`, outside the site (see the section
#'        on nginx below).
#'        "iis" will create a `web.config` in each restricted folder, which
#'        lets in the Windows or Active Directory accounts of the folder (see
#'        the section on IIS below). No password is generated or read.
#'        A call names one of them: a site is served by one server, and the
#'        files of another would be files of the site like any other. For a
#'        site that moves to another server, run the function again with that
#'        type, and delete the files of the old one. Any other value, more
#'        than one, or none, stops the function before anything is written.
#' @param create_main_htaccess Logical. If TRUE, creates a main .htaccess file in
#'        local_basepath with security headers (HSTS, X-Content-Type-Options, X-Frame-Options, etc.).
#'        Only applicable when type is "apache": with another type, `TRUE` stops
#'        the function before anything is written. Default is FALSE.
#' @param nginx_dir String, a local folder for the files of `type = "nginx"`,
#'        which it needs: `saros_access.conf`, and the password file of each
#'        restricted folder at its path from `local_basepath`, such as
#'        `Reports/2022/Mesos/unit_a.htpasswd`. It has to be outside
#'        `local_basepath`, as everything in the site is published with it.
#'        Given with another type, it stops the function.
#' @param nginx_server_dir String, the folder on the server where the files
#'        of `nginx_dir` are put. `saros_access.conf` reads the password files
#'        from there. Only used with `type = "nginx"`.
#'
#' @section nginx:
#'   nginx reads no file in the site, so `type = "nginx"` writes its files to
#'   `nginx_dir`, and the administrator of the server sets them up:
#'
#'   1. Copy the files of `nginx_dir` to `nginx_server_dir` on the server, such
#'      as `/etc/nginx/saros`, outside the root of the site and readable by
#'      nginx.
#'   2. Include the configuration in the `server` block of the site, with the
#'      line `include /etc/nginx/saros/saros_access.conf;`.
#'   3. Check the configuration with `nginx -t`, and reload nginx.
#'
#'   Each restricted folder gets a `location ^~` block with the path of the
#'   folder from the top of the site, such as
#'   `location ^~ "/Reports/2022/Mesos/unit_a/"`. So the site has to be served
#'   from the top of its server, and the `root` of the site set in the
#'   `server` block, which the blocks take over. The `^~` keeps nginx from
#'   going on to the regular-expression locations of the server, such as one
#'   for images, for an address in a restricted folder. A location of the
#'   server's own that nginx picks before it, an exact one (`location =`) or
#'   a longer prefix within a restricted folder, has to ask for the password
#'   itself. The password files
#'   hold bcrypt hashes, which nginx reads with the `crypt()` of the system;
#'   on Linux that reads them. The files are written with a line feed at the
#'   end of each line, as on the server.
#'
#' @section IIS:
#'   IIS reads no password file. Its URL Authorization lets in the Windows or
#'   Active Directory accounts that the `web.config` of a folder names, once
#'   the server has checked their password. So `type = "iis"` writes a
#'   `web.config` into each restricted folder, which lets in the accounts of
#'   the folder and no one else, and no password is generated or read. IIS
#'   does not serve a file named `web.config`. The administrator of the
#'   server sets up the site:
#'
#'   1. Add the role services URL Authorization, and Windows Authentication
#'      or Basic Authentication, to the Web Server (IIS) role.
#'   2. Turn on Windows Authentication for the site, or Basic Authentication
#'      over HTTPS only, as it sends the password as plain text. IIS locks
#'      these settings at the level of the server, so a `web.config` in the
#'      site cannot turn them on. Anonymous Authentication can stay on: the
#'      pages outside the restricted folders stay open, and in a restricted
#'      folder IIS asks for an account.
#'   3. Give the accounts read access to the files of the site in Windows. IIS
#'      reads a file as the account that logged on, so an account that the
#'      `web.config` lets in, but that cannot read the file, is still refused.
#'
#'   A `web.config` that saros.base wrote is written again on the next run. A
#'   restricted folder that holds a `web.config` of the site's own stops the
#'   function before anything is written, as that file may hold other
#'   settings for the folder.
#'
#' @details The pages in the restricted folders are also taken out of the site
#'   search, `search.json` in `local_basepath`, with a warning that says how
#'   many. [setup_mesos()] and [setup_mesos_structure()] leave the pages of the
#'   mesos groups out of the search from the start. This takes the jsonlite
#'   package. Without it, the function warns when the search lists such pages,
#'   and leaves the file as it is.
#'
#' @return Invisibly, a character vector with the paths of the files written
#'   for `type`: `_headers` for `"netlify"`; the `.htaccess` and `.htpasswd` of
#'   each restricted folder for `"apache"`, and the main `.htaccess` with
#'   `create_main_htaccess = TRUE`; the password file of each restricted folder
#'   and `saros_access.conf`, in `nginx_dir`, for `"nginx"`; the `web.config`
#'   of each restricted folder for `"iis"`.
#' @export
setup_access_restrictions <- function(remote_basepath = "/home/",
                                      local_basepath,
                                      rel_path_base_to_parent_of_user_restricted_folder = file.path("Reports", "2022", "Mesos"),
                                      warn = NULL,
                                      password_store,
                                      username_folder_matching_df = NULL,
                                      universal_usernames = c("admin"),
                                      log_rounds = 12,
                                      append_users = TRUE,
                                      password_input = "prompt",
                                      type,
                                      create_main_htaccess = FALSE,
                                      nginx_dir = NULL,
                                      nginx_server_dir = "/etc/nginx/saros",
                                      local_main_password_path = NULL) {
  # With type = "iis" the server checks the passwords of Windows accounts, and
  # no store is read (GH #374). Known here, before a store is asked for.
  iis <- !missing(type) && identical(type, "iis")
  # A call written for 1.x gives the plain-text file, or relies on its
  # default, and so gives no store. Either stops here, before anything else.
  if (!is.null(local_main_password_path)) {
    stop_plain_password_file("setup_access_restrictions", file = local_main_password_path)
  }
  if (iis) {
    if (!missing(password_store)) {
      cli::cli_abort(c(
        "{.code type = \"iis\"} uses no {.arg password_store}.",
        "i" = "IIS checks the passwords of the Windows or Active Directory accounts that each folder names, so no password is read or written. Leave {.arg password_store} out of the call."
      ))
    }
  } else {
    if (missing(password_store)) {
      stop_plain_password_file("setup_access_restrictions")
    }
    check_password_store(password_store, fn = "setup_access_restrictions")
  }
  # `warn` was never passed on, so a missing folder stopped whatever it said
  # (GH #368). It keeps its place among the arguments, so that a 1.x call
  # that gives it by position stops here too, rather than binding its value
  # to the next argument.
  if (!is.null(warn)) {
    cli::cli_abort(c(
      "{.arg warn} was removed in saros.base 2.x.",
      "i" = "It never had an effect: a folder in {.arg rel_path_base_to_parent_of_user_restricted_folder} that does not exist stops the function. Leave {.arg warn} out of the call.",
      "i" = "To stay on the 1.x line of saros.base instead, install it with {.code pak::pak(\"NIFU-NO/saros.base@v1\")}."
    ))
  }
  # `type` was not checked, so a value the function does not know wrote
  # neither output and said nothing (GH #371). It defaulted to both servers,
  # whose files then went into the same site; a site is served by one, which
  # serves the files of the other as files of the site (GH #375). So a call
  # names one. The count is checked before `arg_match()`, which takes a vector
  # equal to its choices as its first element.
  if (missing(type)) {
    cli::cli_abort(c(
      "{.arg type} must name the server of the site: {.val netlify}, {.val apache}, {.val nginx} or {.val iis}.",
      "i" = "In saros.base 1.x it defaulted to both, which put the files of both servers into the site. Since 2.x a call names one.",
      "i" = "To stay on the 1.x line of saros.base instead, install it with {.code pak::pak(\"NIFU-NO/saros.base@v1\")}."
    ))
  }
  if (length(type) != 1L) {
    cli::cli_abort(c(
      "{.arg type} must name one server: {.val netlify}, {.val apache}, {.val nginx} or {.val iis}, not {length(type)}.",
      "i" = "A site is served by one server, and the files of another would be files of the site like any other. For a site that moves, run the function again with the other type."
    ))
  }
  type <- rlang::arg_match(type, c("netlify", "apache", "nginx", "iis"))
  session <- if (!iis) password_session(password_store)

  remote_basepath <- sub("/+$", "", remote_basepath)

  validate_access_folder_paths(
    remote_basepath = remote_basepath,
    local_basepath = local_basepath,
    rel_path_base_to_parent_of_user_restricted_folder = rel_path_base_to_parent_of_user_restricted_folder
  )
  validate_nginx_dirs(
    type = type, local_basepath = local_basepath,
    nginx_dir = nginx_dir, nginx_server_dir = nginx_server_dir
  )
  # The main .htaccess is a file for Apache. With another type it was left
  # out, and nothing said so (GH #388).
  if (isTRUE(create_main_htaccess) && type != "apache") {
    cli::cli_abort(c(
      "{.code create_main_htaccess = TRUE} is only used with {.code type = \"apache\"}, not {.val {type}}.",
      "i" = "The main {.file .htaccess} is a file for Apache. Leave {.arg create_main_htaccess} out of the call, or give {.code type = \"apache\"}.",
      "i" = "saros.base 1.x left it out without a word. To stay on the 1.x line instead, install it with {.code pak::pak(\"NIFU-NO/saros.base@v1\")}."
    ))
  }

  if (!is.null(username_folder_matching_df) &&
    (!inherits(username_folder_matching_df, "data.frame") ||
      !all(c("folder", "username") %in% colnames(username_folder_matching_df)))) {
    cli::cli_abort("{.arg username_folder_matching_df} must be a data.frame with columns 'folder' and 'username', not {.obj_type_friendly {username_folder_matching_df}}.")
    ## Assume df has multiple usernames per folder, and multiple folders per username
  }

  # For the other types, the default "admin" and the name of a folder are
  # users of the store, whose passwords saros.base makes. With "iis" they
  # would name whatever Windows accounts are called so, which would get in.
  # So with "iis" only the names that the call gives count (GH #374).
  folder_users <- username_folder_matching_df
  if (iis) {
    if (missing(universal_usernames)) universal_usernames <- character(0)
    if (is.null(folder_users)) folder_users <- data.frame(folder = character(0), username = character(0))
  }

  # The writers leave out the rows of the mapping that fit no folder, so they
  # are reported here, once, before the writer of `type` runs (GH #211).
  folders <- restricted_folder_users(
    local_basepath = local_basepath,
    rel_path_base_to_parent_of_user_restricted_folder = rel_path_base_to_parent_of_user_restricted_folder,
    username_folder_matching_df = folder_users,
    universal_usernames = universal_usernames
  )
  warn_unmatched_folder_rows(attr(folders, "unmatched"))


  # The paths of the files written, returned at the end (GH #387). The value
  # of the writer of each type used to be dropped.
  if (type == "netlify") {
    out <- create__headers_file(
      remote_basepath = remote_basepath, # Not used in this function, included for consistency
      local_basepath = local_basepath,
      rel_path_base_to_parent_of_user_restricted_folder = rel_path_base_to_parent_of_user_restricted_folder,
      session = session,
      username_folder_matching_df = username_folder_matching_df,
      universal_usernames = universal_usernames,
      log_rounds = log_rounds,
      append_users = append_users,
      password_input = password_input
    )
  }
  if (type == "apache") {
    out <- create_htaccess(
      remote_basepath = remote_basepath, # Not used in this function, included for consistency
      local_basepath = local_basepath,
      rel_path_base_to_parent_of_user_restricted_folder = rel_path_base_to_parent_of_user_restricted_folder,
      session = session,
      username_folder_matching_df = username_folder_matching_df,
      universal_usernames = universal_usernames,
      log_rounds = log_rounds,
      append_users = append_users,
      password_input = password_input,
      create_main_htaccess = create_main_htaccess
    )
  }
  if (type == "nginx") {
    out <- create_nginx_files(
      local_basepath = local_basepath,
      rel_path_base_to_parent_of_user_restricted_folder = rel_path_base_to_parent_of_user_restricted_folder,
      session = session,
      username_folder_matching_df = username_folder_matching_df,
      universal_usernames = universal_usernames,
      log_rounds = log_rounds,
      append_users = append_users,
      password_input = password_input,
      nginx_dir = nginx_dir,
      nginx_server_dir = nginx_server_dir
    )
  }
  if (type == "iis") {
    out <- create_iis_files(local_basepath = local_basepath, folders = folders)
  }

  remove_restricted_pages_from_search(
    local_basepath = local_basepath,
    rel_path_base_to_parent_of_user_restricted_folder = rel_path_base_to_parent_of_user_restricted_folder
  )

  invisible(as.character(out))
}

# Helper: Is jsonlite installed? A function of its own, so that tests can say no.
has_jsonlite <- function() {
  requireNamespace("jsonlite", quietly = TRUE)
}

# Helper: Take the pages in the restricted folders out of the site search
#
# A Quarto website keeps the text of its pages for the search in `search.json`,
# at the top of the site. The restricted folders are the folders in each
# `rel_path_base_to_parent_of_user_restricted_folder`, so a page counts when its
# path has a folder after that one. Returns the number of entries taken out.
remove_restricted_pages_from_search <- function(local_basepath,
                                                rel_path_base_to_parent_of_user_restricted_folder) {
  file <- file.path(local_basepath, "search.json")
  if (!file.exists(file)) {
    return(invisible(0L))
  }
  # The parent folder as a path from the top of the site: `.` and `./` stand
  # for the top itself, and `./Mesos/./` for `Mesos`.
  parents <- unique(site_path(rel_path_base_to_parent_of_user_restricted_folder))
  in_restricted <- function(href) {
    path <- vapply(sub("#.*$", "", href), utils::URLdecode, character(1), USE.NAMES = FALSE)
    Reduce(`|`, lapply(parents, function(parent) {
      rest <- if (nzchar(parent)) substring(path, nchar(parent) + 2L) else path
      (!nzchar(parent) | startsWith(path, paste0(parent, "/"))) & grepl("/", rest, fixed = TRUE)
    }), FALSE)
  }

  if (!has_jsonlite()) {
    text <- paste(readLines(file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    hrefs <- stringi::stri_match_all_regex(text, '"href"\\s*:\\s*"([^"]*)"')[[1]][, 2]
    if (any(in_restricted(hrefs[!is.na(hrefs)]))) {
      cli::cli_warn(c(
        "The site search in {.file {file}} lists pages in the restricted folders.",
        "i" = "Install the jsonlite package to have them taken out, or run {.fn setup_mesos} again with {.code search = FALSE} and render the site again."
      ))
    }
    return(invisible(0L))
  }

  entries <- jsonlite::read_json(file, simplifyVector = FALSE)
  hrefs <- vapply(entries, FUN.VALUE = character(1), FUN = function(.x) {
    if (rlang::is_string(.x$href)) .x$href else ""
  })
  drop <- in_restricted(hrefs)
  if (any(drop)) {
    jsonlite::write_json(entries[!drop], file, auto_unbox = TRUE, null = "null", digits = NA, pretty = TRUE)
    cli::cli_warn(c(
      "Took {sum(drop)} entr{?y/ies} for pages in the restricted folders out of the site search in {.file {file}}.",
      "i" = "Run {.fn setup_mesos} again with {.code search = FALSE} before rendering, to leave them out from the start."
    ))
  }
  invisible(sum(drop))
}
