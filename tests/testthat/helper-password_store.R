# A password store in memory, holding the users given as `username = password`,
# for tests that need users but not KeePassXC or keyring. What a call adds can
# be read back with `memory_users()`.
memory_store <- function(...) {
  users <- c(...)
  if (is.null(users)) users <- character()
  saros.base:::password_store_memory(usernames = names(users), passwords = unname(users))
}

# The same, ready to pass as `session` to the internal writers.
memory_session <- function(...) {
  saros.base:::password_session(memory_store(...))
}

memory_users <- function(x) {
  if (is.environment(x)) x <- x$store
  x$env$table
}
