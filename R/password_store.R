#' Encrypted stores for the passwords of a restricted site
#'
#' [setup_access_restrictions()] and [create_email_credentials()] read the
#' usernames and passwords of a site from an encrypted store, and
#' [setup_access_restrictions()] adds new users to it. These functions say
#' which store, and where. Nothing is read when the store is made: the store
#' is opened when one of the functions needs it, once per call.
#'
#' @section KeePassXC:
#' `password_store_keepassxc()` keeps the passwords in a KeePass database
#' (`.kdbx`), which KeePass and KeePassXC can open, so that the passwords can
#' be looked up there too. The database is read and written with
#' `keepassxc-cli`, the command-line tool that comes with KeePassXC
#' (<https://keepassxc.org>), and the processx package. The password of the
#' database is asked for once per call, and is passed to `keepassxc-cli`
#' through a pipe, not through a file.
#'
#' Each user is an entry whose username is the username of the site and whose
#' password is the password of the site. Only the entries directly in `group`
#' count, so the database can hold other entries elsewhere, and entries in the
#' recycle bin are left out. A new user is added to `group` as an entry with
#' the username as its title. Create the database, and the group, in KeePassXC
#' first.
#'
#' @section keyring:
#' `password_store_keyring()` keeps the passwords with the keyring package:
#' in the credential store of the operating system (Windows Credential
#' Manager, macOS Keychain, Secret Service on Linux), or in an encrypted file
#' of the keyring package. Each user is a key of `service`. The credential
#' store of the operating system belongs to one user on one computer; to share
#' the passwords with others, use the file backend of keyring, or KeePassXC.
#' The environment-variable backend of keyring cannot list its keys, and so
#' cannot be used.
#'
#' @param path String. Path to the KeePass database (`.kdbx`).
#' @param key_file String, or `NULL` (default). Path to the key file of the
#'   database, for a database that has one.
#' @param group String, or `NULL` (default). The group of the database that
#'   holds the users, such as `"saros"` or `"Sites/2026"`. `NULL` means the
#'   top of the database.
#' @param cli String, or `NULL` (default). Path to `keepassxc-cli`. `NULL`
#'   looks for it on the `PATH` and where KeePassXC installs it on Windows and
#'   macOS.
#' @param service String. The service of the keys, which keeps the users of a
#'   site apart from other keys. Defaults to `"saros.base"`; use one service
#'   per site to keep several sites apart.
#' @param keyring String, or `NULL` (default). The named keyring that holds
#'   the keys. `NULL` means the default keyring of the backend.
#' @param backend A keyring backend, such as `keyring::backend_file$new()`, or
#'   `NULL` (default), which means `keyring::default_backend()`.
#'
#' @return A password store, to pass as `password_store`.
#' @seealso [copy_passwords_to_store()] to copy the users of a plain-text
#'   password file into a store.
#' @examples
#' \dontrun{
#' store <- password_store_keepassxc("site_users.kdbx", group = "saros")
#' setup_access_restrictions(
#'   local_basepath = "_site",
#'   password_store = store,
#'   password_input = "12",
#'   type = "netlify"
#' )
#'
#' store <- password_store_keyring(service = "saros.base: my site")
#' }
#' @export
password_store_keepassxc <- function(path,
                                     key_file = NULL,
                                     group = NULL,
                                     cli = NULL) {
  check_store_string(path, "path")
  check_store_string(key_file, "key_file", null_ok = TRUE)
  check_store_string(group, "group", null_ok = TRUE)
  check_store_string(cli, "cli", null_ok = TRUE)
  if (!is.null(group)) group <- gsub("^/+|/+$", "", group)
  structure(
    list(path = path, key_file = key_file, group = group, cli = cli),
    class = c("saros_password_store_keepassxc", "saros_password_store")
  )
}

#' @rdname password_store_keepassxc
#' @export
password_store_keyring <- function(service = "saros.base",
                                   keyring = NULL,
                                   backend = NULL) {
  check_store_string(service, "service")
  check_store_string(keyring, "keyring", null_ok = TRUE)
  structure(
    list(service = service, keyring = keyring, backend = backend),
    class = c("saros_password_store_keyring", "saros_password_store")
  )
}

#' @exportS3Method
format.saros_password_store <- function(x, ...) {
  "a password store"
}

