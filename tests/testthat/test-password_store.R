# The passwords of a site are kept in an encrypted store since 2.x (#283):
# KeePassXC or keyring. The plain-text file of 1.x stops with a message.

# The message of a condition on one line: cli wraps a long message at the
# width of the console, which can split the text a test looks for.
flat <- function(x) {
  if (inherits(x, "condition")) x <- conditionMessage(x)
  gsub("[[:space:]]+", " ", x)
}

expect_error_text <- function(object, text) {
  err <- testthat::expect_error(object)
  testthat::expect_match(flat(err), text, fixed = TRUE)
  invisible(err)
}

local_restricted_site <- function(folders = c("school_a", "school_b"), envir = parent.frame()) {
  root <- withr::local_tempdir(.local_envir = envir)
  site <- file.path(root, "_site")
  for (f in folders) dir.create(file.path(site, "Mesos", f), recursive = TRUE)
  site
}

restrict <- function(site, store, ..., type = "apache") {
  suppressMessages(saros.base::setup_access_restrictions(
    local_basepath = site,
    rel_path_base_to_parent_of_user_restricted_folder = "Mesos",
    password_store = store, universal_usernames = "admin",
    log_rounds = 4, password_input = "10", type = type, ...
  ))
}

files_in <- function(site) {
  sort(list.files(site, recursive = TRUE, all.files = TRUE))
}

## A call written for 1.x stops -----------------------------------------------

testthat::test_that("a plain-text password file stops setup_access_restrictions(), before anything is written", {
  site <- local_restricted_site()
  before <- files_in(site)
  for (call in list(
    # The argument of 1.x by name, with a store or without one.
    quote(saros.base::setup_access_restrictions(
      local_basepath = site, rel_path_base_to_parent_of_user_restricted_folder = "Mesos",
      local_main_password_path = ".main_htpasswd_public"
    )),
    quote(saros.base::setup_access_restrictions(
      local_basepath = site, rel_path_base_to_parent_of_user_restricted_folder = "Mesos",
      password_store = memory_store(admin = "a"),
      local_main_password_path = ".main_htpasswd_public"
    )),
    # The path where the store now goes, by position.
    quote(saros.base::setup_access_restrictions(
      "/home/", site, "Mesos", TRUE, ".main_htpasswd_public"
    ))
  )) {
    err <- testthat::expect_error(eval(call), class = "rlang_error")
    msg <- flat(err)
    testthat::expect_match(msg, "no longer reads the passwords from a plain-text file", fixed = TRUE)
    testthat::expect_match(msg, ".main_htpasswd_public", fixed = TRUE)
    testthat::expect_match(msg, "copy_passwords_to_store()", fixed = TRUE)
    testthat::expect_match(msg, "NIFU-NO/saros.base@v1", fixed = TRUE)
  }
  testthat::expect_identical(files_in(site), before)
})

testthat::test_that("a call with no store, as every call of 1.x without the file argument, stops", {
  site <- local_restricted_site()
  err <- testthat::expect_error(saros.base::setup_access_restrictions(
    local_basepath = site, rel_path_base_to_parent_of_user_restricted_folder = "Mesos"
  ))
  testthat::expect_match(flat(err), "`password_store` is missing", fixed = TRUE)
  testthat::expect_match(flat(err), "NIFU-NO/saros.base@v1", fixed = TRUE)
  # It stops before the paths are looked at: this one does not exist.
  err <- testthat::expect_error(saros.base::setup_access_restrictions(local_basepath = "no/such/site"))
  testthat::expect_match(flat(err), "`password_store` is missing", fixed = TRUE)
  testthat::expect_identical(files_in(site), character())
})

