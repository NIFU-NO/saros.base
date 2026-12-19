#' Create Data Frame Containing Email Drafts with User Credentials
#'
#' @param email_data_frame Data.frame/tibble with (at least) emails and usernames
#' @param email_col String, name of email column
#' @param username_col String, name of username column in email_data_frame
#' @param password_store The encrypted store that holds the usernames and
#'   passwords, made with [password_store_keepassxc()] or
#'   [password_store_keyring()], as for [setup_access_restrictions()].
#' @param ignore_missing_emails Flag, defaults to FALSE. Whether usernames existing in the password store but not email file will result in warnings.
#' @param email_body,email_subject String, subject line and email body respectively. Supports glue syntax referring to columns found in the email data frame, and to `password`.
#' @param ... Dynamic dots forwarded to quarto::quarto_render
#' @param local_main_password_path Removed in saros.base 2.x, which no longer
#'   reads the passwords from a plain-text file. A call that gives it stops,
#'   and says how to copy the users of the file into a `password_store` and
#'   how to install the 1.x line instead.
#' @return Data.frame
#' @export
create_email_credentials <-
  function(email_data_frame,
           email_col = "email",
           username_col = "username",
           password_store,
           ignore_missing_emails = FALSE,
           email_body = "Login credentials are \nUsername: {username},\nPassword: {password}",
           email_subject = "User credentials for website example.net.",
           ...,
           local_main_password_path = NULL) {
    # A call written for 1.x gives the plain-text file, or relies on its
    # default, and so gives no store. Either stops here, before anything else.
    if (!is.null(local_main_password_path)) {
      stop_plain_password_file("create_email_credentials", file = local_main_password_path)
    }
    if (missing(password_store)) {
      stop_plain_password_file("create_email_credentials")
    }
    check_password_store(password_store, fn = "create_email_credentials")
    if (!username_col %in% names(email_data_frame)) cli::cli_abort("Cannot find {.var {username_col}} in email_data_frame")
    if (!email_col %in% names(email_data_frame)) cli::cli_abort("Cannot find {.var {email_col}} in email_data_frame")
    credentials <- password_table(password_session(password_store))

    colnames(credentials) <- c(username_col, "password")
    emails <- vctrs::vec_slice(
      email_data_frame,
      !is.na(email_data_frame[[username_col]]) &
        !is.na(email_data_frame[[email_col]])
    )

    in_email_not_in_cred <- setdiff(emails[[username_col]], credentials[[username_col]])
    if (length(in_email_not_in_cred) > 0) {
      cli::cli_warn("Usernames in emails data set not found in {format(password_store)}: {in_email_not_in_cred}")
    }

    # The direction `ignore_missing_emails` documents: accounts that exist in
    # the password store but have no email address here. They silently receive
    # no credentials, which is the failure this warning exists to surface.
    if (isFALSE(ignore_missing_emails)) {
      in_cred_not_in_email <- setdiff(credentials[[username_col]], emails[[username_col]])
      if (length(in_cred_not_in_email) > 0) {
        cli::cli_warn(c(
          "Usernames in {format(password_store)} with no email in {.arg email_data_frame}: {in_cred_not_in_email}",
          i = "These users will not receive credentials. Set {.code ignore_missing_emails = TRUE} to silence this."
        ))
      }
    }


    out <- dplyr::inner_join(emails, credentials, by = username_col, relationship = "many-to-one")

    body <- as.character(glue::glue_data(.x = out, email_body))
    if (length(body) == 1) body <- rep(body, length = nrow(out))
    subject <- as.character(glue::glue_data(.x = out, email_subject))
    if (length(subject) == 1) subject <- rep(subject, length = nrow(out))

    data.frame(
      body = body,
      to = out[[email_col]],
      subject = subject
    )
  }