#' @exportS3Method
format.saros_password_store_keepassxc <- function(x, ...) {
  where <- if (is.null(x$group)) "" else paste0(", group ", x$group)
  paste0("the KeePass database ", x$path, where)
}

#' @exportS3Method
format.saros_password_store_keyring <- function(x, ...) {
  where <- if (is.null(x$keyring)) "" else paste0(" in the keyring ", x$keyring)
  paste0("the keyring service ", x$service, where)
}

#' @exportS3Method
print.saros_password_store <- function(x, ...) {
  cat("<password store: ", format(x), ">\n", sep = "")
  invisible(x)
}

check_store_string <- function(x, arg, null_ok = FALSE, call = rlang::caller_env()) {
  if (is.null(x) && null_ok) {
    return(invisible())
  }
  if (!rlang::is_string(x) || !nzchar(x)) {
    cli::cli_abort("{.arg {arg}} must be a single non-empty string{if (null_ok) ' or NULL'}, not {.obj_type_friendly {x}}.",
      call = call
    )
  }
  invisible()
}

# A password store kept in memory, for the tests. It holds its users in an
# environment, so that what a call adds can be read back.
password_store_memory <- function(usernames = character(), passwords = character()) {
  env <- new.env(parent = emptyenv())
  env$table <- data.frame(
    username = as.character(usernames),
    password = as.character(passwords),
    stringsAsFactors = FALSE
  )
  structure(list(env = env), class = c("saros_password_store_memory", "saros_password_store"))
}

# The message for a call that still names a plain-text password file, or that
# names no store, as every call written for 1.x does.
stop_plain_password_file <- function(fn, file = NULL, call = rlang::caller_env()) {
  cli::cli_abort(c(
    if (is.null(file)) {
      "{.arg password_store} is missing: {.fn {fn}} no longer reads the passwords from a plain-text file."
    } else {
      "{.fn {fn}} no longer reads the passwords from a plain-text file such as {.file {file}}."
    },
    "i" = "Since saros.base 2.x the passwords are kept in an encrypted store. Pass one as {.arg password_store}, made with {.fn password_store_keepassxc} or {.fn password_store_keyring}.",
    "i" = "{.fn copy_passwords_to_store} copies the users of a plain-text password file into such a store.",
    "i" = "To keep using a plain-text file, install the 1.x line of saros.base: {.code pak::pak(\"NIFU-NO/saros.base@v1\")}."
  ), call = call)
}

check_password_store <- function(password_store, fn, call = rlang::caller_env()) {
  if (is.character(password_store)) {
    stop_plain_password_file(fn = fn, file = password_store[1], call = call)
  }
  if (!inherits(password_store, "saros_password_store")) {
    cli::cli_abort(
      "{.arg password_store} must be a password store made with {.fn password_store_keepassxc} or {.fn password_store_keyring}, not {.obj_type_friendly {password_store}}.",
      call = call
    )
  }
  invisible(password_store)
}

# A store in use during one call: an environment that keeps the users of the
# store once read, and what the store needs to add more, such as the password
# of a KeePass database. Nothing is read until `password_table()` is first
# called, so a call that stops before it needs a password asks for none.
password_session <- function(store) {
  session <- new.env(parent = emptyenv())
  session$store <- store
  session
}

# The users of the store, as a data frame with the columns `username` and
# `password`. Read once per session.
password_table <- function(session) {
  if (is.null(session$table)) {
    table <- read_password_store(session$store, session)
    dup <- unique(table$username[duplicated(table$username)])
    if (length(dup) > 0) {
      cli::cli_abort(c(
        "There is more than one entry for {.val {dup}} in {format(session$store)}.",
        "i" = "Keep one entry for each user."
      ))
    }
    session$table <- table
  }
  session$table
}

# Add users to the store, and to the table of the session. A user who is in
# the store already is never written over.
add_to_password_store <- function(session, usernames, passwords) {
  there <- usernames[usernames %in% password_table(session)$username]
  if (length(there) > 0) {
    cli::cli_abort("{.val {there}} {?is/are} in {format(session$store)} already.", .internal = TRUE)
  }
  for (i in seq_along(usernames)) {
    write_password_store(session$store, session, usernames[i], passwords[i])
    session$table <- rbind(
      session$table,
      data.frame(username = usernames[i], password = passwords[i], stringsAsFactors = FALSE)
    )
  }
  invisible(session)
}