testthat::test_that("a plain-text password file or no store stops create_email_credentials()", {
  emails <- data.frame(username = "a", email = "a@example.net")
  for (call in list(
    quote(saros.base::create_email_credentials(emails, local_main_password_path = ".htpasswd_private")),
    quote(saros.base::create_email_credentials(emails, "email", "username", ".htpasswd_private")),
    quote(saros.base::create_email_credentials(emails))
  )) {
    err <- testthat::expect_error(eval(call))
    testthat::expect_match(flat(err), "plain-text file", fixed = TRUE)
    testthat::expect_match(flat(err), "NIFU-NO/saros.base@v1", fixed = TRUE)
  }
  # Positive control: with a store, the same data frame gives an email.
  out <- saros.base::create_email_credentials(emails, password_store = memory_store(a = "pw"))
  testthat::expect_identical(nrow(out), 1L)
  testthat::expect_match(out$body, "Password: pw", fixed = TRUE)
})

testthat::test_that("something that is not a store is refused", {
  site <- local_restricted_site()
  expect_error_text(restrict(site, list(path = "x")), "must be a password store")
  expect_error_text(saros.base::password_store_keepassxc(c("a", "b")), "single non-empty string")
  expect_error_text(saros.base::password_store_keyring(service = ""), "single non-empty string")
})

## The store is read once, when the first password is needed --------------------

testthat::test_that("the store is read once per call, for each type, and only when a password is needed", {
  reads <- 0L
  real <- saros.base:::read_password_store
  testthat::local_mocked_bindings(read_password_store = function(store, session) {
    reads <<- reads + 1L
    real(store, session)
  })
  # Two folders and three users, so a store read per folder or per user would
  # count more than one.
  for (type in c("netlify", "apache")) {
    reads <- 0L
    site <- local_restricted_site()
    restrict(site, memory_store(school_a = "a", school_b = "b", admin = "c"), type = type)
    testthat::expect_identical(reads, 1L, info = type)
    # Positive control: the type wrote its files.
    written <- if (type == "netlify") "_headers" else file.path("Mesos", "school_b", ".htpasswd")
    testthat::expect_true(file.exists(file.path(site, written)), info = type)
  }

  # A mapping that stops does so before the store is read, so a KeePass
  # database would not ask for its password first.
  reads <- 0L
  testthat::expect_error(restrict(
    site, memory_store(admin = "c"),
    username_folder_matching_df = data.frame(folder = "school_a", username = NA)
  ))
  testthat::expect_identical(reads, 0L)
})

testthat::test_that("new users are added to the store once, and their passwords match the hashes of both types", {
  # One call per type (#375): the first adds the users, and the second finds
  # them and adds no one.
  site <- local_restricted_site()
  store <- memory_store(admin = "c")
  restrict(site, store, type = "apache")
  users <- memory_users(store)
  restrict(site, store, type = "netlify")
  testthat::expect_identical(memory_users(store), users)
  testthat::expect_setequal(users$username, c("admin", "school_a", "school_b"))
  testthat::expect_true(all(grepl("^[[:alnum:]]{10}$", users$password[users$username != "admin"])))

  pw <- stats::setNames(users$password, users$username)
  htpasswd <- readLines(file.path(site, "Mesos", "school_a", ".htpasswd"))
  hash <- sub("^school_a:", "", grep("^school_a:", htpasswd, value = TRUE))
  testthat::expect_true(bcrypt::checkpw(pw[["school_a"]], hash))
  headers <- readLines(file.path(site, "_headers"))
  auth <- headers[which(headers == "Mesos/school_b/*") + 1]
  hash <- sub(" .*", "", sub(".*school_b:", "", auth))
  testthat::expect_true(bcrypt::checkpw(pw[["school_b"]], hash))

  # A second run finds them, and adds no one.
  restrict(site, store)
  testthat::expect_identical(memory_users(store), users)
})

testthat::test_that("a store with two entries for a user stops", {
  site <- local_restricted_site()
  store <- saros.base:::password_store_memory(c("admin", "school_a", "admin"), c("a", "b", "c"))
  expect_error_text(restrict(site, store), 'There is more than one entry for "admin"')
})

testthat::test_that("a user who is in the store already is never written over", {
  session <- memory_session(a = "1")
  expect_error_text(saros.base:::add_to_password_store(session, "a", "2"), "already")
  testthat::expect_identical(memory_users(session)$password, "1")
})

