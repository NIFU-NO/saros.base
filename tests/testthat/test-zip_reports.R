# GH #341. zip_reports() puts the finished reports of a site into zip files.
# What matters: the pages work after unpacking, a file tells which level and
# group it is for, and no report ends up in a zip file, or a place, for others
# than those who may read it.

# zip_site(), zip_project(), zipped(), unzipped() and dead_links() are in
# helper-zip_reports.R; error_text(), read_html() and skip_unless_quarto_renders()
# in helper-render_versions.R.

zip_quietly <- function(...) suppressMessages(saros.base::zip_reports(...))

## Which zip files -------------------------------------------------------------

testthat::test_that("each version gets a zip file of all reports and of each level, by format (#341)", {
  sites <- c(public = zip_site("institution"), internal = zip_site())
  out <- withr::local_tempdir()

  said <- testthat::capture_messages(
    made <- saros.base::zip_reports(sites, out, path = zip_project())
  )
  names <- function(version, levels) {
    c(outer(c("html", "pdf", "docx"), c("all", levels), function(format, level) paste0(version, "/", version, "_", level, "_", format, ".zip")))
  }
  # The public version has no programmes. "never_rendered" is in neither, and
  # "old" is the output of an earlier render in the project.
  expected <- c(names("public", "institution"), names("internal", c("institution", "programme")))
  testthat::expect_setequal(list.files(out, recursive = TRUE), expected)

  testthat::expect_s3_class(made, "data.frame")
  testthat::expect_named(made, c("version", "level", "format", "n_reports", "file"))
  testthat::expect_identical(as.character(fs::path_rel(made$file, saros.base:::path_clean(out))), expected)
  testthat::expect_identical(made$version, rep(c("public", "internal"), c(6, 9)))
  testthat::expect_identical(made$level[1:6], rep(c(NA, "mesos/institution"), each = 3))
  testthat::expect_identical(made$format[1:3], c("html", "pdf", "docx"))
  # Two groups and the indexes; the PDF at the root counts as a report.
  testthat::expect_equal(made$n_reports[1:6], c(4, 3, 2, 3, 2, 2))

  said <- gsub("[[:space:]]+", " ", paste(said, collapse = " "))
  testthat::expect_match(said, "Version \"public\"", fixed = TRUE)
  testthat::expect_match(said, "public_institution_html.zip'?: 3 pages, ")
  testthat::expect_match(said, "public_institution_pdf.zip'?: 2 PDF files, ")
})

testthat::test_that("levels, all_reports and formats choose the zip files (#341)", {
  site <- zip_site()
  out <- withr::local_tempdir()
  # A single site needs no name, and with `levels` no project.
  elsewhere <- withr::local_tempdir()
  zip_quietly(site, out, levels = c("mesos/institution/", "./mesos/programme/HVL"), all_reports = FALSE, formats = "pdf", path = elsewhere)
  testthat::expect_setequal(list.files(out), c("institution_pdf.zip", "HVL_pdf.zip"))
  testthat::expect_identical(zipped(fs::path(out, "HVL_pdf.zip")), "HVL_Nursing_1_Results.pdf")

  # In the project, the level that the folder lies in is known.
  zip_quietly(site, out, levels = "mesos/programme/HVL", all_reports = FALSE, formats = "pdf", path = zip_project())
  testthat::expect_identical(zipped(fs::path(out, "programme_HVL_pdf.zip")), "programme_HVL_Nursing_1_Results.pdf")

  # A name of one's own.
  zip_quietly(site, out, levels = c("l\u00e6resteder" = "mesos/institution"), formats = "docx", path = elsewhere)
  testthat::expect_setequal(list.files(out), c("all_docx.zip", "l\u00e6resteder_docx.zip"))
  testthat::expect_identical(
    zipped(fs::path(out, "l\u00e6resteder_docx.zip")),
    c("l\u00e6resteder_HVL_1_Results.docx", "l\u00e6resteder_UiB_1_Results.docx")
  )

  zip_quietly(site, out, levels = character(), path = elsewhere)
  testthat::expect_setequal(list.files(out), c("all_html.zip", "all_pdf.zip", "all_docx.zip"))
})

