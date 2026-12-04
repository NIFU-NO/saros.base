# Passwords for `refer_main_password_file()`, drawn from the operating system's
# cryptographic random number generator through `openssl` (GH #284).
#
# Not `sample()`. R's own generator is the one `set.seed()` seeds, and analysis
# scripts routinely call that for reproducibility: every run of such a script
# would then generate the same passwords, and anyone who knew the seed and the
# order of the users could recreate them. Drawing from it also advances the
# session's random stream, so later random draws would depend on whether
# passwords happened to be generated first.

# Map random bytes to characters so that every character is equally likely.
#
# A byte has 256 values, which `length(chars)` rarely divides. With the 62
# characters used here, `byte %% 62` would give the first eight characters
# five byte values each and the rest four. Bytes at or above the largest
# multiple of `length(chars)` are therefore discarded instead of wrapped, which
# is why fewer characters can come back than bytes went in.
password_chars_from_bytes <- function(bytes, chars) {
  bytes <- as.integer(bytes)
  keep_below <- length(chars) * (256L %/% length(chars))
  chars[bytes[bytes < keep_below] %% length(chars) + 1L]
}

random_password <- function(n, chars = c(letters, LETTERS, 0:9)) {
  # Without this, `n = 0` returns "" and `n = 2.5` a password of two
  # characters, both silently. The only caller passes 8, 10, 12 or 16.
  if (!is.numeric(n) || length(n) != 1L || !is.finite(n) || n < 1 || n != round(n)) {
    cli::cli_abort("{.arg n} must be a single whole number of at least 1, not {.code {deparse1(n)}}.")
  }
  # Beyond 256 characters no byte is kept and the loop below would not end.
  if (length(chars) < 1L || length(chars) > 256L) {
    cli::cli_abort("{.arg chars} must hold between 1 and 256 characters, not {length(chars)}.")
  }
  out <- character()
  while (length(out) < n) {
    out <- c(out, password_chars_from_bytes(openssl::rand_bytes(n), chars = chars))
  }
  stringi::stri_c(out[seq_len(n)], collapse = "")
}
