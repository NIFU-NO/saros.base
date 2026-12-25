# The pages of the mesos groups and the search of a Quarto website.
#
# setup_mesos() and setup_mesos_structure() write `search: false` to the
# _metadata.yml of the folder of each mesos variable and of each group, unless
# `search = TRUE`. setup_access_restrictions() takes the pages in the folders
# that it restricts out of `search.json` after rendering.

# A folder with one source file, set up for two groups by one of the functions.
local_mesos_site <- function(fn, ..., envir = parent.frame()) {
  root <- withr::local_tempdir(.local_envir = envir)
  writeLines(c("---", "title: Chapter", "---", "", "Text of the group page."), file.path(root, "_ch.qmd"))
  groups <- list(data.frame(f_uni = c("Uni A", "Uni B")))
  run_search_setup(fn, root, groups, ...)
  root
}

run_search_setup <- function(fn, root, groups, ...) {
  suppressMessages(if (fn == "setup_mesos") {
    saros.base::setup_mesos(
      main_directory = root, files_to_process = file.path(root, "_ch.qmd"), mesos_df = groups, ...
    )
  } else {
    saros.base::setup_mesos_structure(
      main_directory = root, files_to_process = file.path(root, "_ch.qmd"), mesos_groups = groups, ...
    )
  })
}

metadata_files <- function(root) {
  c(
    file.path(root, "f_uni", "_metadata.yml"),
    file.path(root, "f_uni", c("Uni_A", "Uni_B"), "_metadata.yml")
  )
}

testthat::test_that("the folders of the mesos variables and groups leave their pages out of the search", {
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    root <- local_mesos_site(fn)
    files <- metadata_files(root)
    testthat::expect_true(all(file.exists(files)), info = fn)
    for (file in files) {
      # `false`, not `no`: Quarto reads YAML 1.2, where `no` is a string.
      testthat::expect_true("search: false" %in% readLines(file), info = paste(fn, file))
      testthat::expect_false(isTRUE(yaml::read_yaml(file)$search), info = paste(fn, file))
    }
    # The other keys are kept.
    testthat::expect_identical(
      yaml::read_yaml(files[1])$params, list(mesos_var = "f_uni", mesos_var_pretty = "f_uni"),
      info = fn
    )
    group <- yaml::read_yaml(files[2])
    testthat::expect_identical(group$params, list(mesos_group = "Uni A"), info = fn)
    testthat::expect_identical(group$title, "Uni A", info = fn)
    testthat::expect_identical(group$subtitle, paste(basename(root), "f_uni", "Uni A", sep = " - "), info = fn)
    testthat::expect_identical(names(group), c("params", "title", "subtitle", "search"), info = fn)
  }
})

testthat::test_that("`search = TRUE` keeps the pages in the search, also after an earlier run", {
  for (fn in c("setup_mesos", "setup_mesos_structure")) {
    root <- local_mesos_site(fn)
    # Positive control: the first run wrote the setting.
    testthat::expect_true("search: false" %in% readLines(metadata_files(root)[1]), info = fn)

    run_search_setup(fn, root, list(data.frame(f_uni = c("Uni A", "Uni B"))), search = TRUE)
    for (file in metadata_files(root)) {
      testthat::expect_false(any(grepl("search", readLines(file))), info = paste(fn, file))
      testthat::expect_true("params" %in% names(yaml::read_yaml(file)), info = paste(fn, file))
    }
    testthat::expect_error(
      run_search_setup(fn, root, list(data.frame(f_uni = "Uni A")), search = NA),
      "must be TRUE or FALSE"
    )
  }
})

testthat::test_that("Quarto leaves the pages of the groups out of the site search", {
  testthat::skip_on_cran()
  testthat::skip_if_not_installed("quarto")
  testthat::skip_if_not_installed("jsonlite")
  testthat::skip_if(is.null(quarto::quarto_path()), "Quarto is not installed")
  local_package_under_test()

  render_search <- function(search) {
    root <- local_mesos_site("setup_mesos", search = search, envir = parent.frame())
    writeLines(c("project:", "  type: website", "website:", "  title: Site"), file.path(root, "_quarto.yml"))
    writeLines(c("---", "title: Home", "---", "", "Text of the home page."), file.path(root, "index.qmd"))
    withr::with_dir(root, quarto::quarto_render(as_job = FALSE, quiet = TRUE))
    jsonlite::read_json(file.path(root, "_site", "search.json"), simplifyVector = TRUE)
  }

  kept_out <- render_search(search = FALSE)
  testthat::expect_false(any(grepl("^f_uni/", kept_out$href)))
  # Positive controls: the search has the home page, and with `search = TRUE`
  # the pages of both groups.
  testthat::expect_true(any(grepl("Text of the home page", kept_out$text, fixed = TRUE)))
  kept_in <- render_search(search = TRUE)
  testthat::expect_true(all(c("f_uni/Uni_A/ch.html", "f_uni/Uni_B/ch.html") %in% kept_in$href))
})

