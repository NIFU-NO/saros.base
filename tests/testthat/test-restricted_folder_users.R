# setup_access_restrictions(): which users get which restricted folder, on both
# outputs (#334). The folders are nested/nord/syk, nested/sor/syk and
# nested/sor/hus, so `syk` is a name that two parents have.

local_access_site <- function(envir = parent.frame()) {
  root <- withr::local_tempdir(.local_envir = envir)
  site <- file.path(root, "_site")
  for (p in c("nested/nord/syk", "nested/sor/syk", "nested/sor/hus")) {
    dir.create(file.path(site, p), recursive = TRUE)
  }
  root
}

access_types <- c("apache", "netlify", "nginx")

# The files for nginx go to `nginx` next to `_site` (#285).
restrict_access <- function(root, map, type, universal = "admin", parents = c("nested/nord", "nested/sor")) {
  saros.base::setup_access_restrictions(
    remote_basepath = "/home/", local_basepath = file.path(root, "_site"),
    rel_path_base_to_parent_of_user_restricted_folder = parents,
    password_store = memory_store(nord = "n", sor = "s", hus = "h", syk = "y", admin = "a"),
    username_folder_matching_df = map, universal_usernames = universal,
    log_rounds = 4, append_users = FALSE, password_input = "8", type = type,
    nginx_dir = if (identical(type, "nginx")) file.path(root, "nginx")
  )
}