testthat::test_that("a format the site does not have gets no zip file, and a warning when asked for (#341)", {
  site <- zip_site()
  fs::file_delete(fs::dir_ls(site, recurse = TRUE, glob = "*.docx"))
  out <- withr::local_tempdir()
  testthat::expect_no_warning(zip_quietly(site, out, path = zip_project()))
  testthat::expect_false(any(grepl("docx", list.files(out))))

  testthat::expect_warning(
    zip_quietly(c(public = site), out, formats = c("html", "docx"), path = zip_project()),
    "Version \"public\" has no \"docx\" files",
    fixed = TRUE
  )
  said <- error_text(zip_quietly(site, out, formats = "docx", path = zip_project()))
  testthat::expect_match(said, "has no \"docx\" files to put in a zip file", fixed = TRUE)
  said <- error_text(zip_quietly(c(a = site, b = site), out, formats = "docx", path = zip_project()))
  testthat::expect_match(said, "have no \"docx\" files to put in a zip file", fixed = TRUE)
})

testthat::test_that("the arguments are checked before anything is written (#341)", {
  site <- zip_site()
  project <- zip_project()
  out <- fs::path(withr::local_tempdir(), "zip")
  stops <- function(message, ...) {
    said <- error_text(zip_quietly(...))
    testthat::expect_match(said, message, fixed = TRUE)
  }
  stops("must give the folder", character(), out)
  stops("must be named by its version", c(site, site), out)
  stops("must be named by its version", c(public = site, site), out)
  stops("letters, digits", c("a/b" = site), out)
  stops("names the version \"public\" more than once", c(public = site, public = site), out)
  stops("does not exist", c(public = fs::path(site, "none")), out)
  stops("must be a folder for the zip files", site, "", path = project)
  stops("`path` must be the folder of the Quarto project", site, out, path = site)
  stops("must be a folder inside the site", site, out, levels = "../mesos")
  stops("must be a folder inside the site", site, out, levels = as.character(fs::path(site, "mesos")))
  stops("must be a folder inside the site", site, out, levels = "")
  stops("\"mesos/none\", which is not in the site", site, out, levels = c("mesos/institution", "mesos/none"))
  # Also on Windows, where the folder exists by this name.
  stops("\"mesos/Institution\", which is not in the site", site, out, levels = "mesos/Institution")
  stops("which is in none of the sites", c(a = site, b = site), out, levels = "mesos/none")
  stops("cannot have any of", site, out, levels = c("a/b" = "mesos/institution"))
  stops("must have different names", site, out, levels = c(all = "mesos/institution"))
  stops("must have different names", site, out, levels = c(a = "mesos/institution", a = "mesos/programme"))
  stops("There is nothing to make", site, out, levels = character(), all_reports = FALSE)
  stops("must be `TRUE` or `FALSE`", site, out, all_reports = NA)
  stops("`formats` must be one of", site, out, formats = "word")
  testthat::expect_false(fs::dir_exists(out))
})

## The pages after unpacking ----------------------------------------------------

testthat::test_that("the pages of a zip file find all they link to and use, once unpacked (#341)", {
  site <- zip_site()
  # The folder links of the test site are what dead_links() finds in it.
  testthat::expect_true(all(dead_links(site) %in% c("./", "../../", "../../../", "../../../../")))
  testthat::expect_gt(length(dead_links(site)), 0L)

  out <- withr::local_tempdir()
  zip_quietly(site, out, formats = "html", path = zip_project())
  for (zip in c("all_html.zip", "institution_html.zip", "programme_html.zip")) {
    folder <- unzipped(fs::path(out, zip))
    testthat::expect_identical(dead_links(folder), character(), info = zip)
    testthat::expect_true(fs::file_exists(fs::path(folder, "site_libs/quarto-html/fonts/icons.woff")), info = zip)
  }
})