# A rendered site with a search, and the folders that setup_access_restrictions()
# restricts: A and B in `parent`, which is Mesos unless the top of the site ("").
local_site_with_search <- function(hrefs, parent = "Mesos", envir = parent.frame()) {
  root <- withr::local_tempdir(.local_envir = envir)
  site <- file.path(root, "_site")
  folder <- if (nzchar(parent)) file.path(site, parent) else site
  dir.create(file.path(folder, "A"), recursive = TRUE)
  dir.create(file.path(folder, "B"))
  entries <- lapply(hrefs, function(href) {
    list(
      objectID = href, href = href, title = "T", section = "",
      text = "Text \u00e6 \"quoted\"", crumbs = list("One")
    )
  })
  jsonlite::write_json(entries, file.path(site, "search.json"), auto_unbox = TRUE, pretty = TRUE)
  root
}

restrict <- function(root, type = "netlify", rel_path = "Mesos") {
  args <- list(
    remote_basepath = "/home", local_basepath = file.path(root, "_site"),
    rel_path_base_to_parent_of_user_restricted_folder = rel_path,
    universal_usernames = "admin", type = type,
    nginx_dir = if (type == "nginx") file.path(root, "nginx")
  )
  # With "iis" the server checks the accounts, and no store is given (#374).
  if (type != "iis") {
    args <- c(args, list(
      password_store = memory_store(A = "a", B = "b", admin = "c"),
      log_rounds = 4, append_users = FALSE, password_input = "8"
    ))
  }
  do.call(saros.base::setup_access_restrictions, args)
}

testthat::test_that("setup_access_restrictions() takes the restricted pages out of the site search", {
  testthat::skip_if_not_installed("jsonlite")
  hrefs <- c(
    "index.html", "Mesos/index.html", "Mesos/A/ch.html", "Mesos/A/ch.html#sec-one",
    "Mesos/B/ch.html", "Other/A/ch.html", "MesosOther/A/ch.html"
  )
  for (type in c("netlify", "apache", "nginx", "iis")) {
    root <- local_site_with_search(hrefs)
    search_file <- file.path(root, "_site", "search.json")
    before <- jsonlite::read_json(search_file, simplifyVector = FALSE)
    testthat::expect_warning(restrict(root, type), "Took 3 entries", info = type)
    after <- jsonlite::read_json(search_file, simplifyVector = FALSE)
    # The other entries are kept as they were.
    testthat::expect_identical(after, before[!grepl("^Mesos/[AB]/", hrefs)], info = type)
    # A second run finds nothing more to take out.
    testthat::expect_no_warning(restrict(root, type))
  }

  # The parent folder can be written in other ways. A backslash separates
  # folders only on Windows: elsewhere `Mesos\` names a folder that is not there.
  for (rel_path in c("./Mesos/", "Mesos/.", "./Mesos/./", if (.Platform$OS.type == "windows") "Mesos\\")) {
    root <- local_site_with_search(hrefs)
    testthat::expect_warning(restrict(root, rel_path = rel_path), "Took 3 entries", info = rel_path)
  }

  # With `.` the restricted folders are the folders at the top of the site.
  top_hrefs <- c("index.html", "about.html", "A/ch.html", "A/ch.html#sec-one", "B/ch.html")
  for (rel_path in c(".", "./")) {
    root <- local_site_with_search(top_hrefs, parent = "")
    search_file <- file.path(root, "_site", "search.json")
    testthat::expect_warning(restrict(root, rel_path = rel_path), "Took 3 entries", info = rel_path)
    left <- vapply(jsonlite::read_json(search_file), function(.x) .x$href, character(1))
    testthat::expect_identical(left, c("index.html", "about.html"), info = rel_path)
  }

  # Without a search there is nothing to do.
  root <- local_site_with_search(hrefs)
  unlink(file.path(root, "_site", "search.json"))
  testthat::expect_no_warning(restrict(root))
  testthat::expect_false(file.exists(file.path(root, "_site", "search.json")))
})

testthat::test_that("without jsonlite setup_access_restrictions() warns and leaves the search alone", {
  testthat::skip_if_not_installed("jsonlite")
  testthat::local_mocked_bindings(has_jsonlite = function() FALSE)

  root <- local_site_with_search(c("index.html", "Mesos/A/ch.html"))
  search_file <- file.path(root, "_site", "search.json")
  before <- readLines(search_file)
  testthat::expect_warning(restrict(root), "lists pages in the restricted folders")
  testthat::expect_identical(readLines(search_file), before)

  # No warning when the search lists none of them.
  root <- local_site_with_search(c("index.html", "Mesos/index.html"))
  testthat::expect_no_warning(restrict(root))
})