read_password_store <- function(store, session) UseMethod("read_password_store")
write_password_store <- function(store, session, username, password) UseMethod("write_password_store")

#' @exportS3Method
read_password_store.saros_password_store_memory <- function(store, session) {
  store$env$table
}

#' @exportS3Method
write_password_store.saros_password_store_memory <- function(store, session, username, password) {
  store$env$table <- rbind(
    store$env$table,
    data.frame(username = username, password = password, stringsAsFactors = FALSE)
  )
}

# Asks for a password without showing it. A function of its own, so that the
# tests can answer it.
ask_secret <- function(prompt) {
  askpass::askpass(prompt)
}

## KeePassXC -----------------------------------------------------------------

keepassxc_cli <- function(cli = NULL) {
  if (!is.null(cli)) {
    if (!file.exists(cli)) {
      cli::cli_abort("Cannot find {.file {cli}}, given as {.arg cli}.")
    }
    return(cli)
  }
  found <- Sys.which("keepassxc-cli")
  candidates <- c(
    if (nzchar(found)) found,
    if (.Platform$OS.type == "windows") {
      file.path(c(Sys.getenv("ProgramFiles"), Sys.getenv("ProgramW6432"), Sys.getenv("LOCALAPPDATA")),
        c("KeePassXC", "KeePassXC", file.path("Programs", "KeePassXC")),
        "keepassxc-cli.exe"
      )
    },
    if (Sys.info()[["sysname"]] == "Darwin") "/Applications/KeePassXC.app/Contents/MacOS/keepassxc-cli"
  )
  candidates <- candidates[nzchar(candidates) & file.exists(candidates)]
  if (length(candidates) == 0) {
    cli::cli_abort(c(
      "Cannot find {.code keepassxc-cli}, the command-line tool of KeePassXC.",
      "i" = "Install KeePassXC from {.url https://keepassxc.org}, or give the path to {.code keepassxc-cli} as {.arg cli} in {.fn password_store_keepassxc}."
    ))
  }
  unname(candidates[1])
}

# Runs keepassxc-cli with `input` on its standard input, one line each, and
# returns its exit status and output. The input goes through a pipe, so that
# the password of the database is never written to a file, as
# `system2(input = )` would.
run_keepassxc <- function(cli, args, input) {
  p <- processx::process$new(
    command = cli, args = args,
    stdin = "|", stdout = "|", stderr = "|",
    encoding = "UTF-8", windows_hide_window = TRUE
  )
  p$write_input(enc2utf8(paste0(paste(input, collapse = "\n"), "\n")))
  close(p$get_input_connection())
  out <- p$read_all_output()
  err <- p$read_all_error()
  p$wait()
  list(status = p$get_exit_status(), stdout = out, stderr = trimws(err))
}

keepassxc_key_args <- function(store) {
  if (is.null(store$key_file)) character() else c("--key-file", store$key_file)
}

# What keepassxc-cli said when it failed, for the message of the caller.
keepassxc_said <- function(res) {
  if (nzchar(res$stderr)) {
    cli::format_inline("{.code keepassxc-cli} said: {res$stderr}")
  } else {
    cli::format_inline("{.code keepassxc-cli} stopped with status {res$status}.")
  }
}

#' @exportS3Method
read_password_store.saros_password_store_keepassxc <- function(store, session) {
  rlang::check_installed("processx", reason = "to read a KeePass database with keepassxc-cli.")
  session$cli <- keepassxc_cli(store$cli)
  if (!file.exists(store$path)) {
    cli::cli_abort(c(
      "Cannot find the KeePass database {.file {store$path}}.",
      "i" = "Create it in KeePassXC first."
    ))
  }
  if (!is.null(store$key_file) && !file.exists(store$key_file)) {
    cli::cli_abort("Cannot find the key file {.file {store$key_file}}.")
  }
  password <- ask_secret(paste0("Password of the KeePass database ", basename(store$path), ": "))
  if (is.null(password)) {
    cli::cli_abort("No password was given for {.file {store$path}}.")
  }
  session$password <- password

  res <- run_keepassxc(
    session$cli,
    c("export", "--quiet", keepassxc_key_args(store), "--format", "csv", store$path),
    input = password
  )
  if (res$status != 0) {
    # With --quiet, keepassxc-cli says nothing when the password is wrong.
    said <- keepassxc_said(res)
    hint <- if (is.null(store$key_file)) {
      "Check the password, and whether the database needs a key file ({.arg key_file})."
    } else {
      "Check the password and the key file."
    }
    cli::cli_abort(c(
      "Could not open {.file {store$path}}.",
      "x" = "{said}",
      "i" = if (!nzchar(res$stderr)) hint
    ))
  }
  parse_keepassxc_csv(res$stdout, group = store$group)
}

