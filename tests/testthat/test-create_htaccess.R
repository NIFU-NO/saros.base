testthat::test_that("create_htaccess creates .htaccess files with correct content", {
  testthat::skip_if_not_installed("fs")

  # Setup test directories
  temp_base <- tempdir()
  test_dir <- file.path(temp_base, "test_htaccess", paste0("run_", as.integer(Sys.time())))
  local_base <- file.path(test_dir, "_site")
  rel_path <- file.path("Reports", "2024", "Mesos")
  abs_mesos_path <- file.path(local_base, rel_path)

  # Create directory structure
  dir.create(file.path(abs_mesos_path, "folder1"), recursive = TRUE, showWarnings = FALSE)
  dir.create(file.path(abs_mesos_path, "folder2"), recursive = TRUE, showWarnings = FALSE)

  # Create password file
  password_file <- file.path(test_dir, ".test_htpasswd")
  saros.base:::write_htpasswd_file(
    x = data.frame(
      username = c("folder1", "folder2", "admin"),
      password = c("pass1", "pass2", "adminpass")
    ),
    file = password_file,
    header = TRUE
  )

  on.exit(unlink(test_dir, recursive = TRUE), add = TRUE)

  # Run function with password_input to avoid prompts
  saros.base:::create_htaccess(
    remote_basepath = "/var/www",
    local_basepath = local_base,
    rel_path_base_to_parent_of_user_restricted_folder = rel_path,
    local_main_password_path = password_file,
    username_folder_matching_df = NULL,
    universal_usernames = "admin",
    log_rounds = 4, # Lower rounds for faster testing
    append_users = FALSE,
    password_input = "8"
  )

  # Check .htaccess files were created
  htaccess1 <- file.path(abs_mesos_path, "folder1", ".htaccess")
  htaccess2 <- file.path(abs_mesos_path, "folder2", ".htaccess")

  testthat::expect_true(file.exists(htaccess1))
  testthat::expect_true(file.exists(htaccess2))

  # Check content of .htaccess
  content1 <- readLines(htaccess1)
  testthat::expect_true(any(grepl("folder1", content1)))
  testthat::expect_true(any(grepl("AuthName", content1)))
  testthat::expect_true(any(grepl("AuthUserFile", content1)))
  testthat::expect_true(any(grepl("AuthType Basic", content1)))
  testthat::expect_true(any(grepl("Require valid-user", content1)))

  # Check .htpasswd files were created
  htpasswd1 <- file.path(abs_mesos_path, "folder1", ".htpasswd")
  htpasswd2 <- file.path(abs_mesos_path, "folder2", ".htpasswd")

  testthat::expect_true(file.exists(htpasswd1))
  testthat::expect_true(file.exists(htpasswd2))

  # Check .htpasswd content structure
  passwd_content1 <- readLines(htpasswd1)
  testthat::expect_true(any(grepl("^folder1:", passwd_content1)))
  testthat::expect_true(any(grepl("^admin:", passwd_content1)))
})

testthat::test_that("create_htaccess works with username_folder_matching_df", {
  testthat::skip_if_not_installed("fs")

  # Setup
  temp_base <- tempdir()
  test_dir <- file.path(temp_base, "test_htaccess_df", paste0("run_", as.integer(Sys.time())))
  local_base <- file.path(test_dir, "_site")
  rel_path <- file.path("Reports", "2024", "Mesos")
  abs_mesos_path <- file.path(local_base, rel_path)

  dir.create(file.path(abs_mesos_path, "company_a"), recursive = TRUE, showWarnings = FALSE)
  dir.create(file.path(abs_mesos_path, "company_b"), recursive = TRUE, showWarnings = FALSE)

  # Create matching dataframe
  matching_df <- data.frame(
    folder = c("company_a", "company_b", "company_b"),
    username = c("user1", "user2", "user3"),
    stringsAsFactors = FALSE
  )

  # Create password file with all users
  password_file <- file.path(test_dir, ".test_htpasswd")
  saros.base:::write_htpasswd_file(
    x = data.frame(
      username = c("user1", "user2", "user3", "admin"),
      password = c("p1", "p2", "p3", "adm")
    ),
    file = password_file,
    header = TRUE
  )

  on.exit(unlink(test_dir, recursive = TRUE), add = TRUE)

  # Run function
  saros.base:::create_htaccess(
    remote_basepath = "/home",
    local_basepath = local_base,
    rel_path_base_to_parent_of_user_restricted_folder = rel_path,
    local_main_password_path = password_file,
    username_folder_matching_df = matching_df,
    universal_usernames = "admin",
    log_rounds = 4,
    append_users = FALSE,
    password_input = "8"
  )

  # Check that htpasswd for company_a has user1
  htpasswd_a <- file.path(abs_mesos_path, "company_a", ".htpasswd")
  content_a <- readLines(htpasswd_a)
  testthat::expect_true(any(grepl("^user1:", content_a)))
  testthat::expect_true(any(grepl("^admin:", content_a)))

  # Check that htpasswd for company_b has user2 and user3
  htpasswd_b <- file.path(abs_mesos_path, "company_b", ".htpasswd")
  content_b <- readLines(htpasswd_b)
  testthat::expect_true(any(grepl("^user2:", content_b)))
  testthat::expect_true(any(grepl("^user3:", content_b)))
  testthat::expect_true(any(grepl("^admin:", content_b)))
})