## copy_passwords_to_store() -----------------------------------------------------

local_password_file <- function(lines, envir = parent.frame()) {
  file <- withr::local_tempfile(.local_envir = envir)
  writeLines(enc2utf8(c("username:password", lines)), file, useBytes = TRUE)
  file
}

testthat::test_that("copy_passwords_to_store() copies every user as written, and leaves the file", {
  user <- intToUtf8(c(98, 108, 0xE5))
  lines <- c("a:ab#cd", "b:ab:cd", "c:0012", paste0(user, ":", user))
  file <- local_password_file(lines)
  store <- memory_store()
  testthat::expect_message(copied <- saros.base::copy_passwords_to_store(file, store), "Copied 4 users")
  testthat::expect_identical(copied, c("a", "b", "c", user))
  testthat::expect_identical(
    memory_users(store),
    data.frame(username = c("a", "b", "c", user), password = c("ab#cd", "ab:cd", "0012", user))
  )
  testthat::expect_identical(readLines(file, encoding = "UTF-8")[-1], enc2utf8(lines))
})

testthat::test_that("copy_passwords_to_store() keeps what the store has, and says so", {
  file <- local_password_file(c("a:new", "b:same", "c:pw"))
  store <- memory_store(a = "old", b = "same")
  w <- testthat::capture_warnings(
    testthat::expect_message(copied <- saros.base::copy_passwords_to_store(file, store), "Copied 1 user")
  )
  testthat::expect_match(flat(w)[1], "\"a\" and \"b\" are in a password store already, and were not copied", fixed = TRUE)
  testthat::expect_identical(copied, "c")
  testthat::expect_identical(memory_users(store)$password, c("old", "same", "pw"))

  # Only the one whose password differs is named for that.
  store <- memory_store(a = "old", b = "same")
  w <- testthat::capture_warnings(suppressMessages(saros.base::copy_passwords_to_store(file, store)))
  testthat::expect_match(flat(w), "\"a\" has another password", fixed = TRUE)
  testthat::expect_no_match(flat(w), "\"b\" has", fixed = TRUE)
})

testthat::test_that("copy_passwords_to_store() copies nothing from a file with an empty password or a repeated user", {
  store <- memory_store()
  expect_error_text(
    saros.base::copy_passwords_to_store(local_password_file(c("a:pw", "b:")), store),
    "\"b\" has an empty password"
  )
  expect_error_text(
    saros.base::copy_passwords_to_store(local_password_file(c("a:pw", "b:x", "a:pw2")), store),
    "\"a\" is on more than one line"
  )
  testthat::expect_identical(nrow(memory_users(store)), 0L)
  expect_error_text(saros.base::copy_passwords_to_store("a", "b"), "plain-text file")
})

## keyring -----------------------------------------------------------------------

local_file_keyring <- function(envir = parent.frame()) {
  testthat::skip_if_not_installed("keyring")
  dir <- withr::local_tempdir(.local_envir = envir)
  withr::local_options(keyring_file_dir = dir, .local_envir = envir)
  backend <- keyring::backend_file$new()
  backend$keyring_create("saros_test", password = "kr")
  backend
}

testthat::test_that("a keyring store holds the users of a site, as written", {
  backend <- local_file_keyring()
  store <- saros.base::password_store_keyring(service = "site_a", keyring = "saros_test", backend = backend)
  # Keys of another service are not users of this site.
  backend$set_with_value(service = "other", username = "x", password = "y", keyring = "saros_test")

  user <- intToUtf8(c(98, 108, 0xE5))
  file <- local_password_file(c("admin:ab#c:d", paste0(user, ":p", user)))
  suppressMessages(saros.base::copy_passwords_to_store(file, store))
  testthat::expect_identical(
    backend$get(service = "site_a", username = user, keyring = "saros_test"),
    paste0("p", user)
  )

  site <- local_restricted_site(c("school_a", user))
  restrict(site, store)
  table <- saros.base:::password_table(saros.base:::password_session(store))
  testthat::expect_setequal(table$username, c("admin", user, "school_a"))
  testthat::expect_identical(table$password[table$username == "admin"], "ab#c:d")
  pw <- table$password[table$username == "school_a"]
  testthat::expect_match(pw, "^[[:alnum:]]{10}$")
  hash <- sub("^school_a:", "", readLines(file.path(site, "Mesos", "school_a", ".htpasswd"))[1])
  testthat::expect_true(bcrypt::checkpw(pw, hash))

  emails <- data.frame(username = "school_a", email = "a@example.net")
  out <- saros.base::create_email_credentials(emails, password_store = store, ignore_missing_emails = TRUE)
  testthat::expect_match(out$body, paste0("Password: ", pw), fixed = TRUE)
})