testthat::test_that("a zip file of one level has its folder and the files its pages use, and no other reports (#341)", {
  out <- withr::local_tempdir()
  zip_quietly(zip_site(), out, formats = "html", path = zip_project())
  files <- zipped(fs::path(out, "institution_html.zip"))
  outside <- files[!startsWith(files, "mesos/institution/")]
  # The style sheet names another one and the logo. The questionnaire at the
  # root is linked to. "images/unused.png" is not used, and "data.csv" of a
  # programme is linked to but belongs to another level.
  testthat::expect_setequal(outside, c(
    "documents/questionnaire.pdf", "images/logo 1.png", "styles/base.css", "styles/report.css",
    "site_libs/quarto-html/fonts/icons.woff", "site_libs/quarto-nav/quarto-nav.js"
  ))
  testthat::expect_true(all(c(
    "mesos/institution/index.html", "mesos/institution/HVL/1_Results.html", "mesos/institution/HVL/1_Results.pdf",
    "mesos/institution/HVL/data.csv", "mesos/institution/UiB/plot.png"
  ) %in% files))

  # Also when the other level is known from the call alone.
  zip_quietly(zip_site(), out,
    levels = c("mesos/institution", "mesos/programme"),
    formats = "html", path = withr::local_tempdir()
  )
  testthat::expect_setequal(zipped(fs::path(out, "institution_html.zip")), files)
})

testthat::test_that("menu entries that lead outside the zip file are removed, and other links there become text (#341)", {
  site <- zip_site()
  out <- withr::local_tempdir()
  zip_quietly(site, out, formats = "html", path = zip_project())
  page <- "mesos/institution/HVL/1_Results.html"
  before <- read_html(fs::path(site, page))
  after <- read_html(fs::path(unzipped(fs::path(out, "institution_html.zip")), page))

  menus <- function(html) sub(".*(<nav id=\"quarto-sidebar\">.*?</nav>).*", "\\1", html)
  # The whole section of the other level goes, with the groups in it.
  testthat::expect_match(menus(before), "Level programme", fixed = TRUE)
  testthat::expect_no_match(menus(after), "programme", fixed = TRUE)
  for (kept in c("Mesos", "Level institution", "Results mesos/institution/HVL", "Results mesos/institution/UiB")) {
    testthat::expect_match(menus(after), kept, fixed = TRUE)
  }
  count <- function(html, tag) lengths(regmatches(html, gregexpr(tag, html)))
  testthat::expect_identical(count(after, "<li[ >]"), count(after, "</li>"))
  testthat::expect_identical(count(after, "<ul[ >]"), count(after, "</ul>"))
  testthat::expect_identical(count(before, "<li[ >]") - count(after, "<li[ >]"), 8L)

  # The front page, in the top menu, and a link to another site there.
  testthat::expect_no_match(after, ">Home<", fixed = TRUE)
  testthat::expect_no_match(after, "More", fixed = TRUE)
  testthat::expect_match(after, "<a class=\"nav-link\" href=\"https://example.org/\">Elsewhere</a>", fixed = TRUE)
  # The title of the site, the path to the page, and the text of the page.
  testthat::expect_match(after, "<a class=\"navbar-brand\">Survey</a>", fixed = TRUE)
  testthat::expect_match(after, "<li class=\"breadcrumb-item\"><a>Front</a></li>", fixed = TRUE)
  testthat::expect_match(after, paste0("<a href=\"../../../", page, "\">Here</a>"), fixed = TRUE)
  testthat::expect_match(after, "<ul><li>A list in the text, with a link to\n<a class=\"far\">a programme</a>.</li></ul>", fixed = TRUE)
  testthat::expect_match(after, "<a>Data of a programme</a>", fixed = TRUE)
  # The button to the front page goes, and the other one stays.
  testthat::expect_no_match(after, "Previous page", fixed = TRUE)
  testthat::expect_match(after, "class=\"pagination-link\"><span>This page</span></a>", fixed = TRUE)

  # Nothing else is changed: what follows the menus, and the site itself.
  main <- function(html) sub(".*(<a href=\"data.csv\">Data</a>.*?</main>).*", "\\1", html)
  testthat::expect_identical(main(after), main(before))
  testthat::expect_match(after, "<title>Results \u00e6\u00f8\u00e5</title>", fixed = TRUE)
  testthat::expect_identical(read_html(fs::path(site, page)), before)
})

