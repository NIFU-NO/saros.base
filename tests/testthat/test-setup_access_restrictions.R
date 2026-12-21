testthat::test_that("refer_password_store", {
  session <- memory_session(test = "test")
  if (interactive()) {
    saros.base:::refer_password_store(session, usernames = "test2", append_users = TRUE, password_input = "prompt") |>
      testthat::expect_equal(expected = NULL)
  }
  saros.base:::refer_password_store(session, usernames = "test3", append_users = TRUE, password_input = "12") |>
    testthat::expect_type("character")
})

testthat::test_that("refer_password_store vectorization works with multiple users", {
  session <- memory_session(user1 = "pass1", user2 = "pass2", user3 = "pass3")

  # Test retrieving multiple existing users at once
  result <- saros.base:::refer_password_store(
    session,
    usernames = c("user1", "user2", "user3")
  )

  testthat::expect_type(result, "character")
  testthat::expect_length(result, 3)
  testthat::expect_named(result, c("user1", "user2", "user3"))

  # Test retrieving a subset of users
  result_subset <- saros.base:::refer_password_store(
    session,
    usernames = c("user2", "user3")
  )

  testthat::expect_type(result_subset, "character")
  testthat::expect_length(result_subset, 2)
  testthat::expect_named(result_subset, c("user2", "user3"))

  # Test single user (still works)
  result_single <- saros.base:::refer_password_store(
    session,
    usernames = "user1"
  )

  testthat::expect_type(result_single, "character")
  testthat::expect_length(result_single, 1)
  testthat::expect_named(result_single, "user1")
})

testthat::test_that("refer_password_store handles missing users correctly", {
  store <- memory_store(existing1 = "pass1", existing2 = "pass2")
  session <- saros.base:::password_session(store)

  # Test error when user not found and append_users = FALSE
  testthat::expect_error(
    saros.base:::refer_password_store(
      session,
      usernames = "nonexistent",
      append_users = FALSE
    ),
    "Unable to find password"
  )

  # Test appending new user with generated password
  result <- saros.base:::refer_password_store(
    session,
    usernames = "newuser",
    append_users = TRUE,
    password_input = "8"
  )

  testthat::expect_type(result, "character")
  testthat::expect_length(result, 1)
  testthat::expect_named(result, "newuser")

  # Verify the user was actually added to the store, with the password hashed
  added <- memory_users(store)
  testthat::expect_true("newuser" %in% added$username)
  testthat::expect_true(bcrypt::checkpw(added$password[added$username == "newuser"], result[["newuser"]]))
})

testthat::test_that("setup_access_restrictions validates arguments correctly", {
  testthat::skip_if_not_installed("fs")

  # Test that invalid username_folder_matching_df is rejected
  temp_base <- tempdir()
  test_dir <- file.path(temp_base, "test_validate", paste0("run_", as.integer(Sys.time())))
  local_base <- file.path(test_dir, "_site")

  dir.create(local_base, recursive = TRUE, showWarnings = FALSE)
  on.exit(unlink(test_dir, recursive = TRUE), add = TRUE)

  # Invalid dataframe - wrong columns
  bad_df <- data.frame(wrong = "col1", names = "col2")

  testthat::expect_error(
    setup_access_restrictions(
      remote_basepath = "/home",
      local_basepath = local_base,
      rel_path_base_to_parent_of_user_restricted_folder = "test",
      password_store = memory_store(),
      username_folder_matching_df = bad_df,
      type = "netlify"
    ),
    "username_folder_matching_df"
  )

  # Not a dataframe
  testthat::expect_error(
    setup_access_restrictions(
      remote_basepath = "/home",
      local_basepath = local_base,
      rel_path_base_to_parent_of_user_restricted_folder = "test",
      password_store = memory_store(),
      username_folder_matching_df = list(a = 1, b = 2),
      type = "netlify"
    ),
    "username_folder_matching_df"
  )
})


testthat::test_that("setup_access_restrictions creates netlify _headers file", {
  testthat::skip_if_not_installed("fs")
  
  # Setup
  temp_base <- tempdir()
  test_dir <- file.path(temp_base, "test_netlify", paste0("run_", as.integer(Sys.time())))
  local_base <- file.path(test_dir, "_site")
  rel_path <- "secure"
  abs_path <- file.path(local_base, rel_path)
  
  dir.create(file.path(abs_path, "folder1"), recursive = TRUE, showWarnings = FALSE)
  
  # Create password file
  password_store <- saros.base:::password_store_memory(
    usernames = c("folder1", "admin"),
    passwords = c("pass1", "adminpass")
  )
  
  on.exit(unlink(test_dir, recursive = TRUE), add = TRUE)
  
  # Run with netlify type - function returns NULL
  setup_access_restrictions(
    remote_basepath = "/home",
    local_basepath = local_base,
    rel_path_base_to_parent_of_user_restricted_folder = rel_path,
    password_store = password_store,
    username_folder_matching_df = NULL,
    universal_usernames = "admin",
    log_rounds = 4,
    append_users = FALSE,
    password_input = "8",
    type = "netlify"
  )
  
  # Check _headers file was created
  headers_file <- file.path(local_base, "_headers")
  testthat::expect_true(file.exists(headers_file))
})

