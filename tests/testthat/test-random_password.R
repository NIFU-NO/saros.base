# Generated passwords must come from a cryptographic source (GH #284).
#
# `refer_main_password_file()` drew them with `sample()`, that is, from R's own
# random number generator. That is the generator `set.seed()` seeds, and
# analysis scripts routinely call it: every run of such a script then produced
# the same passwords, which anyone who knew the seed and the order of the users
# could recreate. Drawing from it also advanced the session's random stream.
#
# The first three tests go through `refer_main_password_file()` and
# `setup_access_restrictions()`, not `random_password()` alone, because the
# defect was in what those functions called. A test of the helper by itself
# would pass with the old `sample()` call still in place.

# The password generated for one new user, read back from the main password
# file. `log_rounds = 4` keeps bcrypt fast; it has no bearing on the password.
generated_password <- function(user = "new_user", length = "12",
                               envir = parent.frame()) {
  file <- withr::local_tempfile(.local_envir = envir)
  writeLines("username:password", file)
  saros.base:::refer_main_password_file(
    x = file,
    usernames = user,
    append_users = TRUE,
    password_input = length,
    log_rounds = 4
  )
  table <- saros.base:::read_main_password_file(file = file)
  table$password[table$username == user]
}

testthat::test_that("a generated password does not repeat after set.seed()", {
  first <- withr::with_seed(2026, generated_password())
  second <- withr::with_seed(2026, generated_password())

  # Positive control: both runs did generate a password of the asked length,
  # so the comparison below is between two passwords and not two empty values.
  testthat::expect_match(first, "^[A-Za-z0-9]{12}$")
  testthat::expect_match(second, "^[A-Za-z0-9]{12}$")

  testthat::expect_false(identical(first, second))
})

testthat::test_that("generating a password leaves R's random stream untouched", {
  # local_seed() also guarantees `.Random.seed` exists, which it does not in a
  # session that has drawn nothing yet.
  withr::local_seed(1)
  before <- .Random.seed

  password <- generated_password()

  testthat::expect_match(password, "^[A-Za-z0-9]{12}$")
  testthat::expect_identical(.Random.seed, before)
})

testthat::test_that("setup_access_restrictions() passwords do not repeat after set.seed()", {
  # The reproduction from the issue, through the exported function.
  one_run <- function(type) {
    root <- withr::local_tempdir()
    site <- file.path(root, "_site")
    dir.create(file.path(site, "Reports", "Mesos", "school_a"), recursive = TRUE)
    main_pw <- file.path(root, "main_pw")
    writeLines("username:password", main_pw)
    set.seed(2026)
    suppressMessages(saros.base::setup_access_restrictions(
      local_basepath = site,
      rel_path_base_to_parent_of_user_restricted_folder = "Reports/Mesos",
      local_main_password_path = main_pw,
      universal_usernames = character(),
      password_input = "12",
      log_rounds = 4,
      type = type
    ))
    saros.base:::read_main_password_file(file = main_pw)
  }

  withr::local_preserve_seed()
  # Both writers reach the generator through the same helper; each is run so
  # that neither can keep a route of its own to the old one.
  for (type in c("apache", "netlify")) {
    first <- one_run(type)
    second <- one_run(type)

    testthat::expect_identical(first$username, "school_a", info = type)
    testthat::expect_match(first$password, "^[A-Za-z0-9]{12}$", info = type)
    testthat::expect_false(identical(first$password, second$password), info = type)
  }
})

testthat::test_that("random_password() returns n characters from the given set", {
  for (n in c(1L, 8L, 16L, 100L)) {
    password <- saros.base:::random_password(n)
    testthat::expect_type(password, "character")
    testthat::expect_length(password, 1L)
    testthat::expect_match(password, paste0("^[A-Za-z0-9]{", n, "}$"))
  }

  # A set whose size divides 256 unevenly, as the default 62 does.
  password <- saros.base:::random_password(50L, chars = c("x", "y", "z"))
  testthat::expect_match(password, "^[xyz]{50}$")

  # More characters than a byte has values cannot be drawn evenly, and would
  # discard every byte.
  testthat::expect_error(
    saros.base:::random_password(8L, chars = as.character(1:300)),
    "chars"
  )
})

testthat::test_that("random_password() refuses a length it cannot honour", {
  # Found in review of #292. Without a check, `n = 0` returned "" and `n = 2.5`
  # a password of two characters, both without a word; the rest failed with
  # errors from base R that do not mention `n`. None of these is reachable
  # through `setup_access_restrictions()`, whose `password_input` is one of four
  # fixed lengths, but a helper that hands out an empty password must not exist.
  for (n in list(0, -1, NA, NA_integer_, 2.5, c(8, 12), "12", NULL, Inf)) {
    testthat::expect_error(
      saros.base:::random_password(n),
      "whole number",
      info = paste("n =", deparse(n))
    )
  }

  # A whole number stored as a double is accepted.
  testthat::expect_match(saros.base:::random_password(8), "^[A-Za-z0-9]{8}$")
})

testthat::test_that("bytes map to characters without modulo bias", {
  # Fed every byte value once, each character must come out equally often. A
  # plain `byte %% 62` gives the first eight characters five byte values each
  # and the other 54 four: a small but real skew in what is meant to be a
  # uniform draw. The surplus bytes (248 to 255 here) are discarded instead.
  chars <- c(letters, LETTERS, 0:9)
  mapped <- saros.base:::password_chars_from_bytes(as.raw(0:255), chars = chars)

  testthat::expect_length(mapped, 248L)
  counts <- table(factor(mapped, levels = chars))
  testthat::expect_true(all(counts == 4L))

  testthat::expect_identical(
    saros.base:::password_chars_from_bytes(as.raw(248:255), chars = chars),
    character()
  )

  # The same for a set where almost every byte is kept: 255 of 256.
  three <- saros.base:::password_chars_from_bytes(as.raw(0:255), chars = c("x", "y", "z"))
  testthat::expect_true(all(table(three) == 85L))
})