testthat::test_that("the zip file of all reports has the pages as they are, but for links to folders (#341)", {
  site <- zip_site()
  out <- withr::local_tempdir()
  zip_quietly(site, out, formats = "html", path = zip_project())
  folder <- unzipped(fs::path(out, "all_html.zip"))
  for (page in c("index.html", "mesos/programme/HVL/Nursing/1_Results.html")) {
    # Without a web server, a link to a folder shows a list of files.
    expected <- sub("(navbar-brand\" href=\"[./]+)\"", "\\1index.html\"", read_html(fs::path(site, page)))
    testthat::expect_identical(read_html(fs::path(folder, page)), expected, info = page)
  }
})

testthat::test_that("menus built in another way lose their links, and no more (#341)", {
  site <- zip_site()
  page <- fs::path(site, "mesos/institution/HVL/1_Results.html")
  # A list entry that is not closed, which HTML allows.
  html <- sub("</li>", "", read_html(page), fixed = TRUE)
  writeLines(enc2utf8(html), page, useBytes = TRUE)
  out <- withr::local_tempdir()
  zip_quietly(site, out, formats = "html", path = zip_project())
  folder <- unzipped(fs::path(out, "institution_html.zip"))
  after <- read_html(fs::path(folder, "mesos/institution/HVL/1_Results.html"))
  testthat::expect_match(after, "<span class=\"menu-text\">Level programme</span>", fixed = TRUE)
  testthat::expect_identical(dead_links(folder), character())
})

testthat::test_that("a page in UTF-16 goes in as it is (#341)", {
  site <- zip_site()
  page <- "mesos/institution/HVL/old.html"
  bytes <- iconv("<a href=\"../../../index.html\">Front</a>", to = "UTF-16LE", toRaw = TRUE)[[1]]
  writeBin(bytes, as.character(fs::path(site, page)))
  out <- withr::local_tempdir()
  zip_quietly(site, out, formats = "html", path = zip_project())
  folder <- unzipped(fs::path(out, "institution_html.zip"))
  testthat::expect_identical(readBin(fs::path(folder, page), "raw", 1000), bytes)
})