# The users in the CSV export of keepassxc-cli: the entries directly in
# `group` that have a username. The export names a group by its path, which
# starts with the name of the top group of the database ("Root", or the name
# in the language of KeePassXC), so that part is left out before comparing.
parse_keepassxc_csv <- function(text, group = NULL) {
  empty <- data.frame(username = character(), password = character(), stringsAsFactors = FALSE)
  if (!nzchar(trimws(text))) {
    return(empty)
  }
  entries <- utils::read.csv(
    text = text, colClasses = "character", check.names = FALSE,
    na.strings = character(), encoding = "UTF-8"
  )
  if (!all(c("Group", "Username", "Password") %in% names(entries))) {
    cli::cli_abort("The export of {.code keepassxc-cli} has no {.field Group}, {.field Username} and {.field Password} columns.")
  }
  path <- sub("^/", "", sub("^[^/]*", "", entries$Group))
  keep <- path == (if (is.null(group)) "" else group) & nzchar(entries$Username)
  if (!any(keep)) {
    return(empty)
  }
  data.frame(
    username = entries$Username[keep],
    password = entries$Password[keep],
    stringsAsFactors = FALSE
  )
}

#' @exportS3Method
write_password_store.saros_password_store_keepassxc <- function(store, session, username, password) {
  if (grepl("/", username, fixed = TRUE)) {
    cli::cli_abort("Cannot add {.val {username}} to {format(store)}: KeePassXC reads a {.code /} in the name of an entry as a group.")
  }
  entry <- if (is.null(store$group)) username else paste0(store$group, "/", username)
  res <- run_keepassxc(
    session$cli,
    c(
      "add", "--quiet", keepassxc_key_args(store),
      "--username", username, "--password-prompt", store$path, entry
    ),
    input = c(session$password, password)
  )
  if (res$status != 0) {
    said <- keepassxc_said(res)
    where <- if (is.null(store$group)) "the top of the database" else paste0("the group ", store$group)
    cli::cli_abort(c(
      "Could not add {.val {username}} to {format(store)}.",
      "x" = "{said}",
      "i" = "Check that {where} exists and has no entry with the title {.val {username}}."
    ))
  }
}

## keyring -------------------------------------------------------------------

keyring_backend <- function(store) {
  rlang::check_installed("keyring", reason = "to keep the passwords with the keyring package.")
  backend <- store$backend
  if (is.null(backend)) backend <- keyring::default_backend(keyring = store$keyring)
  if (inherits(backend, "backend_env")) {
    cli::cli_abort(c(
      "The environment-variable backend of keyring cannot list its keys, so it cannot hold the passwords of a site.",
      "i" = "Use another backend, such as {.code keyring::backend_file$new()}."
    ))
  }
  backend
}

#' @exportS3Method
read_password_store.saros_password_store_keyring <- function(store, session) {
  backend <- keyring_backend(store)
  session$backend <- backend
  keys <- backend$list(service = store$service, keyring = store$keyring)
  usernames <- as.character(keys$username[keys$service == store$service])
  passwords <- vapply(usernames, FUN.VALUE = character(1), USE.NAMES = FALSE, FUN = function(.x) {
    backend$get(service = store$service, username = .x, keyring = store$keyring)
  })
  data.frame(username = usernames, password = passwords, stringsAsFactors = FALSE)
}

#' @exportS3Method
write_password_store.saros_password_store_keyring <- function(store, session, username, password) {
  session$backend$set_with_value(
    service = store$service, username = username,
    password = password, keyring = store$keyring
  )
}