testthat::test_that("the environment-variable backend of keyring is refused", {
  testthat::skip_if_not_installed("keyring")
  store <- saros.base::password_store_keyring(backend = keyring::backend_env$new())
  expect_error_text(
    saros.base:::password_table(saros.base:::password_session(store)),
    "cannot list its keys"
  )
})

## KeePassXC ---------------------------------------------------------------------

testthat::test_that("the users are read from the CSV export of keepassxc-cli", {
  csv <- paste(
    '"Group","Title","Username","Password","URL","Notes"',
    '"Root","a","a","p,1","",""',
    '"Root","note","","x","",""',
    '"Root/saros","b","b","p""2","",""',
    '"Root/saros/old","c","c","p3","",""',
    '"Root/Recycle Bin","d","d","p4","",""',
    sep = "\n"
  )
  top <- saros.base:::parse_keepassxc_csv(csv)
  testthat::expect_identical(top, data.frame(username = "a", password = "p,1"))
  testthat::expect_identical(
    saros.base:::parse_keepassxc_csv(csv, group = "saros"),
    data.frame(username = "b", password = "p\"2")
  )
  testthat::expect_identical(
    saros.base:::parse_keepassxc_csv(csv, group = "saros/old")$username, "c"
  )
  testthat::expect_identical(nrow(saros.base:::parse_keepassxc_csv(csv, group = "none")), 0L)
  testthat::expect_identical(nrow(saros.base:::parse_keepassxc_csv("")), 0L)
  # The name of the top group differs with the language of KeePassXC.
  testthat::expect_identical(
    saros.base:::parse_keepassxc_csv(sub("Root/saros", "Passord/saros", csv, fixed = TRUE), group = "saros")$username,
    "b"
  )
})

testthat::test_that("a store whose keepassxc-cli cannot be found says how to get it", {
  expect_error_text(
    saros.base:::keepassxc_cli(file.path(tempdir(), "no-keepassxc-cli")),
    "Cannot find"
  )
})

keepassxc_cli_for_tests <- function() {
  cli <- Sys.getenv("SAROS_BASE_TEST_KEEPASSXC_CLI")
  if (!nzchar(cli)) cli <- Sys.which("keepassxc-cli")
  testthat::skip_if(!nzchar(cli) || !file.exists(cli), "keepassxc-cli is not installed.")
  testthat::skip_if_not_installed("processx")
  unname(cli)
}

# A new KeePass database with the password "db pw", which the tests give
# in place of the prompt.
local_keepass_db <- function(cli, envir = parent.frame()) {
  db <- file.path(withr::local_tempdir(.local_envir = envir), "site.kdbx")
  res <- saros.base:::run_keepassxc(
    cli, c("db-create", "--quiet", "--set-password", "--decryption-time", "100", db),
    c("db pw", "db pw")
  )
  testthat::expect_identical(res$status, 0L)
  testthat::local_mocked_bindings(ask_secret = function(prompt) "db pw", .env = envir)
  db
}

