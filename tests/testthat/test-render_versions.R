# GH #336. render_versions() renders each version of a report, a Quarto
# profile, in a fresh copy of the project, and copies only its output to the
# folder of the version. Quarto shares `_freeze` between profiles, and the
# chapters write files next to themselves, so rendering the versions in place
# lets one version show the results of another.

# A small website. Its first page prints the profile it is rendered with, and
# writes and links a data file named by it, as saros::make_link() writes one
# named by its data next to the page. The internal profile puts a banner on
# every page. g/A and g/B stand for the folders of two mesos groups.
versions_project <- function(index_extra = character()) {
  project <- withr::local_tempdir(.local_envir = parent.frame())
  writeLines(c(
    "project:",
    "  type: website",
    "execute:",
    "  freeze: auto",
    "website:",
    "  title: Versions"
  ), fs::path(project, "_quarto.yml"))
  writeLines(c(
    "website:",
    "  announcement:",
    "    content: \"Internal version\"",
    "    dismissable: false"
  ), fs::path(project, "_quarto-internal.yml"))
  writeLines(c(
    "---",
    "title: Report",
    "---",
    "",
    "```{r}",
    "#| results: asis",
    "version <- Sys.getenv('QUARTO_PROFILE')",
    index_extra,
    "data_file <- paste0('data-', version, '.csv')",
    "writeLines('x', data_file)",
    "cat('VERSION-', version, '-END\\n\\n[data](', data_file, ')\\n', sep = '')",
    "```"
  ), fs::path(project, "index.qmd"))
  for (group in c("A", "B")) {
    fs::dir_create(fs::path(project, "g", group))
    writeLines(c("---", paste("title: Group", group), "---", "", paste("Page of group", group)), fs::path(project, "g", group, "index.qmd"))
  }
  project
}

files_in <- function(folder) {
  sort(as.character(fs::path_rel(fs::dir_ls(folder, recurse = TRUE, all = TRUE, type = "file"), folder)))
}

read_html <- function(file) paste(readLines(file, warn = FALSE), collapse = "\n")

error_text <- function(expr) {
  err <- testthat::expect_error(expr)
  gsub("[[:space:]]+", " ", conditionMessage(err))
}

skip_unless_quarto_renders <- function() {
  testthat::skip_on_cran()
  testthat::skip_if_not_installed("quarto")
  testthat::skip_if_not_installed("rmarkdown")
  path <- tryCatch(quarto::quarto_path(), error = function(e) NULL)
  testthat::skip_if(is.null(path) || !nzchar(path), "Quarto CLI not found")
}

## Checks before anything is rendered ------------------------------------------

testthat::test_that("the arguments are checked before anything is rendered or written (#336)", {
  project <- versions_project()
  out <- withr::local_tempdir()
  public <- fs::path(out, "public")

  said <- error_text(saros.base::render_versions(fs::path(project, "g"), c(public = public)))
  testthat::expect_match(said, "so it is not the folder of a Quarto project", fixed = TRUE)

  said <- error_text(saros.base::render_versions(project, public))
  testthat::expect_match(said, "must be named by its version", fixed = TRUE)

  said <- error_text(saros.base::render_versions(project, c("public,internal" = public)))
  testthat::expect_match(said, "letters, digits", fixed = TRUE)

  said <- error_text(saros.base::render_versions(project, c(public = public, public = fs::path(out, "other"))))
  testthat::expect_match(said, "names the version \"public\" more than once", fixed = TRUE)

  said <- error_text(saros.base::render_versions(project, c(public = public, internal = public)))
  testthat::expect_match(said, "have the same folder", fixed = TRUE)

  for (holder in c(project, fs::path_dir(project))) {
    said <- error_text(saros.base::render_versions(project, c(public = holder)))
    testthat::expect_match(said, "holds the project", fixed = TRUE)
  }

  said <- error_text(saros.base::render_versions(project, c(public = public, internal = fs::path(public, "internal"))))
  testthat::expect_match(said, "lies in the folder of version \"public\"", fixed = TRUE)

  said <- error_text(saros.base::render_versions(project, c(public = public), leave_out = list(publik = "g/B")))
  testthat::expect_match(said, "names \"publik\", which is not a version", fixed = TRUE)

  for (folder in c("../g", ".", fs::path(project, "g"))) {
    said <- error_text(saros.base::render_versions(project, c(public = public), leave_out = list(public = folder)))
    testthat::expect_match(said, "must be a folder of the project", fixed = TRUE, info = folder)
  }
  said <- error_text(saros.base::render_versions(project, c(public = public), leave_out = list(public = "g/C")))
  testthat::expect_match(said, "is not in", fixed = TRUE)

  said <- error_text(saros.base::render_versions(project, c(public = public), quiet = "yes"))
  testthat::expect_match(said, "must be `TRUE` or `FALSE`", fixed = TRUE)

  # A folder with other contents is not replaced.
  fs::dir_create(public)
  writeLines("keep", fs::path(public, "notes.txt"))
  said <- error_text(saros.base::render_versions(project, c(public = public)))
  testthat::expect_match(said, "is not empty, and was not written by `render_versions()`", fixed = TRUE)
  # Nor one that holds another version.
  writeLines("internal", fs::path(public, ".saros-version"))
  said <- error_text(saros.base::render_versions(project, c(public = public)))
  testthat::expect_match(said, "holds the version \"internal\"", fixed = TRUE)

  # Nothing was written: the folder is as it was, and the project too.
  testthat::expect_identical(files_in(public), c(".saros-version", "notes.txt"))
  testthat::expect_identical(files_in(project), sort(c("_quarto-internal.yml", "_quarto.yml", "g/A/index.qmd", "g/B/index.qmd", "index.qmd")))
})

