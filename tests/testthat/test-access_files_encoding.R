test_that("_headers, .htaccess and the files for nginx and IIS keep a non-ASCII letter in a locale that is not UTF-8 (#362, #285, #374)", {
  # The files are written as UTF-8 bytes. Before, cat() and writeLines()
  # went through the native encoding: in CP1252 the letter became the one
  # byte of that encoding, and in C, which lacks it, the text "<U+00E5>".
  # Both locales are tried where they can be set.
  old <- Sys.getlocale("LC_CTYPE")
  withr::defer(Sys.setlocale("LC_CTYPE", old))
  user <- intToUtf8(c(98, 108, 0xE5)) # "bla" with a ring above the a
  basepath <- paste0("/var/www/", user)
  has_bytes <- function(file, text) {
    grepl(text, rawToChar(readBin(file, "raw", 1e5)), fixed = TRUE, useBytes = TRUE)
  }

  candidates <- c("C", "English_United States.1252", "en_US.ISO8859-1", "en_US.ISO-8859-1")
  tried <- character()
  for (loc in candidates) {
    Sys.setlocale("LC_CTYPE", old)
    root <- withr::local_tempdir()
    site <- file.path(root, "_site")
    for (p in c("Mesos/a", "Mesos/b")) dir.create(file.path(site, p), recursive = TRUE)
    store <- saros.base:::password_store_memory(c("a", "b", user), c("pa", "pb", "pc"))

    if (!nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", loc))) ||
      isTRUE(l10n_info()[["UTF-8"]])) {
      next
    }
    tried <- c(tried, loc)
    # One call per type (#375), into the same folder for the test's sake.
    for (type in c("netlify", "apache", "nginx", "iis")) {
      args <- list(
        remote_basepath = basepath, local_basepath = site,
        rel_path_base_to_parent_of_user_restricted_folder = "Mesos",
        universal_usernames = user, type = type,
        nginx_dir = if (type == "nginx") file.path(root, "nginx"),
        nginx_server_dir = paste0("/etc/nginx/", user)
      )
      # With "iis" the server checks the accounts, and no store is given (#374).
      if (type != "iis") {
        args <- c(args, list(password_store = store, log_rounds = 4, append_users = FALSE, password_input = "8"))
      }
      do.call(setup_access_restrictions, args)
    }
    Sys.setlocale("LC_CTYPE", old)

    headers <- file.path(site, "_headers")
    htaccess <- file.path(site, "Mesos", "a", ".htaccess")
    nginx_conf <- file.path(root, "nginx", "saros_access.conf")
    nginx_passwords <- file.path(root, "nginx", "Mesos", "a.htpasswd")
    web_config <- file.path(site, "Mesos", "a", "web.config")
    # Positive controls: the files hold the rules at all.
    expect_true(has_bytes(headers, "Mesos/a/*"), info = loc)
    expect_true(has_bytes(htaccess, "AuthUserFile"), info = loc)
    expect_true(has_bytes(nginx_conf, "auth_basic_user_file"), info = loc)
    expect_true(has_bytes(web_config, "<authorization>"), info = loc)

    expect_true(has_bytes(headers, enc2utf8(paste0(" ", user, ":$2"))), info = loc)
    expect_true(has_bytes(htaccess, enc2utf8(paste0('"', basepath, "/Mesos/a/.htpasswd\""))), info = loc)
    expect_true(has_bytes(nginx_conf, enc2utf8(paste0('"/etc/nginx/', user, "/Mesos/a.htpasswd\""))), info = loc)
    expect_true(has_bytes(nginx_passwords, enc2utf8(paste0(user, ":$2"))), info = loc)
    expect_true(has_bytes(web_config, enc2utf8(paste0('users="', user, '"'))), info = loc)
    for (file in c(headers, htaccess, nginx_conf, nginx_passwords, web_config)) {
      expect_false(has_bytes(file, "<U+"), info = paste(loc, file))
    }
  }
  Sys.setlocale("LC_CTYPE", old)
  skip_if(length(tried) == 0, "No locale that is not UTF-8 could be set.")
})
