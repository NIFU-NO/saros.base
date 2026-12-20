#' Copy the users of a plain-text password file into a password store
#'
#' saros.base 1.x kept the usernames and passwords of a site in a plain-text
#' file, one `username:password` per line. Since 2.x,
#' [setup_access_restrictions()] and [create_email_credentials()] read them
#' from an encrypted store instead. This copies the users of such a file into
#' a store, once, so that the site keeps its passwords.
#'
#' The file is read as 1.x read it: the first line is the header
#' `username:password`, each line is split at its first colon, so that a
#' password can hold any character, and empty lines and lines that start with
#' `#` are skipped. A user with an empty password, or a user on more than one
#' line, stops the function before anything is copied.
#'
#' A user who is in the store already is not copied: the store keeps the
#' password it has, and a warning names the users, and says which of them have
#' another password in the file.
#'
#' The file is left as it is. Delete it once you have checked that the store
#' holds every user, and remove it from any backups and shared folders: as
#' long as it exists, anyone who can read it can open every restricted page.
#'
#' @param file String. Path to the plain-text password file.
#' @param password_store The store to copy the users into, made with
#'   [password_store_keepassxc()] or [password_store_keyring()].
#'
#' @return The usernames that were copied, invisibly.
#' @seealso [password_store_keepassxc()] for the stores.
#' @examples
#' \dontrun{
#' store <- password_store_keepassxc("site_users.kdbx", group = "saros")
#' copy_passwords_to_store(".main_htpasswd_public", password_store = store)
#'
#' # Then, in place of local_main_password_path:
#' setup_access_restrictions(
#'   local_basepath = "_site",
#'   password_store = store,
#'   type = "apache"
#' )
#' }
#' @export
copy_passwords_to_store <- function(file, password_store) {
  check_store_string(file, "file")
  check_password_store(password_store, fn = "copy_passwords_to_store")

  users <- read_main_password_file(file = file)
  usernames <- as.character(users[[1]])
  passwords <- as.character(users[[2]])

  empty <- is.na(passwords) | !nzchar(passwords)
  if (any(empty)) {
    cli::cli_abort(c(
      "{.val {unique(usernames[empty])}} {?has/have} an empty password in {.file {file}}.",
      "i" = "Write a password after the {.code :} on the line of each, or delete the line. Nothing was copied."
    ))
  }
  dup <- unique(usernames[duplicated(usernames)])
  if (length(dup) > 0) {
    cli::cli_abort(c(
      "{.val {dup}} {?is/are} on more than one line of {.file {file}}.",
      "i" = "Keep one line for each user. Nothing was copied."
    ))
  }

  session <- password_session(password_store)
  stored <- password_table(session)
  there <- usernames %in% stored$username
  if (any(there)) {
    differ <- usernames[there][stored$password[match(usernames[there], stored$username)] != passwords[there]]
    cli::cli_warn(c(
      "{.val {usernames[there]}} {?is/are} in {format(password_store)} already, and {cli::qty(sum(there))}{?was/were} not copied.",
      "i" = if (length(differ) > 0) "{.val {differ}} {?has/have} another password in {.file {file}}; the store keeps its own."
    ))
  }

  new <- !there
  add_to_password_store(session, usernames = usernames[new], passwords = passwords[new])
  cli::cli_inform(c(
    "v" = "Copied {sum(new)} user{?s} into {format(password_store)}.",
    "i" = "Delete {.file {file}} once you have checked that the store holds every user."
  ))
  invisible(usernames[new])
}