## Rendering -----------------------------------------------------------------

testthat::test_that("each version shows its own results and files only, also when the project holds those of another (#336)", {
  skip_unless_quarto_renders()
  project <- versions_project()
  # Rendered in place with the internal profile first: `_freeze` and the data
  # file of the page now hold the internal results.
  quarto::quarto_render(input = as.character(project), profile = "internal", as_job = FALSE, quiet = TRUE)
  testthat::expect_true(fs::dir_exists(fs::path(project, "_freeze")))
  testthat::expect_true(fs::file_exists(fs::path(project, "data-internal.csv")))
  source_files <- files_in(project)

  out <- withr::local_tempdir()
  folders <- c(public = fs::path(out, "public"), internal = fs::path(out, "sites", "internal"))
  # A profile set in the session, as inside a render, does not reach the
  # public version: Quarto takes `--profile` over it.
  withr::local_envvar(QUARTO_PROFILE = "internal")
  returned <- suppressMessages(saros.base::render_versions(project, folders, leave_out = list(public = "g/B")))
  testthat::expect_identical(names(returned), c("public", "internal"))

  public <- files_in(folders[["public"]])
  internal <- files_in(folders[["internal"]])
  # Positive control: both rendered, with their pages.
  testthat::expect_true(all(c("index.html", "g/A/index.html") %in% public))
  testthat::expect_true(all(c("index.html", "g/A/index.html", "g/B/index.html") %in% internal))

  public_index <- read_html(fs::path(folders[["public"]], "index.html"))
  internal_index <- read_html(fs::path(folders[["internal"]], "index.html"))
  testthat::expect_match(public_index, "VERSION-public-END", fixed = TRUE)
  testthat::expect_match(internal_index, "VERSION-internal-END", fixed = TRUE)
  # Nothing of the internal version in the public folder: not its results, its
  # banner or its data file, and nothing of `_freeze`.
  testthat::expect_true("data-public.csv" %in% public)
  testthat::expect_false("data-internal.csv" %in% public)
  testthat::expect_false(any(grepl("_freeze", public, fixed = TRUE)))
  for (file in public[grepl("[.](html|json)$", public)]) {
    testthat::expect_false(grepl("VERSION-internal|Internal version|data-internal", read_html(fs::path(folders[["public"]], file))), info = file)
  }
  # The internal version, with its banner and its own data file.
  testthat::expect_match(internal_index, "Internal version", fixed = TRUE)
  testthat::expect_true("data-internal.csv" %in% internal)
  testthat::expect_false("data-public.csv" %in% internal)

  # Group B is left out of the public version only.
  testthat::expect_false(any(startsWith(public, "g/B/")))
  testthat::expect_false(grepl("Group B", read_html(fs::path(folders[["public"]], "search.json")), fixed = TRUE))

  # Each folder is marked with its version.
  testthat::expect_identical(readLines(fs::path(folders[["public"]], ".saros-version"), n = 1L), "public")
  testthat::expect_identical(readLines(fs::path(folders[["internal"]], ".saros-version"), n = 1L), "internal")

  # The project is as it was.
  testthat::expect_identical(files_in(project), source_files)

  # Again, with group A left out too: its pages go from the public folder. A
  # file of setup_access_restrictions() goes with the folder, and the call
  # says so.
  writeLines("Require valid-user", fs::path(folders[["public"]], "g", "A", ".htaccess"))
  said <- testthat::expect_warning(
    suppressMessages(saros.base::render_versions(project, folders, leave_out = list(public = c("g/A", "g/B"))))
  )
  said <- gsub("[[:space:]]+", " ", conditionMessage(said))
  testthat::expect_match(said, "version \"public\" held 1 file of `setup_access_restrictions()`", fixed = TRUE)
  testthat::expect_match(said, "g/A/.htaccess", fixed = TRUE)
  testthat::expect_match(said, "again before the folder is published", fixed = TRUE)
  public <- files_in(folders[["public"]])
  testthat::expect_true("index.html" %in% public)
  testthat::expect_false(any(startsWith(public, "g/")))
  testthat::expect_true("g/A/index.html" %in% files_in(folders[["internal"]]))
})