testthat::test_that("create_htaccess returns invisibly", {
  testthat::skip_if_not_installed("fs")

  # Minimal setup
  temp_base <- tempdir()
  test_dir <- file.path(temp_base, "test_invisible", paste0("run_", as.integer(Sys.time())))
  local_base <- file.path(test_dir, "_site")
  rel_path <- "test"
  abs_path <- file.path(local_base, rel_path)

  dir.create(file.path(abs_path, "folder1"), recursive = TRUE, showWarnings = FALSE)

  password_file <- file.path(test_dir, ".test_htpasswd")
  saros.base:::write_htpasswd_file(
    x = data.frame(username = "folder1", password = "pass1"),
    file = password_file,
    header = TRUE
  )

  on.exit(unlink(test_dir, recursive = TRUE), add = TRUE)

  result <- saros.base:::create_htaccess(
    remote_basepath = "/test",
    local_basepath = local_base,
    rel_path_base_to_parent_of_user_restricted_folder = rel_path,
    local_main_password_path = password_file,
    universal_usernames = character(0),
    log_rounds = 4,
    append_users = FALSE,
    password_input = "8"
  )

  testthat::expect_null(result)
})

testthat::test_that("create_htaccess creates main .htaccess when create_main_htaccess=TRUE", {
  # Setup test directories
  temp_base <- tempdir()
  test_dir <- file.path(temp_base, "test_main_htaccess", paste0("run_", as.integer(Sys.time())))
  local_base <- file.path(test_dir, "_site")
  rel_path <- file.path("Reports", "2024", "Mesos")
  abs_mesos_path <- file.path(local_base, rel_path)

  # Create directory structure
  dir.create(file.path(abs_mesos_path, "folder1"), recursive = TRUE, showWarnings = FALSE)

  # Create password file
  password_file <- file.path(test_dir, ".test_htpasswd")
  saros.base:::write_htpasswd_file(
    x = data.frame(username = "folder1", password = "pass1"),
    file = password_file,
    header = TRUE
  )

  on.exit(unlink(test_dir, recursive = TRUE), add = TRUE)

  # Run function with create_main_htaccess=TRUE
  saros.base:::create_htaccess(
    remote_basepath = "/var/www",
    local_basepath = local_base,
    rel_path_base_to_parent_of_user_restricted_folder = rel_path,
    local_main_password_path = password_file,
    universal_usernames = character(0),
    log_rounds = 4,
    append_users = FALSE,
    password_input = "8",
    create_main_htaccess = TRUE
  )

  # Check main .htaccess was created
  main_htaccess <- file.path(local_base, ".htaccess")
  testthat::expect_true(file.exists(main_htaccess))

  # Check content includes security headers
  content <- readLines(main_htaccess)
  testthat::expect_true(any(grepl("Strict-Transport-Security", content)))
  testthat::expect_true(any(grepl("X-Content-Type-Options", content)))
  testthat::expect_true(any(grepl("X-Frame-Options", content)))
  testthat::expect_true(any(grepl("X-XSS-Protection", content)))
  testthat::expect_true(any(grepl("Referrer-Policy", content)))

  # Check HTTPS redirect
  testthat::expect_true(any(grepl("RewriteEngine On", content)))
  testthat::expect_true(any(grepl("HTTPS.*off", content)))
})

