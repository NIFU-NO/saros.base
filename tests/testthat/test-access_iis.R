# setup_access_restrictions(type = "iis") (#374): a web.config in each
# restricted folder, which lets in the Windows or Active Directory accounts of
# the folder. No password store is read, and no password is written.

local_iis_site <- function(folders = c("area1", "area2"), envir = parent.frame()) {
  root <- withr::local_tempdir(.local_envir = envir)
  for (f in folders) dir.create(file.path(root, "_site", "Mesos", f), recursive = TRUE)
  root
}

restrict_iis <- function(root, ...) {
  saros.base::setup_access_restrictions(
    local_basepath = file.path(root, "_site"),
    rel_path_base_to_parent_of_user_restricted_folder = "Mesos",
    type = "iis", ...
  )
}

iis_mapping <- data.frame(
  folder = c("area1", "area2", "area2"),
  username = c("DOM\\anna", "DOM\\bo", "DOM\\cy"),
  stringsAsFactors = FALSE
)

files_under <- function(root) sort(list.files(root, recursive = TRUE, all.files = TRUE))

web_config_lines <- function(users) {
  c(
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?>",
    "<!-- Written by saros.base::setup_access_restrictions(type = \"iis\"). -->",
    "<configuration>",
    "  <system.webServer>",
    "    <security>",
    "      <authorization>",
    "        <clear />",
    paste0("        <add accessType=\"Allow\" users=\"", users, "\" />"),
    "      </authorization>",
    "    </security>",
    "  </system.webServer>",
    "</configuration>"
  )
}

testthat::test_that("type = \"iis\" writes a web.config with the accounts of each folder, and needs no store", {
  root <- local_iis_site()
  res <- withVisible(restrict_iis(root, username_folder_matching_df = iis_mapping, universal_usernames = "DOM\\boss"))

  testthat::expect_identical(files_under(root), c("_site/Mesos/area1/web.config", "_site/Mesos/area2/web.config"))
  testthat::expect_false(res$visible)
  testthat::expect_identical(sort(as.character(fs::path_rel(res$value, root))), files_under(root))

  web <- file.path(root, "_site", "Mesos", c("area1", "area2"), "web.config")
  testthat::expect_identical(readLines(web[1]), web_config_lines("DOM\\anna,DOM\\boss"))
  testthat::expect_identical(readLines(web[2]), web_config_lines("DOM\\bo,DOM\\cy,DOM\\boss"))
  # A line feed alone ends each line, on any platform.
  bytes <- readBin(web[1], "raw", 1e4)
  testthat::expect_false(any(bytes == as.raw(13)))
})

testthat::test_that("type = \"iis\" stops on a password store, before anything is written", {
  root <- local_iis_site()
  testthat::expect_error(
    restrict_iis(root, username_folder_matching_df = iis_mapping, password_store = memory_store(a = "x")),
    "type = \"iis\".{0,5} uses no .{0,5}password_store",
    perl = TRUE
  )
  testthat::expect_identical(files_under(root), character(0))
})

testthat::test_that("with type = \"iis\" only the names the call gives are accounts", {
  # Not the default "admin": it would name whatever account is called so.
  root <- local_iis_site()
  restrict_iis(root, username_folder_matching_df = iis_mapping)
  testthat::expect_identical(
    readLines(file.path(root, "_site", "Mesos", "area1", "web.config"))[8],
    web_config_lines("DOM\\anna")[8]
  )

  # Not the name of a folder either: without a mapping, a folder gets only
  # the universal_usernames the call gives.
  root <- local_iis_site()
  restrict_iis(root, universal_usernames = "DOM\\boss")
  for (f in c("area1", "area2")) {
    testthat::expect_identical(
      readLines(file.path(root, "_site", "Mesos", f, "web.config"))[8],
      web_config_lines("DOM\\boss")[8],
      info = f
    )
  }

  # With neither, no account would get in, which stops the function.
  root <- local_iis_site()
  testthat::expect_error(restrict_iis(root), "No user would have access")
  testthat::expect_identical(files_under(root), character(0))

  # "admin" given by the call is an account like any other.
  root <- local_iis_site()
  restrict_iis(root, universal_usernames = "admin")
  testthat::expect_identical(
    readLines(file.path(root, "_site", "Mesos", "area1", "web.config"))[8],
    web_config_lines("admin")[8]
  )
})

testthat::test_that("type = \"iis\" stops on a name that IIS would read as something else, before anything is written", {
  # "*" lets in every user, "?" anonymous ones, and a comma separates names.
  for (bad in c("*", "?", "DOM\\a,DOM\\b", "x\"y", "a<b", "   ")) {
    root <- local_iis_site()
    mapping <- data.frame(folder = c("area1", "area2"), username = c("DOM\\anna", bad), stringsAsFactors = FALSE)
    testthat::expect_error(
      restrict_iis(root, username_folder_matching_df = mapping),
      "cannot be empty or hold a comma",
      info = bad
    )
    testthat::expect_identical(files_under(root), character(0), info = bad)
  }

  # An ampersand is allowed in a Windows name, and is escaped for XML.
  root <- local_iis_site()
  restrict_iis(root, universal_usernames = "R&D\\eva")
  testthat::expect_identical(
    readLines(file.path(root, "_site", "Mesos", "area1", "web.config"))[8],
    web_config_lines("R&amp;D\\eva")[8]
  )
})

testthat::test_that("type = \"iis\" writes its own web.config again, and stops on one of the site's own", {
  root <- local_iis_site()
  web <- file.path(root, "_site", "Mesos", c("area1", "area2"), "web.config")
  restrict_iis(root, universal_usernames = "DOM\\boss")
  restrict_iis(root, universal_usernames = "DOM\\other")
  testthat::expect_identical(readLines(web[1])[8], web_config_lines("DOM\\other")[8])

  # A web.config that saros.base did not write is left as it is, and no other
  # folder gets a file either.
  root <- local_iis_site()
  web <- file.path(root, "_site", "Mesos", c("area1", "area2"), "web.config")
  own <- c("<?xml version=\"1.0\"?>", "<configuration><system.webServer /></configuration>")
  writeLines(own, web[2])
  testthat::expect_error(
    restrict_iis(root, universal_usernames = "DOM\\boss"),
    "saros.base did not write"
  )
  testthat::expect_identical(readLines(web[2]), own)
  testthat::expect_false(file.exists(web[1]))
})

testthat::test_that("type = \"iis\" takes neither nginx_dir nor create_main_htaccess = TRUE", {
  root <- local_iis_site()
  testthat::expect_error(
    restrict_iis(root, universal_usernames = "DOM\\boss", nginx_dir = file.path(root, "nginx")),
    "nginx_dir.{0,5} is only used with",
    perl = TRUE
  )
  testthat::expect_error(
    restrict_iis(root, universal_usernames = "DOM\\boss", create_main_htaccess = TRUE),
    "create_main_htaccess = TRUE.{0,5} is only used with",
    perl = TRUE
  )
  testthat::expect_identical(files_under(root), character(0))
})