testthat::test_that("a version that cannot be rendered stops the call, and no folder is changed (#336)", {
  skip_unless_quarto_renders()
  project <- versions_project(index_extra = "if (version == 'broken') stop('This version cannot be rendered.')")
  out <- withr::local_tempdir()
  public <- fs::path(out, "public")
  suppressMessages(saros.base::render_versions(project, c(public = public)))
  # A file that only an unchanged folder still has.
  writeLines("still here", fs::path(public, "sentinel.txt"))

  said <- error_text(suppressMessages(saros.base::render_versions(project, c(public = public, broken = fs::path(out, "broken")))))
  testthat::expect_match(said, "Version \"broken\" could not be rendered", fixed = TRUE)
  testthat::expect_true(fs::file_exists(fs::path(public, "sentinel.txt")))
  testthat::expect_false(fs::dir_exists(fs::path(out, "broken")))
})

testthat::test_that("a project that is not rendered into one folder inside it stops (#336)", {
  skip_unless_quarto_renders()
  out <- withr::local_tempdir()

  plain <- withr::local_tempdir()
  writeLines(c("project:", "  type: default"), fs::path(plain, "_quarto.yml"))
  writeLines(c("---", "title: Page", "---", "", "Text."), fs::path(plain, "index.qmd"))
  said <- error_text(saros.base::render_versions(plain, c(public = fs::path(out, "public"))))
  testthat::expect_match(said, "renders version \"public\" next to its sources", fixed = TRUE)

  project <- versions_project()
  writeLines(c("project:", "  output-dir: ../elsewhere"), fs::path(project, "_quarto-public.yml"))
  said <- error_text(saros.base::render_versions(project, c(public = fs::path(out, "public"))))
  testthat::expect_match(said, "which is not a folder inside it", fixed = TRUE)
  testthat::expect_false(fs::dir_exists(fs::path(out, "public")))
})

## The output folder, read from the project files (#400) ---------------------

# A project with the files given as `name = lines`, and its pages.
config_project <- function(files, pages = "index.qmd") {
  project <- withr::local_tempdir(.local_envir = parent.frame())
  for (name in names(files)) writeLines(files[[name]], fs::path(project, name))
  for (page in pages) writeLines(c("---", "title: Page", "---", "", "Text."), fs::path(project, page))
  project
}

output_dir_configs <- function() {
  list(
    website = list(`_quarto.yml` = c("project:", "  type: website")),
    website_dirs = list(
      `_quarto.yml` = c("project:", "  type: website", "  output-dir: docs"),
      `_quarto-internal.yml` = c("project:", "  output-dir: docs-internal")
    ),
    yaml_files = list(
      `_quarto.yaml` = c("project:", "  type: website"),
      `_quarto-public.yaml` = c("project:", "  output-dir: out/public")
    ),
    both_extensions = list(
      `_quarto.yml` = c("project:", "  type: website", "  output-dir: from-yml"),
      `_quarto.yaml` = c("project:", "  type: website", "  output-dir: from-yaml"),
      `_quarto-public.yml` = c("project:", "  output-dir: public-yml"),
      `_quarto-public.yaml` = c("project:", "  output-dir: public-yaml")
    ),
    book = list(
      `_quarto.yml` = c("project:", "  type: book", "book:", "  title: Book", "  chapters:", "    - index.qmd"),
      `_quarto-internal.yml` = c("project:", "  output-dir: _book-internal")
    ),
    default_with_dir = list(`_quarto.yml` = c("project:", "  type: default", "  output-dir: out"))
  )
}

