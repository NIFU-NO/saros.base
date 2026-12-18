# setup_access_restrictions(): which users get which restricted folder, on both
# outputs. The folders are nested/nord/syk, nested/sor/syk and nested/sor/hus,
# so `syk` is a name that two parents have.

local_access_site <- function(envir = parent.frame()) {
  root <- withr::local_tempdir(.local_envir = envir)
  site <- file.path(root, "_site")
  for (p in c("nested/nord/syk", "nested/sor/syk", "nested/sor/hus")) {
    dir.create(file.path(site, p), recursive = TRUE)
  }
  saros.base:::write_htpasswd_file(
    x = data.frame(
      username = c("nord", "sor", "hus", "syk", "admin"),
      password = c("n", "s", "h", "y", "a")
    ),
    file = file.path(root, "passwords"), header = TRUE
  )
  root
}

restrict_access <- function(root, map, type, universal = "admin", parents = c("nested/nord", "nested/sor")) {
  saros.base::setup_access_restrictions(
    remote_basepath = "/home/", local_basepath = file.path(root, "_site"),
    rel_path_base_to_parent_of_user_restricted_folder = parents,
    warn = FALSE, local_main_password_path = file.path(root, "passwords"),
    username_folder_matching_df = map, universal_usernames = universal,
    log_rounds = 4, append_users = FALSE, password_input = "8", type = type
  )
}

# The users who get each restricted folder, read from the files written: the
# .htpasswd of each folder, or the Basic-Auth line of each folder in _headers.
folder_users <- function(root, type) {
  site <- file.path(root, "_site")
  folders <- c("nested/nord/syk", "nested/sor/syk", "nested/sor/hus")
  out <- lapply(folders, function(folder) {
    if (type == "apache") {
      entries <- readLines(file.path(site, folder, ".htpasswd"))
    } else {
      lines <- readLines(file.path(site, "_headers"))
      auth <- lines[which(lines == paste0(folder, "/*")) + 1]
      if (length(auth) != 1) {
        return(NA_character_)
      }
      entries <- strsplit(sub("^\\s*Basic-Auth:\\s*", "", auth), " ", fixed = TRUE)[[1]]
    }
    sort(sub(":.*", "", entries))
  })
  rlang::set_names(out, folders)
}

files_written <- function(root) {
  list.files(file.path(root, "_site"), recursive = TRUE, all.files = TRUE)
}

testthat::test_that("each folder lets in its own users and the universal users, on both outputs", {
  map <- data.frame(folder = c("syk", "hus", "hus"), username = c("nord", "hus", "sor"))
  for (type in c("apache", "netlify")) {
    root <- local_access_site()
    restrict_access(root, map, type, universal = c("admin", "syk"))
    testthat::expect_identical(folder_users(root, type), list(
      "nested/nord/syk" = c("admin", "nord", "syk"),
      "nested/sor/syk" = c("admin", "nord", "syk"),
      "nested/sor/hus" = c("admin", "hus", "sor", "syk")
    ), info = type)
  }

  # Without a data frame the name of the folder is the user.
  for (type in c("apache", "netlify")) {
    root <- local_access_site()
    restrict_access(root, NULL, type)
    testthat::expect_identical(folder_users(root, type), list(
      "nested/nord/syk" = c("admin", "syk"),
      "nested/sor/syk" = c("admin", "syk"),
      "nested/sor/hus" = c("admin", "hus")
    ), info = type)
  }
})

testthat::test_that("`folder` is matched to the name of the folder, as before", {
  # A path in `folder` fits no folder, so that folder gets the universal users
  # only.
  map <- data.frame(folder = c("nested/nord/syk", "hus"), username = c("nord", "hus"))
  for (type in c("apache", "netlify")) {
    root <- local_access_site()
    restrict_access(root, map, type)
    testthat::expect_identical(folder_users(root, type), list(
      "nested/nord/syk" = "admin",
      "nested/sor/syk" = "admin",
      "nested/sor/hus" = c("admin", "hus")
    ), info = type)
  }
})

testthat::test_that("the rules and server paths use `/` between folders, however the parent is written", {
  spellings <- list(c("./nested/nord/", "nested/sor/"))
  if (.Platform$OS.type == "windows") spellings <- c(spellings, list(c("nested\\nord", "nested\\sor")))
  expected <- c("nested/nord/syk", "nested/sor/syk", "nested/sor/hus")
  for (parents in spellings) {
    root <- local_access_site()
    restrict_access(root, NULL, c("netlify", "apache"), parents = parents)
    site <- file.path(root, "_site")
    rules <- grep("/\\*$", readLines(file.path(site, "_headers")), value = TRUE)
    testthat::expect_setequal(rules, paste0(expected, "/*"))
    for (folder in expected) {
      htaccess <- readLines(file.path(site, folder, ".htaccess"))
      testthat::expect_true(paste0('AuthUserFile "/home/', folder, '/.htpasswd"') %in% htaccess, info = folder)
    }
  }
})

testthat::test_that("a restricted folder that would have no user stops before anything is written", {
  map <- data.frame(folder = "syk", username = "nord")
  for (type in c("apache", "netlify")) {
    for (universal in list(character(0), NULL)) {
      root <- local_access_site()
      err <- testthat::expect_error(restrict_access(root, map, type, universal = universal), "No user would have access", info = type)
      testthat::expect_match(conditionMessage(err), "nested/sor/hus", fixed = TRUE)
      testthat::expect_identical(files_written(root), character(0), info = type)
    }

    # Positive control: with a user for that folder the same call goes through.
    root <- local_access_site()
    restrict_access(root, rbind(map, data.frame(folder = "hus", username = "hus")), type, universal = character(0))
    testthat::expect_identical(folder_users(root, type)[["nested/sor/hus"]], "hus", info = type)
  }
})

testthat::test_that("missing or empty values in the mapping or the universal users stop", {
  bad_maps <- list(
    data.frame(folder = c("hus", NA), username = c("hus", "sor")),
    data.frame(folder = c("hus", ""), username = c("hus", "sor")),
    data.frame(folder = c("hus", "syk"), username = c("hus", NA)),
    data.frame(folder = c("hus", "syk"), username = c("hus", ""))
  )
  for (type in c("apache", "netlify")) {
    for (map in bad_maps) {
      root <- local_access_site()
      testthat::expect_error(restrict_access(root, map, type), "missing or empty", info = type)
      testthat::expect_identical(files_written(root), character(0), info = type)
    }
    root <- local_access_site()
    testthat::expect_error(restrict_access(root, NULL, type, universal = c("admin", "")), "missing or empty", info = type)
  }
})