testthat::test_that("setup_access_restrictions creates apache .htaccess files", {
  testthat::skip_if_not_installed("fs")
  
  # Setup
  temp_base <- tempdir()
  test_dir <- file.path(temp_base, "test_apache", paste0("run_", as.integer(Sys.time())))
  local_base <- file.path(test_dir, "_site")
  rel_path <- "secure"
  abs_path <- file.path(local_base, rel_path)
  
  dir.create(file.path(abs_path, "folder1"), recursive = TRUE, showWarnings = FALSE)
  
  # Create password file
  password_store <- saros.base:::password_store_memory(
    usernames = c("folder1", "admin"),
    passwords = c("pass1", "adminpass")
  )
  
  on.exit(unlink(test_dir, recursive = TRUE), add = TRUE)
  
  # Run with apache type
  result <- setup_access_restrictions(
    remote_basepath = "/var/www",
    local_basepath = local_base,
    rel_path_base_to_parent_of_user_restricted_folder = rel_path,
    password_store = password_store,
    username_folder_matching_df = NULL,
    universal_usernames = "admin",
    log_rounds = 4,
    append_users = FALSE,
    password_input = "8",
    type = "apache"
  )
  
  # Check .htaccess file was created
  htaccess_file <- file.path(abs_path, "folder1", ".htaccess")
  testthat::expect_true(file.exists(htaccess_file))
  
  # Check .htpasswd file was created
  htpasswd_file <- file.path(abs_path, "folder1", ".htpasswd")
  testthat::expect_true(file.exists(htpasswd_file))
})

testthat::test_that("setup_access_restrictions writes the files of one server per call (#375)", {
  test_dir <- withr::local_tempdir()
  local_base <- file.path(test_dir, "_site")
  rel_path <- "protected"
  abs_path <- file.path(local_base, rel_path)
  dir.create(file.path(abs_path, "area1"), recursive = TRUE)

  password_store <- saros.base:::password_store_memory(
    usernames = c("area1", "admin"),
    passwords = c("pass1", "adminpass")
  )
  restrict <- function(type) {
    setup_access_restrictions(
      remote_basepath = "/home",
      local_basepath = local_base,
      rel_path_base_to_parent_of_user_restricted_folder = rel_path,
      password_store = password_store,
      username_folder_matching_df = NULL,
      universal_usernames = "admin",
      log_rounds = 4,
      append_users = FALSE,
      password_input = "8",
      type = type
    )
  }
  headers_file <- file.path(local_base, "_headers")
  htaccess_file <- file.path(abs_path, "area1", ".htaccess")

  # Both at once, as the 1.x default had it, stops and writes neither.
  testthat::expect_error(restrict(c("netlify", "apache")), "`type` must name one server")
  testthat::expect_false(file.exists(headers_file))
  testthat::expect_false(file.exists(htaccess_file))

  # One call per server writes that server's files.
  restrict("netlify")
  testthat::expect_true(file.exists(headers_file))
  testthat::expect_false(file.exists(htaccess_file))
  restrict("apache")
  testthat::expect_true(file.exists(htaccess_file))
})

testthat::test_that("setup_access_restrictions handles multiple rel_paths", {
  testthat::skip_if_not_installed("fs")
  
  # Setup
  temp_base <- tempdir()
  test_dir <- file.path(temp_base, "test_multipaths", paste0("run_", as.integer(Sys.time())))
  local_base <- file.path(test_dir, "_site")
  rel_path1 <- "project_a"
  rel_path2 <- "project_b"
  
  dir.create(file.path(local_base, rel_path1, "folder1"), recursive = TRUE, showWarnings = FALSE)
  dir.create(file.path(local_base, rel_path2, "folder2"), recursive = TRUE, showWarnings = FALSE)
  
  # Create password file
  password_store <- saros.base:::password_store_memory(
    usernames = c("folder1", "folder2", "admin"),
    passwords = c("p1", "p2", "adm")
  )
  
  on.exit(unlink(test_dir, recursive = TRUE), add = TRUE)
  
  # Run with multiple paths
  result <- setup_access_restrictions(
    remote_basepath = "/home",
    local_basepath = local_base,
    rel_path_base_to_parent_of_user_restricted_folder = c(rel_path1, rel_path2),
    password_store = password_store,
    username_folder_matching_df = NULL,
    universal_usernames = "admin",
    log_rounds = 4,
    append_users = FALSE,
    password_input = "8",
    type = "netlify"
  )
  
  # Check _headers contains both paths
  headers_file <- file.path(local_base, "_headers")
  testthat::expect_true(file.exists(headers_file))
  
  content <- readLines(headers_file)
  testthat::expect_true(any(grepl("folder1", content)))
  testthat::expect_true(any(grepl("folder2", content)))
})