testthat::test_that("the output folder of a version is read from _quarto.yml and the file of its profile (#400)", {
  configs <- output_dir_configs()
  site_dir <- function(project, version) {
    as.character(fs::path_rel(saros.base:::versions_site_dir(project, version), project))
  }
  expected <- list(
    website = c(public = "_site", internal = "_site"),
    website_dirs = c(public = "docs", internal = "docs-internal"),
    yaml_files = c(public = "out/public", internal = "_site"),
    both_extensions = c(public = "public-yml", internal = "from-yml"),
    book = c(public = "_book", internal = "_book-internal"),
    default_with_dir = c(public = "out", internal = "out")
  )
  for (name in names(configs)) {
    project <- config_project(configs[[name]])
    for (version in c("public", "internal")) {
      testthat::expect_identical(site_dir(project, version), expected[[name]][[version]], info = paste(name, version))
    }
  }

  # A type whose folder is not known, such as one from a Quarto extension,
  # stops unless output-dir is set.
  project <- config_project(list(`_quarto.yml` = c("project:", "  type: myext")))
  said <- error_text(saros.base:::versions_site_dir(project, "public"))
  testthat::expect_match(said, "does not know which folder a project of `type: myext` renders to", fixed = TRUE)
  writeLines(c("project:", "  type: myext", "  output-dir: built"), fs::path(project, "_quarto.yml"))
  testthat::expect_identical(site_dir(project, "public"), "built")

  # An absolute output-dir is taken as it is, and must be inside the project.
  elsewhere <- withr::local_tempdir()
  project <- config_project(list(
    `_quarto.yml` = c("project:", "  type: website"),
    `_quarto-public.yml` = c("project:", paste0("  output-dir: '", elsewhere, "'"))
  ))
  said <- error_text(saros.base:::versions_site_dir(project, "public"))
  testthat::expect_match(said, "which is not a folder inside it", fixed = TRUE)
  writeLines(c("project:", paste0("  output-dir: '", fs::path(project, "built"), "'")), fs::path(project, "_quarto-public.yml"))
  testthat::expect_identical(site_dir(project, "public"), "built")

  # A file that cannot be read.
  project <- config_project(list(`_quarto.yml` = c("project:", "  type: website"), `_quarto-public.yml` = "project: [unclosed"))
  said <- error_text(saros.base:::versions_site_dir(project, "public"))
  testthat::expect_match(said, "_quarto-public.yml' of", fixed = TRUE)
  testthat::expect_match(said, "could not be read", fixed = TRUE)
})

testthat::test_that("the output folder read is the one Quarto reports, where quarto inspect can read the project (#400)", {
  skip_unless_quarto_renders()
  configs <- output_dir_configs()
  for (name in names(configs)) {
    project <- config_project(configs[[name]])
    for (version in c("public", "internal")) {
      inspected <- quarto::quarto_inspect(input = as.character(project), profile = version)
      by_quarto <- inspected$config$project[["output-dir"]]
      # Positive control: Quarto names a folder for each of them.
      testthat::expect_true(is.character(by_quarto) && nzchar(by_quarto), info = paste(name, version))
      testthat::expect_identical(
        saros.base:::versions_site_dir(project, version),
        as.character(fs::path_norm(fs::path(project, by_quarto))),
        info = paste(name, version)
      )
    }
  }
})

testthat::test_that("a project set up by setup_mesos() renders, also into the output-dir of a profile (#400)", {
  skip_unless_quarto_renders()
  project <- withr::local_tempdir()
  writeLines(c("project:", "  type: website", "website:", "  title: Groups"), fs::path(project, "_quarto.yml"))
  writeLines(c("project:", "  output-dir: _site-internal"), fs::path(project, "_quarto-internal.yml"))
  writeLines(c("---", "title: Home", "---", "", "Home."), fs::path(project, "index.qmd"))
  writeLines(c("---", "title: Chapter", "---", "", "Text of the chapter."), fs::path(project, "_chapter.qmd"))
  suppressMessages(saros.base::setup_mesos(
    main_directory = project,
    files_to_process = fs::path(project, "_chapter.qmd"),
    mesos_df = list(school = data.frame(school = c("Ashby", "Brook"))),
    read_syntax_pattern = NULL,
    read_syntax_replacement = NULL
  ))
  # Positive control: the include in the stub of the mesos variable that
  # quarto inspect resolves from the wrong folder.
  testthat::expect_identical(readLines(fs::path(project, "school", "_chapter.qmd")), "{{< include \"../../_chapter.qmd\" >}}")
  source_files <- files_in(project)

  out <- withr::local_tempdir()
  folders <- c(public = fs::path(out, "public"), internal = fs::path(out, "internal"))
  suppressMessages(saros.base::render_versions(project, folders, leave_out = list(public = "school/Brook")))
  testthat::expect_match(read_html(fs::path(folders[["public"]], "school", "Ashby", "chapter.html")), "Text of the chapter", fixed = TRUE)
  testthat::expect_false(fs::dir_exists(fs::path(folders[["public"]], "school", "Brook")))
  # The internal version was rendered into _site-internal of its copy, and
  # found there.
  testthat::expect_match(read_html(fs::path(folders[["internal"]], "school", "Brook", "chapter.html")), "Text of the chapter", fixed = TRUE)
  testthat::expect_identical(files_in(project), source_files)
})
