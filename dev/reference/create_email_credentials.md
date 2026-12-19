# Create Data Frame Containing Email Drafts with User Credentials

Create Data Frame Containing Email Drafts with User Credentials

## Usage

``` r
create_email_credentials(
  email_data_frame,
  email_col = "email",
  username_col = "username",
  password_store,
  ignore_missing_emails = FALSE,
  email_body = "Login credentials are \nUsername: {username},\nPassword: {password}",
  email_subject = "User credentials for website example.net.",
  ...,
  local_main_password_path = NULL
)
```

## Arguments

- email_data_frame:

  Data.frame/tibble with (at least) emails and usernames

- email_col:

  String, name of email column

- username_col:

  String, name of username column in email_data_frame

- password_store:

  The encrypted store that holds the usernames and passwords, made with
  [`password_store_keepassxc()`](https://nifu-no.github.io/saros.base/dev/reference/password_store_keepassxc.md)
  or
  [`password_store_keyring()`](https://nifu-no.github.io/saros.base/dev/reference/password_store_keepassxc.md),
  as for
  [`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md).

- ignore_missing_emails:

  Flag, defaults to FALSE. Whether usernames existing in the password
  store but not email file will result in warnings.

- email_body, email_subject:

  String, subject line and email body respectively. Supports glue syntax
  referring to columns found in the email data frame, and to `password`.

- ...:

  Dynamic dots forwarded to quarto::quarto_render

- local_main_password_path:

  Removed in saros.base 2.x, which no longer reads the passwords from a
  plain-text file. A call that gives it stops, and says how to copy the
  users of the file into a `password_store` and how to install the 1.x
  line instead.

## Value

Data.frame
