test_that("read_main_password_file fails with informative error on missing file", {
  expect_error(
    read_main_password_file("nonexistent_file.txt"),
    "does not exist"
  )
})

test_that("read_main_password_file fails with informative error on empty file", {
  tmp <- tempfile()
  file.create(tmp)
  expect_error(
    read_main_password_file(tmp),
    "is empty"
  )
  unlink(tmp)
})

test_that("read_main_password_file fails with informative error on bad format", {
  tmp <- tempfile()
  writeLines(c("not:enough", "onlyonecolumn"), tmp)
  expect_error(
    read_main_password_file(tmp),
    "incorrectly formatted"
  )
  unlink(tmp)
})

test_that("read_main_password_file works with correct format", {
  tmp <- tempfile()
  writeLines(c("username:password"), tmp)
  df <- read_main_password_file(tmp)
  expect_true(is.data.frame(df))
  expect_equal(ncol(df), 2)
  unlink(tmp)
})

# Passwords that the defaults of read.table() did not give back as written
# (#355): `#` began a comment, `:` split the line again, quotes quoted, `NA`
# was missing, and a column of digits alone became numbers.
tricky_passwords <- c(
  a = "ab#cd", b = "ab:cd", c = "ab'cd", d = "ab\"cd", e = "NA",
  f = " pw ", g = "0012", h = paste0("bl", intToUtf8(0xE5), "b", intToUtf8(0xE6), "r")
)

local_main_file <- function(passwords, envir = parent.frame()) {
  file <- withr::local_tempfile(.local_envir = envir)
  writeLines(enc2utf8(c("username:password", paste0(names(passwords), ":", passwords))), file, useBytes = TRUE)
  file
}

test_that("read_main_password_file gives back every password as written (#355)", {
  df <- read_main_password_file(local_main_file(tricky_passwords))
  expect_identical(names(df), c("username", "password"))
  expect_identical(df$username, names(tricky_passwords))
  expect_identical(df$password, unname(tricky_passwords))

  # A file whose passwords all have digits only keeps them as text.
  df <- read_main_password_file(local_main_file(c(a = "1234", b = "0012")))
  expect_identical(df$password, c("1234", "0012"))
})

test_that("read_main_password_file skips what it skipped before", {
  file <- withr::local_tempfile()
  bom <- as.raw(c(0xEF, 0xBB, 0xBF))
  writeBin(c(bom, charToRaw("username:password\r\n\r\n# staff\r\na:pw\r\n\r\nb:qq")), file)
  df <- read_main_password_file(file)
  expect_identical(df, data.frame(username = c("a", "b"), password = c("pw", "qq")))

  # The first line names the columns, as before.
  writeLines(c("user:pass", "a:pw"), file)
  expect_identical(names(read_main_password_file(file)), c("user", "pass"))
})

test_that("read_main_password_file names the lines that have no colon", {
  file <- withr::local_tempfile()
  writeLines(c("username:password", "a:pw", "nocolon", "# note", "b"), file)
  expect_error(read_main_password_file(file), "Lines 3 and 5 have no")
  writeLines(c("# only a note", ""), file)
  expect_error(read_main_password_file(file), "no .*header line")
})

test_that("refer_password_store hashes each password as written (#355)", {
  session <- memory_session(tricky_passwords)
  hashes <- refer_password_store(
    session, usernames = names(tricky_passwords), log_rounds = 4,
    append_users = FALSE, password_input = "8"
  )
  for (user in names(tricky_passwords)) {
    expect_true(bcrypt::checkpw(tricky_passwords[[user]], hashes[[user]]), label = user)
  }
  # Positive control: the hash does not take just any password.
  expect_false(bcrypt::checkpw("ab", hashes[["a"]]))
})

test_that("adding a user leaves the other users of the store as they were (#355)", {
  store <- memory_store(tricky_passwords)
  before <- memory_users(store)
  hashes <- refer_password_store(
    password_session(store), usernames = c("a", "new"), log_rounds = 4,
    append_users = TRUE, password_input = "8"
  )
  after <- memory_users(store)
  expect_identical(after[seq_len(nrow(before)), ], before)
  expect_identical(nrow(after), nrow(before) + 1L)
  expect_identical(after$username[nrow(after)], "new")
  expect_match(after$password[nrow(after)], "^[[:alnum:]]{8}$")
  expect_true(bcrypt::checkpw(after$password[nrow(after)], hashes[["new"]]))
})

test_that("a user with an empty password stops, and the store is left alone", {
  store <- memory_store(a = "", b = "xy")
  before <- memory_users(store)
  for (append_users in c(TRUE, FALSE)) {
    # `new` comes first, so that it would be added before the stop on `a`.
    expect_error(
      refer_password_store(
        password_session(store), usernames = c("new", "b", "a"), log_rounds = 4,
        append_users = append_users, password_input = "8"
      ),
      "has an empty password"
    )
    expect_identical(memory_users(store), before)
  }
})

test_that("a password file is read as UTF-8 in a locale that is not UTF-8 (#355)", {
  # The file is UTF-8, so it has to be read as UTF-8, or a password with
  # non-ASCII letters changes on its way into the store. A locale that can
  # hold the letter (Latin-1, CP1252) and one that cannot (C) fail in
  # different places, so each one that can be set is tried.
  old <- Sys.getlocale("LC_CTYPE")
  withr::defer(Sys.setlocale("LC_CTYPE", old))
  candidates <- c("C", "English_United States.1252", "en_US.ISO8859-1", "en_US.ISO-8859-1")
  password <- tricky_passwords[["h"]]
  tried <- character()
  for (loc in candidates) {
    if (!nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", loc))) ||
      isTRUE(l10n_info()[["UTF-8"]])) {
      next
    }
    tried <- c(tried, loc)
    file <- local_main_file(c(h = password))
    expect_identical(read_main_password_file(file)$password, password, info = loc)

    store <- memory_store()
    suppressMessages(copy_passwords_to_store(file, password_store = store))
    expect_identical(
      charToRaw(enc2utf8(memory_users(store)$password)),
      charToRaw(enc2utf8(password)),
      info = loc
    )
  }
  Sys.setlocale("LC_CTYPE", old)
  skip_if(length(tried) == 0, "No locale that is not UTF-8 could be set.")
})

test_that("write_htpasswd_file writes what write.table wrote, for ASCII text", {
  credentials <- data.frame(username = c("a", "b"), password = c("x:y", "NA"))
  old_file <- withr::local_tempfile()
  new_file <- withr::local_tempfile()
  utils::write.table(
    x = credentials, file = old_file, quote = FALSE, sep = ":",
    col.names = FALSE, row.names = FALSE, fileEncoding = "UTF-8"
  )
  write_htpasswd_file(credentials, new_file)
  expect_identical(readBin(new_file, "raw", 1000), readBin(old_file, "raw", 1000))
  expect_gt(length(readBin(new_file, "raw", 1000)), 5)
  # No rows: an empty file.
  file <- withr::local_tempfile()
  write_htpasswd_file(credentials[0, ], file)
  expect_identical(file.size(file), 0)
})
