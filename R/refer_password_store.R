# The bcrypt hashes of the passwords of `usernames`, named by user, from the
# store of a `password_session()`. A user who is not in the store
# stops the function, or with `append_users = TRUE` gets a password, typed or
# generated, that is added to the store first. A user that a prompt was
# cancelled for is left out.
refer_password_store <- function(session,
                                 usernames = "admin",
                                 ...,
                                 log_rounds = 12,
                                 append_users = FALSE,
                                 password_input = c("prompt", "8", "10", "12", "16")) {
  password_input <- rlang::arg_match(password_input, multiple = FALSE)
  master_table <- password_table(session)

  # Vectorized lookup: find indices of usernames in master_table
  indices <- match(usernames, master_table$username)

  # Get passwords for matched users (NA for unmatched)
  passwords <- master_table$password[indices]

  # A user who is in the store without a password cannot be given a new one:
  # it would not be added to the store, since the user is there already, so
  # nobody would know it. Checked for all users before any is added.
  empty <- !is.na(indices) & (is.na(passwords) | !nzchar(passwords))
  if (any(empty)) {
    cli::cli_abort(c(
      "{.val {unique(usernames[empty])}} {?has/have} an empty password in {format(session$store)}.",
      "i" = "Give each of them a password in the store."
    ))
  }

  # Process each user
  out <-
    lapply(seq_along(usernames), FUN = function(i) {
      user <- usernames[i]
      passwd <- passwords[i]

      if (is.na(passwd) || !rlang::is_string(passwd) || nchar(passwd) == 0) {
        if (isFALSE(append_users)) cli::cli_abort("Unable to find password for username {user}.")
        if (password_input == "prompt") {
          passwd <- rstudioapi::askForPassword(prompt = stringi::stri_c("Enter password for new user: ", user))
          if (is.null(passwd)) {
            return(NULL)
          }
        } else {
          if (length(password_input) > 1 ||
            is.na(as.integer(password_input)) ||
            as.integer(password_input) < 1) {
            cli::cli_abort("Password input must be a positive integer stored as string.")
          }
          passwd <- random_password(n = as.integer(password_input))
        }

        add_to_password_store(session, usernames = user, passwords = passwd)
      }
      passwd <- bcrypt::hashpw(password = passwd, salt = bcrypt::gensalt(log_rounds = log_rounds))
      rlang::set_names(x = passwd, nm = user)
    })
  unlist(out)
}
