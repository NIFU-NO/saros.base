read_main_password_file <- function(file) {
  # Check if file exists
  if (!file.exists(file)) {
    cli::cli_abort("Password file '{.file {file}}' does not exist.")
  }
  # Check if file is readable and non-empty
  if (file.info(file)$size == 0) {
    cli::cli_abort("Password file '{.file {file}}' is empty.")
  }
  # Each line is `username:password`, and the first one names the two columns.
  # A line is split on its first `:` only, and both fields are kept as text,
  # so that a password can hold any character: `#`, `:`, quotes, `NA` and
  # digits alone are all part of it (#355). Empty lines, lines that start
  # with `#`, and a byte order mark at the start are skipped, as before. The
  # file is read as UTF-8, which is what saros.base writes since 1.3.8. Only
  # copy_passwords_to_store() reads such a file now.
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")
  if (length(lines) > 0 && startsWith(lines[1], intToUtf8(0xFEFF))) {
    lines[1] <- substring(lines[1], 2)
  }
  line_numbers <- seq_along(lines)
  keep <- !grepl("^(#|$)", lines)
  lines <- lines[keep]
  line_numbers <- line_numbers[keep]
  if (length(lines) == 0) {
    cli::cli_abort("Password file {.file {file}} is incorrectly formatted: it has no {.code username:password} header line.")
  }
  no_colon <- !grepl(":", lines, fixed = TRUE)
  if (any(no_colon)) {
    bad_lines <- as.character(line_numbers[no_colon])
    cli::cli_abort(c(
      "Password file {.file {file}} is incorrectly formatted: each line must be {.code username:password}.",
      "x" = "{cli::qty(length(bad_lines))}Line{?s} {bad_lines} {?has/have} no {.code :}."
    ))
  }
  colon <- regexpr(":", lines, fixed = TRUE)
  usernames <- substr(lines, 1, colon - 1)
  passwords <- substr(lines, colon + 1, nchar(lines))
  result <- data.frame(usernames[-1], passwords[-1], stringsAsFactors = FALSE)
  names(result) <- make.names(c(usernames[1], passwords[1]), unique = TRUE)
  result
}
