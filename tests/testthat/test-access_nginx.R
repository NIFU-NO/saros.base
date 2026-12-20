# setup_access_restrictions(type = "nginx") (#285): a configuration and a
# password file for each restricted folder, written to `nginx_dir`, outside
# the site. That the server asks for the passwords was checked with nginx
# 1.24 on Linux; these tests check the files.

local_nginx_site <- function(folders = c("school_a", "school_b"), envir = parent.frame()) {
  root <- withr::local_tempdir(.local_envir = envir)
  for (f in folders) dir.create(file.path(root, "_site", "Reports", "Mesos", f), recursive = TRUE)
  root
}

nginx_passwords <- c(school_a = "pw-a", school_b = "pw-b", admin = "pw-admin")

restrict_nginx <- function(root, ..., store = do.call(memory_store, as.list(nginx_passwords))) {
  saros.base::setup_access_restrictions(
    local_basepath = file.path(root, "_site"),
    rel_path_base_to_parent_of_user_restricted_folder = "Reports/Mesos",
    password_store = store, log_rounds = 4, append_users = FALSE, type = "nginx", ...
  )
}

# Every file under `root`. The site holds folders and no files.
files_under <- function(root) list.files(root, recursive = TRUE, all.files = TRUE)

testthat::test_that("type = \"nginx\" writes a configuration and a password file for each folder, outside the site", {
  root <- local_nginx_site()
  restrict_nginx(root, nginx_dir = file.path(root, "nginx"))
  testthat::expect_setequal(files_under(root), c(
    "nginx/saros_access.conf",
    "nginx/Reports/Mesos/school_a.htpasswd",
    "nginx/Reports/Mesos/school_b.htpasswd"
  ))

  conf <- readLines(file.path(root, "nginx", "saros_access.conf"))
  testthat::expect_match(conf[1:2], "^# ")
  testthat::expect_identical(conf[-(1:2)], c(
    'location ^~ "/Reports/Mesos/school_a/" {',
    '    auth_basic "Saros-report access: school_a";',
    '    auth_basic_user_file "/etc/nginx/saros/Reports/Mesos/school_a.htpasswd";',
    "}",
    'location ^~ "/Reports/Mesos/school_b/" {',
    '    auth_basic "Saros-report access: school_b";',
    '    auth_basic_user_file "/etc/nginx/saros/Reports/Mesos/school_b.htpasswd";',
    "}"
  ))

  # Each password file holds the users of its folder, with bcrypt hashes of
  # their passwords in the store.
  for (folder in c("school_a", "school_b")) {
    lines <- readLines(file.path(root, "nginx", "Reports", "Mesos", paste0(folder, ".htpasswd")))
    users <- sub(":.*", "", lines)
    hashes <- sub("^[^:]*:", "", lines)
    testthat::expect_setequal(users, c(folder, "admin"))
    testthat::expect_match(hashes, "^\\$2[aby]\\$")
    testthat::expect_true(all(mapply(bcrypt::checkpw, nginx_passwords[users], hashes)), info = folder)
  }
})

testthat::test_that("the files for nginx end each line with a line feed alone, and are UTF-8", {
  name <- intToUtf8(c(115, 107, 111, 108, 101, 0xE5)) # "skole" with a ring above the last letter
  root <- local_nginx_site(name)
  store <- do.call(memory_store, rlang::set_names(list("pw", "pw-admin"), c(name, "admin")))
  restrict_nginx(root, nginx_dir = file.path(root, "nginx"), store = store)

  conf_file <- file.path(root, "nginx", "saros_access.conf")
  password_file <- file.path(root, "nginx", "Reports", "Mesos", paste0(name, ".htpasswd"))
  for (file in c(conf_file, password_file)) {
    bytes <- readBin(file, "raw", file.size(file))
    testthat::expect_true(length(bytes) > 0, info = file)
    testthat::expect_false(as.raw(13) %in% bytes, info = file)
    testthat::expect_identical(bytes[length(bytes)], as.raw(10), info = file)
  }
  text <- rawToChar(readBin(conf_file, "raw", file.size(conf_file)))
  Encoding(text) <- "UTF-8"
  testthat::expect_match(text, paste0('location ^~ "/Reports/Mesos/', name, '/" {'), fixed = TRUE)
  testthat::expect_match(text, paste0("/etc/nginx/saros/Reports/Mesos/", name, ".htpasswd"), fixed = TRUE)
})