testthat::test_that("the pages of a site that Quarto renders work after unpacking (#341)", {
  skip_unless_quarto_renders()
  project <- withr::local_tempdir()
  put <- function(file, lines) {
    fs::dir_create(fs::path_dir(fs::path(project, file)))
    writeLines(enc2utf8(lines), fs::path(project, file), useBytes = TRUE)
  }
  put("_quarto.yml", c(
    "project:", "  type: website", "website:", "  title: Survey", "  page-navigation: true",
    "  navbar:", "    left:", "      - href: index.qmd", "        text: Home",
    "  sidebar:", "    contents: auto"
  ))
  put("index.qmd", c("---", "title: Front", "---"))
  for (level in c("institution", "programme")) {
    put(paste0("mesos/", level, "/_metadata.yml"), c("params:", paste0("  mesos_var: ", level)))
    put(paste0("mesos/", level, "/index.qmd"), c("---", paste("title: Level", level), "---"))
    put(paste0("mesos/", level, "/H\u00f8g A/1_Results.qmd"), c(
      "---", paste("title: Results", level), "---", "", "::: {.panel-tabset}", "## One", "one", "## Two", "two", ":::"
    ))
  }
  quarto::quarto_render(project, as_job = FALSE, quiet = TRUE)

  site <- fs::path(project, "_site")
  page <- "mesos/institution/H\u00f8g A/1_Results.html"
  # What is to be changed is there.
  testthat::expect_match(read_html(fs::path(site, page)), "Results programme", fixed = TRUE)
  testthat::expect_match(read_html(fs::path(site, page)), ">Home<", fixed = TRUE)

  out <- withr::local_tempdir()
  zip_quietly(site, out, path = project)
  testthat::expect_setequal(list.files(out), c("all_html.zip", "institution_html.zip", "programme_html.zip"))
  for (zip in list.files(out)) {
    testthat::expect_identical(dead_links(unzipped(fs::path(out, zip))), character(), info = zip)
  }
  folder <- unzipped(fs::path(out, "institution_html.zip"))
  html <- read_html(fs::path(folder, page))
  testthat::expect_no_match(gsub("<link[^>]*>", "", html), "programme", fixed = TRUE)
  testthat::expect_no_match(html, ">Home<", fixed = TRUE)
  # Quarto 1.11 gives the name of a section an `id`.
  testthat::expect_match(html, "<span class=\"menu-text\"[^>]*>Level institution</span>")
  testthat::expect_true(all(c("bootstrap", "quarto-html", "quarto-nav") %in% list.files(fs::path(folder, "site_libs"))))
})

## PDF and Word files ----------------------------------------------------------

testthat::test_that("PDF and Word files lie in one folder, named by level, group and chapter (#341)", {
  site <- zip_site()
  out <- withr::local_tempdir()
  zip_quietly(site, out, path = zip_project())
  # Neither the figure named by a hash, nor the one in `1_Results_files`.
  institutions <- c("institution_HVL_1_Results.pdf", "institution_UiB_1_Results.pdf")
  programmes <- c("programme_HVL_Nursing_1_Results.pdf", "programme_UiB_Nursing_1_Results.pdf")
  testthat::expect_identical(zipped(fs::path(out, "institution_pdf.zip")), institutions)
  testthat::expect_identical(zipped(fs::path(out, "programme_pdf.zip")), programmes)
  testthat::expect_setequal(zipped(fs::path(out, "all_pdf.zip")), c(institutions, programmes, "documents_questionnaire.pdf"))
  testthat::expect_identical(zipped(fs::path(out, "institution_docx.zip")), sub("pdf$", "docx", institutions))

  # The right file under each name.
  folder <- unzipped(fs::path(out, "all_pdf.zip"))
  testthat::expect_identical(readLines(fs::path(folder, "institution_UiB_1_Results.pdf")), "PDF mesos/institution/UiB")
  testthat::expect_identical(readLines(fs::path(folder, "programme_HVL_Nursing_1_Results.pdf")), "PDF mesos/programme/HVL/Nursing")
})

testthat::test_that("no two reports get the same name (#341)", {
  names <- function(files, folders = character(), known = folders) {
    saros.base:::report_names(files, list(folders = folders, known = known))
  }
  testthat::expect_identical(
    names(c("2024/uni/A/1.pdf", "2025/uni/A/1.pdf", "2025/uni/B/1.pdf"), c(uni = "2024/uni", uni_2 = "2025/uni")),
    c("uni_A_1.pdf", "uni_2_A_1.pdf", "uni_2_B_1.pdf")
  )
  # `a_b/c` and `a/b_c`, told apart by a number.
  testthat::expect_identical(names(c("m/a_b/c.pdf", "m/a/b_c.pdf"), c(m = "m")), c("m_a_b_c.pdf", "m_a_b_c_2.pdf"))
  # On Windows, names that differ in case are the same.
  testthat::expect_identical(names(c("m/a/C.pdf", "m/A_c.pdf"), c(m = "m")), c("m_a_C.pdf", "m_A_c_2.pdf"))

  labels <- saros.base:::level_labels
  known <- c("x/uni", "y/uni", "mesos/programme")
  testthat::expect_identical(labels(known, known), c("x_uni", "y_uni", "programme"))
  testthat::expect_identical(labels(c("mesos/programme/HVL/Bergen", "other/place"), known), c("programme_HVL_Bergen", "place"))
  # "all" is the name of the zip file with all reports.
  testthat::expect_identical(labels("mesos/all", "mesos/all"), "mesos_all")
})

