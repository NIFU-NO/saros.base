refer_main_password_file <- function(x = ".main_htpasswd_private",
                                     usernames = "admin",
                                     ...,
                                     log_rounds = 12,
                                     append_users = FALSE,
                                     password_input = c("prompt", "8", "10", "12", "16")) {
  password_input <- rlang::arg_match(password_input, multiple = FALSE)
  # Read in x, split it into usernames and plaintext passwords, encrypt the passwords, return a table
  if (!file.exists(x)) {
    cli::cli_abort(c(
      x = "Cannot find {.file {x}}.",
      i = "Check that the file has been made available to you"
    ))
  }
  master_table <- read_main_password_file(file = x)

  # Vectorized lookup: find indices of usernames in master_table
  indices <- match(usernames, master_table$username)

  # Get passwords for matched users (NA for unmatched)
  passwords <- master_table$password[indices]

  # A user who is in the file without a password cannot be given a new one:
  # it would not be added to the file, since the user is there already, so
  # nobody would know it. Checked for all users before any is added.
  empty <- !is.na(indices) & (is.na(passwords) | !nzchar(passwords))
  if (any(empty)) {
    cli::cli_abort(c(
      "{.val {unique(usernames[empty])}} {?has/have} an empty password in {.file {x}}.",
      "i" = "Write a password after the {.code :} on the line of each."
    ))
  }

  # Process each user
  out <-
    lapply(seq_along(usernames), FUN = function(i) {
      user <- usernames[i]
      passwd <- passwords[i]

      # Check for duplicates (shouldn't happen with match, but keep for safety)
      if (sum(master_table$username == user, na.rm = TRUE) > 1) {
        cli::cli_abort("Multiple entries found for username {user}.")
      }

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

        append_main_password_file(
          x = x,
          usernames = user,
          plaintext_passwords = passwd
        )
      }
      passwd <- bcrypt::hashpw(password = passwd, salt = bcrypt::gensalt(log_rounds = log_rounds))
      rlang::set_names(x = passwd, nm = user)
    })
  unlist(out)
}