testthat::test_that("`nginx_server_dir` is the folder that the configuration reads the password files from", {
  cases <- c(
    "/srv/saros" = "/srv/saros/",
    "/srv/saros/" = "/srv/saros/",
    "/srv/my saros//" = "/srv/my saros/",
    "/" = "/"
  )
  for (dir in names(cases)) {
    root <- local_nginx_site()
    restrict_nginx(root, nginx_dir = file.path(root, "nginx"), nginx_server_dir = dir)
    conf <- readLines(file.path(root, "nginx", "saros_access.conf"))
    testthat::expect_true(
      paste0('    auth_basic_user_file "', cases[[dir]], 'Reports/Mesos/school_a.htpasswd";') %in% conf,
      info = dir
    )
  }
})

testthat::test_that("`nginx_dir` has to be given with type = \"nginx\", and only then, and each stop comes before anything is written", {
  root <- local_nginx_site()
  err <- testthat::expect_error(restrict_nginx(root), "needs `nginx_dir`")
  testthat::expect_identical(files_under(root), character(0))
  for (dir in list(NA_character_, "", c("a", "b"), 1)) {
    testthat::expect_error(restrict_nginx(root, nginx_dir = dir), "`nginx_dir` must be a string", info = deparse(dir))
  }
  testthat::expect_identical(files_under(root), character(0))

  for (type in c("apache", "netlify")) {
    root <- local_nginx_site()
    testthat::expect_error(saros.base::setup_access_restrictions(
      local_basepath = file.path(root, "_site"),
      rel_path_base_to_parent_of_user_restricted_folder = "Reports/Mesos",
      password_store = do.call(memory_store, as.list(nginx_passwords)),
      log_rounds = 4, append_users = FALSE, type = type, nginx_dir = file.path(root, "nginx")
    ), "only used with `type = \"nginx\"`", info = type)
    testthat::expect_identical(files_under(root), character(0), info = type)
  }
})

testthat::test_that("`nginx_dir` inside the site stops before anything is written", {
  root <- local_nginx_site()
  site <- file.path(root, "_site")
  inside <- c(
    site,
    file.path(site, "nginx"),
    file.path(site, "Reports", "..", "nginx"),
    paste0(site, "/"),
    if (.Platform$OS.type == "windows") toupper(file.path(site, "nginx"))
  )
  for (dir in inside) {
    err <- testthat::expect_error(restrict_nginx(root, nginx_dir = dir), "must be outside `local_basepath`", info = dir)
    testthat::expect_match(gsub("\\s+", " ", conditionMessage(err)), "published with the site", fixed = TRUE)
    testthat::expect_identical(files_under(root), character(0), info = dir)
  }

  # Positive control: a folder next to the site, whose name starts as the
  # name of the site does, is outside it.
  restrict_nginx(root, nginx_dir = paste0(site, "_nginx"))
  testthat::expect_true(file.exists(file.path(paste0(site, "_nginx"), "saros_access.conf")))
})

testthat::test_that("what nginx would read as part of its syntax stops before anything is written", {
  for (dir in c('/etc/nginx/"saros', "/etc/nginx/$host", "C:\\nginx\\saros", "/etc/nginx/sa\nros")) {
    root <- local_nginx_site()
    testthat::expect_error(
      restrict_nginx(root, nginx_dir = file.path(root, "nginx"), nginx_server_dir = dir),
      "`nginx_server_dir` cannot hold", info = dir
    )
    testthat::expect_identical(files_under(root), character(0), info = dir)
  }
  for (dir in list(NA_character_, "", c("/a", "/b"))) {
    root <- local_nginx_site()
    testthat::expect_error(
      restrict_nginx(root, nginx_dir = file.path(root, "nginx"), nginx_server_dir = dir),
      "`nginx_server_dir` must be a string", info = deparse(dir)
    )
  }

  # A `$` in the name of a restricted folder.
  root <- local_nginx_site(c("school_a", "school$b"))
  store <- do.call(memory_store, rlang::set_names(list("a", "b", "c"), c("school_a", "school$b", "admin")))
  err <- testthat::expect_error(
    restrict_nginx(root, nginx_dir = file.path(root, "nginx"), store = store),
    "The path of a restricted folder cannot hold"
  )
  testthat::expect_match(conditionMessage(err), "Reports/Mesos/school$b", fixed = TRUE)
  testthat::expect_identical(files_under(root), character(0))
})