## Who can have the files ------------------------------------------------------

testthat::test_that("the files for the web server stay out of the zip files (#341)", {
  site <- zip_site()
  out <- withr::local_tempdir()
  zip_quietly(site, out, path = zip_project())
  files <- basename(unlist(lapply(fs::dir_ls(out, glob = "*.zip"), zipped)))
  testthat::expect_true("1_Results.html" %in% files)
  server <- c(
    ".htaccess", ".htpasswd", "web.config", "_headers", ".saros-version",
    "search.json", "listings.json", "sitemap.xml"
  )
  testthat::expect_true(all(server %in% list.files(site, recursive = TRUE, all.files = TRUE) |
    server %in% basename(list.files(site, recursive = TRUE, all.files = TRUE))))
  testthat::expect_identical(intersect(files, server), character())
})

testthat::test_that("zip files are never put in a site (#341)", {
  public <- zip_site()
  internal <- zip_site()
  before <- list.files(c(public, internal), recursive = TRUE, all.files = TRUE)
  stops <- function(output_dir, sites = c(public = public, internal = internal)) {
    said <- error_text(zip_quietly(sites, output_dir, path = zip_project()))
    testthat::expect_match(said, "which lies in the site", fixed = TRUE)
  }
  stops(public)
  stops(fs::path(internal, "downloads", "zip"))
  # The folder of the version is the site itself.
  parent <- withr::local_tempdir()
  fs::dir_copy(public, fs::path(parent, "public"))
  stops(parent, c(public = as.character(fs::path(parent, "public"))))
  # A site that is not named in the call: one of render_versions(), and one of
  # Quarto itself.
  of_quarto <- zip_site()
  fs::file_delete(fs::path(of_quarto, ".saros-version"))
  stops(fs::path(of_quarto, "zip"), c(internal = internal))
  of_versions <- zip_site()
  fs::dir_delete(fs::path(of_versions, "site_libs"))
  stops(fs::path(of_versions, "zip"), c(internal = internal))
  # One that is named, and has nothing of either.
  plain <- real_path(withr::local_tempdir())
  writeLines("PDF", fs::path(plain, "1_Results.pdf"))
  stops(fs::path(plain, "zip"), c(public = plain))
  testthat::expect_identical(list.files(c(public, internal), recursive = TRUE, all.files = TRUE), before)

  # Beside a site is fine.
  testthat::expect_no_error(zip_quietly(c(public = as.character(fs::path(parent, "public"))), fs::path(parent, "zip"), path = zip_project()))
})

testthat::test_that("a site is recognised when the path to it begins with `~` (#341)", {
  site <- zip_site()
  through_home <- file.path("~", fs::path_rel(site, path.expand("~")))
  # On Windows, the home folder can be on another drive than the site.
  testthat::skip_if(!fs::dir_exists(path.expand(through_home)), "no path from the home folder to the test site")
  # The check alone, which writes nothing: a file would land in the home folder.
  check <- saros.base:::check_zip_folders
  said <- error_text(check(file.path(through_home, "zip"), c(public = site), "public_all_html.zip"))
  testthat::expect_match(said, "which lies in the site", fixed = TRUE)
  testthat::expect_identical(unname(saros.base:::check_zip_sites(c(public = through_home))), site)
})

