# setup_access_restrictions(): which users get which restricted folder, on both
# outputs (#334). The folders are nested/nord/syk, nested/sor/syk and
# nested/sor/hus, so `syk` is a name that two parents have.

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

testthat::test_that("a path in `folder` gives each folder only its own users (#334)", {
  map <- data.frame(
    folder = c("nested/nord/syk", "nested/sor/syk", "hus"),
    username = c("nord", "sor", "hus")
  )
  for (type in c("apache", "netlify")) {
    root <- local_access_site()
    restrict_access(root, map, type)
    testthat::expect_identical(folder_users(root, type), list(
      "nested/nord/syk" = c("admin", "nord"),
      "nested/sor/syk" = c("admin", "sor"),
      "nested/sor/hus" = c("admin", "hus")
    ), info = type)
  }

  # The path can be written in other ways. A backslash separates folders only
  # on Windows.
  spellings <- c("./nested/nord/syk/", if (.Platform$OS.type == "windows") "nested\\nord\\syk")
  for (spelling in spellings) {
    root <- local_access_site()
    map$folder[1] <- spelling
    restrict_access(root, map, "apache")
    testthat::expect_identical(folder_users(root, "apache")[["nested/nord/syk"]], c("admin", "nord"), info = spelling)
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

testthat::test_that("a folder name that fits folders under two parents stops before anything is written (#334)", {
  maps <- list(
    "a row for each" = data.frame(folder = c("syk", "syk"), username = c("nord", "sor")),
    "a single row" = data.frame(folder = "syk", username = "nord")
  )
  for (type in c("apache", "netlify")) {
    for (case in names(maps)) {
      root <- local_access_site()
      err <- testthat::expect_error(restrict_access(root, maps[[case]], type), "must fit only one", info = case)
      testthat::expect_match(conditionMessage(err), "nested/nord/syk", fixed = TRUE)
      testthat::expect_match(conditionMessage(err), "nested/sor/syk", fixed = TRUE)
      testthat::expect_identical(files_written(root), character(0), info = paste(type, case))
    }
  }
})

testthat::test_that("names that fit one folder, and users with several folders, work as before", {
  map <- data.frame(
    folder = c("hus", "nested/nord/syk", "nested/sor/syk"),
    username = c("nord", "nord", "sor")
  )
  for (type in c("apache", "netlify")) {
    root <- local_access_site()
    restrict_access(root, map, type)
    testthat::expect_identical(folder_users(root, type), list(
      "nested/nord/syk" = c("admin", "nord"),
      "nested/sor/syk" = c("admin", "sor"),
      "nested/sor/hus" = c("admin", "nord")
    ), info = type)
  }

  # Without a data frame the name of the folder is the user, so folders of the
  # same name share it, as before.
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

testthat::test_that("a restricted folder that would have no user stops before anything is written", {
  map <- data.frame(folder = c("nested/nord/syk", "nested/sor/syk"), username = c("nord", "sor"))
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
    data.frame(folder = c("hus", "nested/sor/syk"), username = c("hus", NA)),
    data.frame(folder = c("hus", "nested/sor/syk"), username = c("hus", ""))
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