# The users who get each restricted folder, read from the files written: the
# .htpasswd of each folder, the password file of each folder for nginx, or
# the Basic-Auth line of each folder in _headers.
folder_users <- function(root, type) {
  site <- file.path(root, "_site")
  folders <- c("nested/nord/syk", "nested/sor/syk", "nested/sor/hus")
  out <- lapply(folders, function(folder) {
    if (type == "apache") {
      entries <- readLines(file.path(site, folder, ".htpasswd"))
    } else if (type == "nginx") {
      entries <- readLines(file.path(root, "nginx", paste0(folder, ".htpasswd")))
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

# Every file under `root`: the site holds folders and no files until the
# function writes, and `nginx` does not exist until then.
files_written <- function(root) {
  list.files(root, recursive = TRUE, all.files = TRUE)
}

testthat::test_that("a path in `folder` gives each folder only its own users (#334)", {
  map <- data.frame(
    folder = c("nested/nord/syk", "nested/sor/syk", "hus"),
    username = c("nord", "sor", "hus")
  )
  for (type in access_types) {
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
    # One call per type (#375), into the same folder for the test's sake.
    for (type in access_types) restrict_access(root, NULL, type, parents = parents)
    site <- file.path(root, "_site")
    rules <- grep("/\\*$", readLines(file.path(site, "_headers")), value = TRUE)
    testthat::expect_setequal(rules, paste0(expected, "/*"))
    nginx <- readLines(file.path(root, "nginx", "saros_access.conf"))
    testthat::expect_setequal(grep("^location", nginx, value = TRUE), paste0('location ^~ "/', expected, '/" {'))
    for (folder in expected) {
      htaccess <- readLines(file.path(site, folder, ".htaccess"))
      testthat::expect_true(paste0('AuthUserFile "/home/', folder, '/.htpasswd"') %in% htaccess, info = folder)
      testthat::expect_true(paste0('    auth_basic_user_file "/etc/nginx/saros/', folder, '.htpasswd";') %in% nginx, info = folder)
      testthat::expect_true(file.exists(file.path(root, "nginx", paste0(folder, ".htpasswd"))), info = folder)
    }
  }
})

testthat::test_that("a folder name that fits folders under two parents stops before anything is written (#334)", {
  maps <- list(
    "a row for each" = data.frame(folder = c("syk", "syk"), username = c("nord", "sor")),
    "a single row" = data.frame(folder = "syk", username = "nord")
  )
  for (type in access_types) {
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
  for (type in access_types) {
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
  for (type in access_types) {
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
  for (type in access_types) {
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
  for (type in access_types) {
    for (map in bad_maps) {
      root <- local_access_site()
      testthat::expect_error(restrict_access(root, map, type), "missing or empty", info = type)
      testthat::expect_identical(files_written(root), character(0), info = type)
    }
    root <- local_access_site()
    testthat::expect_error(restrict_access(root, NULL, type, universal = c("admin", "")), "missing or empty", info = type)
  }
})

testthat::test_that("rows of the mapping that fit no restricted folder are listed in one warning (#211)", {
  map <- data.frame(
    folder = c("nested/nord/syk", "nested/sor/syk", "hus", "nested/sor/vest", "ost"),
    username = c("nord", "sor", "hus", "vest", "ost")
  )
  # The rows are reported once per call, by the function and not by its
  # writer.
  for (type in access_types) {
    root <- local_access_site()
    warnings <- testthat::capture_warnings(restrict_access(root, map, type))
    testthat::expect_length(warnings, 1)
    msg <- gsub("\\s+", " ", warnings)
    testthat::expect_match(msg, "2 rows of `username_folder_matching_df` fit none of the restricted folders, and are left out", fixed = TRUE)
    testthat::expect_match(msg, "\"nested/sor/vest\" for \"vest\"", fixed = TRUE)
    testthat::expect_match(msg, "\"ost\" for \"ost\"", fixed = TRUE)
    # The rows that fit are used as before.
    testthat::expect_identical(folder_users(root, type), list(
      "nested/nord/syk" = c("admin", "nord"),
      "nested/sor/syk" = c("admin", "sor"),
      "nested/sor/hus" = c("admin", "hus")
    ), info = type)

    # Positive control: without those rows there is nothing to warn about.
    root <- local_access_site()
    testthat::expect_no_warning(restrict_access(root, map[1:3, ], type))
  }
  # Nor without a mapping, where each folder is its own user.
  root <- local_access_site()
  testthat::expect_no_warning(restrict_access(root, NULL, "apache"))
})

testthat::test_that("the warning about rows that fit no folder lists at most ten of them", {
  unmatched <- data.frame(folder = paste0("f", 1:12), username = paste0("u", 1:12))
  msg <- gsub("\\s+", " ", conditionMessage(testthat::expect_warning(warn_unmatched_folder_rows(unmatched))))
  testthat::expect_match(msg, "12 rows of", fixed = TRUE)
  testthat::expect_match(msg, "\"f10\" for \"u10\"", fixed = TRUE)
  testthat::expect_no_match(msg, "\"f11\"", fixed = TRUE)
  testthat::expect_match(msg, "and 2 more", fixed = TRUE)
  # A brace in a folder name is shown as it is.
  msg <- conditionMessage(testthat::expect_warning(
    warn_unmatched_folder_rows(data.frame(folder = "a{b}", username = "u"))
  ))
  testthat::expect_match(msg, "1 row of", fixed = TRUE)
  testthat::expect_match(msg, "a{b}", fixed = TRUE)
})

testthat::test_that("a call that gives `warn` stops and says it was removed (#368)", {
  for (warn in list(TRUE, FALSE)) {
    root <- local_access_site()
    err <- testthat::expect_error(saros.base::setup_access_restrictions(
      remote_basepath = "/home/", local_basepath = file.path(root, "_site"),
      rel_path_base_to_parent_of_user_restricted_folder = c("nested/nord", "nested/sor"),
      warn = warn,
      password_store = memory_store(nord = "n", sor = "s", hus = "h", syk = "y", admin = "a"),
      log_rounds = 4, append_users = FALSE, password_input = "8", type = "apache"
    ), "`warn` was removed")
    testthat::expect_match(gsub("\\s+", " ", conditionMessage(err)), "Leave `warn` out of the call", fixed = TRUE)
    testthat::expect_identical(files_written(root), character(0))
  }

  # Given by position, as the fourth argument of 1.x, it stops the same way,
  # and is not taken for the store that follows it.
  root <- local_access_site()
  testthat::expect_error(saros.base::setup_access_restrictions(
    "/home/", file.path(root, "_site"), c("nested/nord", "nested/sor"), TRUE,
    memory_store(nord = "n", sor = "s", hus = "h", syk = "y", admin = "a"),
    log_rounds = 4, append_users = FALSE, password_input = "8", type = "apache"
  ), "`warn` was removed")
  testthat::expect_identical(files_written(root), character(0))

  # Positive control: the same call without it writes the files.
  root <- local_access_site()
  restrict_access(root, NULL, "apache")
  testthat::expect_true(length(files_written(root)) > 0)
})

testthat::test_that("a parent folder that does not exist stops, naming the argument and the folder (#368)", {
  for (type in access_types) {
    root <- local_access_site()
    err <- testthat::expect_error(
      restrict_access(root, NULL, type, parents = c("nested/nord", "nested/vest")),
      "names a folder that does not exist"
    )
    msg <- gsub("\\s+", " ", conditionMessage(err))
    testthat::expect_match(msg, "rel_path_base_to_parent_of_user_restricted_folder", fixed = TRUE)
    testthat::expect_match(msg, "nested/vest", fixed = TRUE)
    testthat::expect_no_match(msg, "`x`", fixed = TRUE)
    testthat::expect_identical(files_written(root), character(0), info = type)
  }
  root <- local_access_site()
  err <- testthat::expect_error(restrict_access(root, NULL, "apache", parents = c("nested/ost", "nested/vest")))
  testthat::expect_match(gsub("\\s+", " ", conditionMessage(err)), "names folders that do not exist", fixed = TRUE)
})

testthat::test_that("a `type` the function does not know stops before anything is written (#371)", {
  for (type in list("Apache", "caddy", c("apache", "caddy"), character(0), NA_character_, 1)) {
    root <- local_access_site()
    testthat::expect_error(restrict_access(root, NULL, type), "`type` must", info = deparse(type))
    testthat::expect_identical(files_written(root), character(0), info = deparse(type))
  }
  root <- local_access_site()
  err <- testthat::expect_error(restrict_access(root, NULL, "Apache"))
  testthat::expect_match(gsub("\\s+", " ", conditionMessage(err)), "Did you mean \"apache\"?", fixed = TRUE)

  # Positive controls: each known type writes its own output, and only that.
  root <- local_access_site()
  restrict_access(root, NULL, "apache")
  testthat::expect_true(file.exists(file.path(root, "_site", "nested/sor/hus", ".htaccess")))
  testthat::expect_false(file.exists(file.path(root, "_site", "_headers")))
  root <- local_access_site()
  restrict_access(root, NULL, "netlify")
  testthat::expect_true(file.exists(file.path(root, "_site", "_headers")))
  testthat::expect_false(file.exists(file.path(root, "_site", "nested/sor/hus", ".htaccess")))
  testthat::expect_false(dir.exists(file.path(root, "nginx")))
  root <- local_access_site()
  restrict_access(root, NULL, "nginx")
  testthat::expect_true(file.exists(file.path(root, "nginx", "saros_access.conf")))
  testthat::expect_identical(list.files(file.path(root, "_site"), recursive = TRUE, all.files = TRUE), character(0))
})

testthat::test_that("a call without `type`, or with more than one, stops before anything is written (#375)", {
  # No `type`: in 1.x the default wrote the files of both servers.
  root <- local_access_site()
  err <- testthat::expect_error(saros.base::setup_access_restrictions(
    remote_basepath = "/home/", local_basepath = file.path(root, "_site"),
    rel_path_base_to_parent_of_user_restricted_folder = c("nested/nord", "nested/sor"),
    password_store = memory_store(nord = "n", sor = "s", hus = "h", syk = "y", admin = "a"),
    log_rounds = 4, append_users = FALSE, password_input = "8"
  ), "`type` must name the server of the site")
  msg <- gsub("\\s+", " ", conditionMessage(err))
  testthat::expect_match(msg, "defaulted to both", fixed = TRUE)
  testthat::expect_match(msg, "pak::pak(\"NIFU-NO/saros.base@v1\")", fixed = TRUE)
  testthat::expect_identical(files_written(root), character(0))

  # Both, in either order, as the 1.x default had it, and one twice.
  # `rlang::arg_match()` alone would take the first of both and write it
  # without a word.
  for (type in list(c("netlify", "apache"), c("apache", "netlify"), c("apache", "apache"))) {
    root <- local_access_site()
    err <- testthat::expect_error(restrict_access(root, NULL, type), "`type` must name one server", info = deparse(type))
    testthat::expect_match(gsub("\\s+", " ", conditionMessage(err)), "not 2.", fixed = TRUE, info = deparse(type))
    testthat::expect_identical(files_written(root), character(0), info = deparse(type))
  }
  root <- local_access_site()
  testthat::expect_error(restrict_access(root, NULL, character(0)), "`type` must name one server")
  testthat::expect_identical(files_written(root), character(0))
})