testthat::test_that("create_htaccess does not create main .htaccess when create_main_htaccess=FALSE", {
  testthat::skip_if_not_installed("fs")

  # Setup
  temp_base <- tempdir()
  test_dir <- file.path(temp_base, "test_no_main", paste0("run_", as.integer(Sys.time())))
  local_base <- file.path(test_dir, "_site")
  rel_path <- "test"
  abs_path <- file.path(local_base, rel_path)

  dir.create(file.path(abs_path, "folder1"), recursive = TRUE, showWarnings = FALSE)

  password_file <- file.path(test_dir, ".test_htpasswd")
  saros.base:::write_htpasswd_file(
    x = data.frame(username = "folder1", password = "pass1"),
    file = password_file,
    header = TRUE
  )

  on.exit(unlink(test_dir, recursive = TRUE), add = TRUE)

  # Run with create_main_htaccess=FALSE (default)
  saros.base:::create_htaccess(
    remote_basepath = "/test",
    local_basepath = local_base,
    rel_path_base_to_parent_of_user_restricted_folder = rel_path,
    local_main_password_path = password_file,
    universal_usernames = character(0),
    log_rounds = 4,
    append_users = FALSE,
    password_input = "8",
    create_main_htaccess = FALSE
  )

  # Main .htaccess should NOT exist
  main_htaccess <- file.path(local_base, ".htaccess")
  testthat::expect_false(file.exists(main_htaccess))
})

testthat::test_that("create_main_htaccess_file merges with existing .htaccess", {
  testthat::skip_if_not_installed("fs")

  # Setup
  temp_base <- tempdir()
  test_dir <- file.path(temp_base, "test_merge", paste0("run_", as.integer(Sys.time())))
  local_base <- file.path(test_dir, "_site")
  rel_path <- "test"
  abs_path <- file.path(local_base, rel_path)

  dir.create(file.path(abs_path, "folder1"), recursive = TRUE, showWarnings = FALSE)

  # Create existing .htaccess with custom content
  main_htaccess <- file.path(local_base, ".htaccess")
  existing_content <- c(
    "# Custom configuration",
    "DirectoryIndex index.html",
    "ErrorDocument 404 /404.html"
  )
  writeLines(existing_content, main_htaccess)

  # Create password file
  password_file <- file.path(test_dir, ".test_htpasswd")
  saros.base:::write_htpasswd_file(
    x = data.frame(username = "folder1", password = "pass1"),
    file = password_file,
    header = TRUE
  )

  on.exit(unlink(test_dir, recursive = TRUE), add = TRUE)

  # Run with create_main_htaccess=TRUE
  saros.base:::create_htaccess(
    remote_basepath = "/test",
    local_basepath = local_base,
    rel_path_base_to_parent_of_user_restricted_folder = rel_path,
    local_main_password_path = password_file,
    universal_usernames = character(0),
    log_rounds = 4,
    append_users = FALSE,
    password_input = "8",
    create_main_htaccess = TRUE
  )

  # Check that existing content is preserved
  merged_content <- readLines(main_htaccess)
  testthat::expect_true(any(grepl("Custom configuration", merged_content)))
  testthat::expect_true(any(grepl("DirectoryIndex", merged_content)))
  testthat::expect_true(any(grepl("ErrorDocument", merged_content)))

  # Check that new security headers were added
  testthat::expect_true(any(grepl("Strict-Transport-Security", merged_content)))
  testthat::expect_true(any(grepl("X-Content-Type-Options", merged_content)))
})