testthat::test_that("setup_access_restrictions removes only trailing slashes from remote_basepath (#351)", {
  test_dir <- withr::local_tempdir()
  local_base <- file.path(test_dir, "_site")
  rel_path <- "test"
  dir.create(file.path(local_base, rel_path, "folder1"), recursive = TRUE)

  password_store <- saros.base:::password_store_memory(
    usernames = c("folder1", "admin"),
    passwords = c("p1", "adm")
  )

  auth_user_file <- function(remote_basepath) {
    setup_access_restrictions(
      remote_basepath = remote_basepath,
      local_basepath = local_base,
      rel_path_base_to_parent_of_user_restricted_folder = rel_path,
      password_store = password_store,
      username_folder_matching_df = NULL,
      universal_usernames = "admin",
      log_rounds = 4,
      append_users = FALSE,
      password_input = "8",
      type = "apache"
    )
    content <- readLines(file.path(local_base, rel_path, "folder1", ".htaccess"))
    grep("^AuthUserFile", content, value = TRUE)
  }

  # Each spelling of a remote folder, and the path the .htaccess should name.
  cases <- c(
    "/var/www/site" = "/var/www/site/test/folder1/.htpasswd",
    "/var/www/site/" = "/var/www/site/test/folder1/.htpasswd",
    "/home" = "/home/test/folder1/.htpasswd",
    "/home/" = "/home/test/folder1/.htpasswd",
    "/home//" = "/home/test/folder1/.htpasswd",
    "/" = "/test/folder1/.htpasswd"
  )
  for (remote in names(cases)) {
    testthat::expect_identical(
      auth_user_file(remote),
      paste0('AuthUserFile "', cases[[remote]], '"'),
      label = remote
    )
  }
})

# What setup_access_restrictions() returns (#387), and create_main_htaccess
# with a type other than apache (#388). Each site has two restricted folders
# and no files, so every file under `root` afterwards was written by the call.

local_access_site <- function(envir = parent.frame()) {
  root <- withr::local_tempdir(.local_envir = envir)
  for (f in c("area1", "area2")) dir.create(file.path(root, "_site", "protected", f), recursive = TRUE)
  root
}

restrict_site <- function(root, type, ...) {
  setup_access_restrictions(
    remote_basepath = "/home",
    local_basepath = file.path(root, "_site"),
    rel_path_base_to_parent_of_user_restricted_folder = "protected",
    password_store = saros.base:::password_store_memory(
      usernames = c("area1", "area2", "admin"),
      passwords = c("p1", "p2", "pa")
    ),
    universal_usernames = "admin", log_rounds = 4, append_users = FALSE,
    password_input = "8", type = type, ...
  )
}

files_in_root <- function(root) sort(list.files(root, recursive = TRUE, all.files = TRUE))

testthat::test_that("setup_access_restrictions() returns, invisibly, the paths of the files it wrote (#387)", {
  expected <- list(
    netlify = "_site/_headers",
    apache = c(
      "_site/protected/area1/.htaccess", "_site/protected/area1/.htpasswd",
      "_site/protected/area2/.htaccess", "_site/protected/area2/.htpasswd"
    ),
    nginx = c("nginx/protected/area1.htpasswd", "nginx/protected/area2.htpasswd", "nginx/saros_access.conf")
  )
  for (type in names(expected)) {
    root <- local_access_site()
    extra <- if (type == "nginx") list(nginx_dir = file.path(root, "nginx")) else list()
    res <- withVisible(do.call(restrict_site, c(list(root, type), extra)))
    testthat::expect_false(res$visible, label = type)
    testthat::expect_type(res$value, "character")
    testthat::expect_true(all(file.exists(res$value)), label = type)
    returned <- sort(as.character(fs::path_rel(res$value, root)))
    testthat::expect_identical(returned, sort(expected[[type]]), label = type)
    # The paths returned are all the call wrote.
    testthat::expect_identical(returned, files_in_root(root), label = type)
  }

  # With create_main_htaccess = TRUE, the main .htaccess as well.
  root <- local_access_site()
  out <- suppressMessages(restrict_site(root, "apache", create_main_htaccess = TRUE))
  returned <- sort(as.character(fs::path_rel(out, root)))
  testthat::expect_identical(returned, sort(c(expected$apache, "_site/.htaccess")))
  testthat::expect_identical(returned, files_in_root(root))
})

testthat::test_that("create_main_htaccess = TRUE stops with a type other than apache, before anything is written (#388)", {
  for (type in c("netlify", "nginx")) {
    root <- local_access_site()
    extra <- if (type == "nginx") list(nginx_dir = file.path(root, "nginx")) else list()
    testthat::expect_error(
      do.call(restrict_site, c(list(root, type, create_main_htaccess = TRUE), extra)),
      regexp = "(?s)create_main_htaccess = TRUE.{0,5} is only used with .{0,5}type = \"apache\".*saros\\.base@v1",
      perl = TRUE
    )
    testthat::expect_identical(files_in_root(root), character(0), label = type)

    # FALSE, its default, is fine with any type (positive control).
    root <- local_access_site()
    testthat::expect_gt(length(do.call(restrict_site, c(list(root, type, create_main_htaccess = FALSE), extra))), 0)
  }
})