testthat::test_that("a KeePassXC store holds the users of a site, as written", {
  cli <- keepassxc_cli_for_tests()
  db <- local_keepass_db(cli)
  store <- saros.base::password_store_keepassxc(db, cli = cli)

  user <- intToUtf8(c(98, 108, 0xE5))
  tricky <- c("ab#cd", "ab:cd", "a\"b,c", paste0("p", user))
  file <- local_password_file(paste0(c("a", "b", "c", user), ":", tricky))
  suppressMessages(saros.base::copy_passwords_to_store(file, store))
  table <- saros.base:::password_table(saros.base:::password_session(store))
  testthat::expect_identical(table, data.frame(username = c("a", "b", "c", user), password = tricky))

  site <- local_restricted_site(c("school_a", user))
  suppressMessages(saros.base::setup_access_restrictions(
    local_basepath = site, rel_path_base_to_parent_of_user_restricted_folder = "Mesos",
    password_store = store, universal_usernames = "a", log_rounds = 4,
    password_input = "10", type = "apache"
  ))
  table <- saros.base:::password_table(saros.base:::password_session(store))
  pw <- table$password[table$username == "school_a"]
  testthat::expect_match(pw, "^[[:alnum:]]{10}$")
  hash <- sub("^school_a:", "", readLines(file.path(site, "Mesos", "school_a", ".htpasswd"))[1])
  testthat::expect_true(bcrypt::checkpw(pw, hash))
  htpasswd <- readLines(file.path(site, "Mesos", user, ".htpasswd"), encoding = "UTF-8")
  hash <- sub(paste0("^", user, ":"), "", grep(paste0("^", user, ":"), htpasswd, value = TRUE))
  testthat::expect_true(bcrypt::checkpw(paste0("p", user), hash))
})

testthat::test_that("a KeePassXC store reads and writes its group only", {
  cli <- keepassxc_cli_for_tests()
  db <- local_keepass_db(cli)
  top <- saros.base::password_store_keepassxc(db, cli = cli)
  grouped <- saros.base::password_store_keepassxc(db, cli = cli, group = "/saros/")
  file <- local_password_file(c("a:1", "b:2"))

  # The group must exist.
  expect_error_text(
    saros.base::copy_passwords_to_store(file, grouped),
    "Check that the group saros exists"
  )
  res <- saros.base:::run_keepassxc(cli, c("mkdir", "--quiet", db, "saros"), "db pw")
  testthat::expect_identical(res$status, 0L)
  suppressMessages(saros.base::copy_passwords_to_store(file, grouped))
  suppressMessages(saros.base::copy_passwords_to_store(local_password_file("z:9"), top))

  read <- function(store) saros.base:::password_table(saros.base:::password_session(store))
  testthat::expect_identical(read(grouped)$username, c("a", "b"))
  testthat::expect_identical(read(top)$username, "z")

  # A deleted entry goes to the recycle bin, which is not the group.
  res <- saros.base:::run_keepassxc(cli, c("rm", "--quiet", db, "saros/a"), "db pw")
  testthat::expect_identical(res$status, 0L)
  testthat::expect_identical(read(grouped)$username, "b")
})

testthat::test_that("a KeePassXC store stops on a wrong password, a missing database or a name with a slash", {
  cli <- keepassxc_cli_for_tests()
  db <- local_keepass_db(cli)
  store <- saros.base::password_store_keepassxc(db, cli = cli)
  testthat::local_mocked_bindings(ask_secret = function(prompt) "wrong")
  expect_error_text(
    saros.base:::password_table(saros.base:::password_session(store)),
    "Could not open"
  )
  testthat::local_mocked_bindings(ask_secret = function(prompt) NULL)
  expect_error_text(
    saros.base:::password_table(saros.base:::password_session(store)),
    "No password was given"
  )
  testthat::local_mocked_bindings(ask_secret = function(prompt) "db pw")
  expect_error_text(
    saros.base:::password_table(saros.base:::password_session(
      saros.base::password_store_keepassxc(file.path(dirname(db), "none.kdbx"), cli = cli)
    )),
    "Cannot find the KeePass database"
  )
  session <- saros.base:::password_session(store)
  expect_error_text(saros.base:::add_to_password_store(session, "a/b", "x"), "as a group")
  # Positive control: the right password opens it.
  testthat::expect_identical(nrow(saros.base:::password_table(session)), 0L)
})