testthat::test_that("a new call replaces the zip files of the last one, and leaves other files alone (#341)", {
  site <- zip_site()
  out <- withr::local_tempdir()
  project <- zip_project()
  zip_quietly(c(public = site), out, path = project)
  writeLines("mine", fs::path(out, "public", "notes.txt"))
  writeLines("mine", fs::path(out, "public", "public_mine_html.zip"))

  # The public version no longer has the programmes, nor one institution.
  fs::dir_delete(fs::path(site, c("mesos/programme", "mesos/institution/UiB")))
  said <- paste(testthat::capture_messages(saros.base::zip_reports(c(public = site), out, path = project)), collapse = " ")
  testthat::expect_match(gsub("[[:space:]]+", " ", said), "Deleted 3 zip files of an earlier call", fixed = TRUE)
  testthat::expect_setequal(list.files(fs::path(out, "public")), c(
    paste0("public_", rep(c("all", "institution"), each = 3), "_", c("html", "pdf", "docx"), ".zip"),
    "notes.txt", "public_mine_html.zip"
  ))
  testthat::expect_identical(zipped(fs::path(out, "public", "public_institution_pdf.zip")), "institution_HVL_1_Results.pdf")
  testthat::expect_identical(readLines(fs::path(out, "public", "public_mine_html.zip")), "mine")

  # A file with the name of a new one, that the function did not make.
  said <- error_text(zip_quietly(c(public = site), out, levels = c(mine = "mesos/institution"), path = project))
  testthat::expect_match(said, "public_mine_html.zip', which `zip_reports()` did not make", fixed = TRUE)
  testthat::expect_identical(readLines(fs::path(out, "public", "public_mine_html.zip")), "mine")
  # The list of files names no file elsewhere.
  writeLines(c("../notes.zip", "public_all_pdf.zip", "a line"), fs::path(out, "public", ".saros-zips"))
  testthat::expect_identical(saros.base:::listed_zips(fs::path(out, "public")), "public_all_pdf.zip")
})

testthat::test_that("render_versions() does not copy the zip files in a project (#341)", {
  project <- withr::local_tempdir()
  zip_quietly(c(public = zip_site()), fs::path(project, "zip"), path = zip_project())
  writeLines("mine", fs::path(project, "zip", "public", "mine.zip"))
  copy <- fs::path(withr::local_tempdir(), "copy")
  saros.base:::copy_project_except(project, copy, character())
  testthat::expect_setequal(list.files(copy, recursive = TRUE, all.files = TRUE), c("zip/public/mine.zip", "zip/public/.saros-zips"))
})

## Links -----------------------------------------------------------------------

testthat::test_that("a link on a page is taken to the file it leads to (#341)", {
  expected <- c(
    "x.csv" = "m/i/H/x.csv",
    "./x.csv?v=1#top" = "m/i/H/x.csv",
    "../../../index.html" = "index.html",
    "../../../" = "",
    ".." = "m/i",
    "." = "m/i/H",
    "a/" = "m/i/H/a",
    "a//b/./../c.html" = "m/i/H/a/c.html",
    "../H%C3%B8g%20A/1.html" = "m/i/H\u00f8g A/1.html",
    "../H\u00f8g A/1.html" = "m/i/H\u00f8g A/1.html",
    # Quarto on Windows.
    "../../..\\doc/x.csv" = "doc/x.csv",
    "a&amp;b.html" = "m/i/H/a&b.html",
    "100%25.html" = "m/i/H/100%.html",
    # Out of the site, to another site, or on the same page.
    "../../../../up.html" = NA,
    "https://example.org/a.html" = NA,
    "//example.org/a.html" = NA,
    "mailto:a@b.no" = NA,
    "/a.html" = NA,
    "#top" = NA,
    "?a=1" = NA
  )
  testthat::expect_identical(saros.base:::resolve_links(names(expected), "m/i/H"), unname(expected))
  testthat::expect_identical(saros.base:::resolve_links(c("a.html", "./", "../a.html"), "."), c("a.html", "", NA))
  testthat::expect_identical(saros.base:::resolve_links(character(), "."), character())
  # fs::path_norm() makes "a" of the first.
  testthat::expect_identical(saros.base:::shorten_path(c("a/..", "a/b/../../", "a/../../x")), c("", "", "../x"))
})