testthat::test_that("create_main_htaccess_file does not duplicate security headers", {
  testthat::skip_if_not_installed("fs")

  # Setup
  temp_base <- tempdir()
  test_dir <- file.path(temp_base, "test_no_dup", paste0("run_", as.integer(Sys.time())))
  local_base <- file.path(test_dir, "_site")
  rel_path <- "test"
  abs_path <- file.path(local_base, rel_path)

  dir.create(file.path(abs_path, "folder1"), recursive = TRUE, showWarnings = FALSE)

  # Create existing .htaccess with security headers already present
  main_htaccess <- file.path(local_base, ".htaccess")
  existing_content <- c(
    "# Security Headers",
    "Header always set Strict-Transport-Security \"max-age=31536000\"",
    "Header always set X-Content-Type-Options \"nosniff\""
  )
  writeLines(existing_content, main_htaccess)

  # Create password file
  password_file <- file.path(test_dir, ".test_htpasswd")
  saros.base:::write_htpasswd_file(
    x = data.frame(username = "folder1", password = "pass1"),
    file = password_file,
    header = TRUE
  )

  on.exit(unlink(test_dir, recursive = TRUE), add = TRUE)

  # Run with create_main_htaccess=TRUE
  saros.base:::create_htaccess(
    remote_basepath = "/test",
    local_basepath = local_base,
    rel_path_base_to_parent_of_user_restricted_folder = rel_path,
    local_main_password_path = password_file,
    universal_usernames = character(0),
    log_rounds = 4,
    append_users = FALSE,
    password_input = "8",
    create_main_htaccess = TRUE
  )

  # Count occurrences of security headers
  merged_content <- readLines(main_htaccess)
  hsts_count <- sum(grepl("Strict-Transport-Security", merged_content))

  # Should only appear once (from original)
  testthat::expect_equal(hsts_count, 1)
})

################################################################################
# Regression tests for GH #286.
#
# Every per-folder `.htaccess` ended with `AddHandler server-parsed .html`,
# which hands each .html file in the restricted folder to Apache's server-side
# includes (mod_include). A static Quarto site has no use for them, and where
# the server permits includes, any `<!--#...-->` sequence that reaches a page
# becomes a directive the web server acts on. Variable labels reach the pages
# unescaped.
#
# Stated as an allowlist, not as "no `AddHandler` line". Apache has several
# ways to switch on server-side processing (`AddHandler`, `SetHandler`,
# `AddOutputFilter INCLUDES`, `Options +Includes`, `XBitHack`), and a scan for
# one spelling passes just the same when another is written. The per-folder
# file exists to restrict access, so the four directives that do that are the
# whole of what it may contain.

access_directives <- c("AuthName", "AuthUserFile", "AuthType", "Require")

# The directive each non-empty line of an .htaccess starts with.
htaccess_directives <- function(lines) {
  lines <- trimws(lines)
  lines <- lines[nzchar(lines) & !startsWith(lines, "#")]
  vapply(strsplit(lines, "[[:space:]]+"), `[[`, character(1), 1L)
}

# The .htaccess written for one restricted folder, through the exported
# function.
restricted_folder_htaccess <- function(envir = parent.frame()) {
  root <- withr::local_tempdir(.local_envir = envir)
  site <- file.path(root, "_site")
  dir.create(file.path(site, "Reports", "Mesos", "school_a"), recursive = TRUE)
  main_pw <- file.path(root, "main_pw")
  saros.base:::write_htpasswd_file(
    x = data.frame(username = "school_a", password = "pass1"),
    file = main_pw,
    header = TRUE
  )
  suppressMessages(saros.base::setup_access_restrictions(
    remote_basepath = "/var/www",
    local_basepath = site,
    rel_path_base_to_parent_of_user_restricted_folder = "Reports/Mesos",
    local_main_password_path = main_pw,
    universal_usernames = character(),
    log_rounds = 4,
    append_users = FALSE,
    type = "apache"
  ))
  readLines(file.path(site, "Reports", "Mesos", "school_a", ".htaccess"))
}

testthat::test_that("the directive reader sees the reported line", {
  # Guards the guard: the line from the issue must come out as a directive of
  # its own, and comments and blank lines must not.
  testthat::expect_identical(
    htaccess_directives(c(
      "AuthType Basic", "", "# a comment", "  Require valid-user",
      "AddHandler server-parsed .html"
    )),
    c("AuthType", "Require", "AddHandler")
  )
})

testthat::test_that("the per-folder .htaccess holds the access directives and nothing else", {
  lines <- restricted_folder_htaccess()
  directives <- htaccess_directives(lines)

  # Positive control: the file was written and read, and still restricts
  # access. An empty file would satisfy the allowlist below.
  testthat::expect_true(all(access_directives %in% directives))
  testthat::expect_true(any(grepl("school_a", lines, fixed = TRUE)))

  testthat::expect_identical(setdiff(directives, access_directives), character())

  # The reported line by name, so a failure says what came back.
  testthat::expect_false(any(grepl("server-parsed", lines, fixed = TRUE)))
})
