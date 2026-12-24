# For test-zip_reports.R.

# A finished website with two levels, and the project it was rendered from. The
# menus are built as Quarto 1.9 builds them. test-zip_reports.R also zips a site
# that Quarto renders, which notices when Quarto builds them in another way.
#
#   mesos/institution/{HVL,UiB}/1_Results.{html,pdf,docx}
#   mesos/programme/{HVL,UiB}/Nursing/1_Results.{html,pdf,docx}
zip_site <- function(levels = c("institution", "programme"), .local_envir = parent.frame()) {
  site <- withr::local_tempdir(.local_envir = .local_envir)
  put <- function(file, lines) {
    fs::dir_create(fs::path_dir(fs::path(site, file)))
    writeLines(enc2utf8(lines), fs::path(site, file), useBytes = TRUE)
  }
  groups <- c(
    if ("institution" %in% levels) c("mesos/institution/HVL", "mesos/institution/UiB"),
    if ("programme" %in% levels) c("mesos/programme/HVL/Nursing", "mesos/programme/UiB/Nursing")
  )
  pages <- c(paste0(groups, "/1_Results.html"), paste0("mesos/", levels, "/index.html"), "index.html")
  for (page in pages) {
    put(page, zip_page_html(page, groups, levels))
  }
  for (group in groups) {
    put(paste0(group, "/1_Results.pdf"), paste("PDF", group))
    put(paste0(group, "/1_Results.docx"), paste("Word", group))
    put(paste0(group, "/data.csv"), group)
    put(paste0(group, "/plot.png"), group)
    # As saros::make_link() names its files, and as Quarto keeps figures.
    put(paste0(group, "/0123456789abcdef0123456789abcdef.pdf"), "a figure")
    put(paste0(group, "/1_Results_files/figure-pdf/fig-1.pdf"), "a figure")
  }
  put("site_libs/quarto-nav/quarto-nav.js", "// menus")
  put("site_libs/quarto-html/fonts/icons.woff", "icons")
  put("styles/report.css", "@import 'base.css'; .logo { background: url(\"../images/logo%201.png\"); }")
  put("styles/base.css", "body { color: black; }")
  put("images/logo 1.png", "logo")
  put("images/unused.png", "unused")
  put("documents/questionnaire.pdf", "questionnaire")
  # What only a web server uses.
  put("search.json", "[]")
  put("listings.json", "[]")
  put("sitemap.xml", "<urlset/>")
  put(".saros-version", "public")
  put("_headers", "")
  for (level in levels) {
    put(paste0("mesos/", level, "/web.config"), "")
    put(paste0("mesos/", level, "/.htaccess"), "")
    put(paste0("mesos/", level, "/.htpasswd"), "user:hash")
  }
  real_path(site)
}

zip_page_html <- function(page, groups, levels) {
  up <- strrep("../", lengths(strsplit(page, "/", fixed = TRUE)) - 1L)
  if (!nzchar(up)) up <- "./"
  entry <- function(file, text) {
    c(
      "<li class=\"sidebar-item\">", "  <div class=\"sidebar-item-container\"> ",
      sprintf("  <a href=\"%s%s\" class=\"sidebar-item-text sidebar-link\">", up, file),
      sprintf(" <span class=\"menu-text\">%s</span></a>", text), "  </div>", "</li>"
    )
  }
  section <- function(text, below, file = NULL) {
    c(
      "<li class=\"sidebar-item sidebar-item-section\">", "  <div class=\"sidebar-item-container\"> ",
      if (is.null(file)) {
        "  <a class=\"sidebar-item-text sidebar-link text-start\" data-bs-toggle=\"collapse\" data-bs-target=\"#s\">"
      } else {
        sprintf("  <a href=\"%s%s\" class=\"sidebar-item-text sidebar-link\">", up, file)
      },
      sprintf(" <span class=\"menu-text\">%s</span></a>", text),
      "  <a class=\"sidebar-item-toggle text-start\" data-bs-toggle=\"collapse\" aria-label=\"a > b\"></a>",
      "  </div>", "<ul class=\"collapse list-unstyled sidebar-section\">", below, "</ul>", "</li>"
    )
  }
  menu <- lapply(levels, function(level) {
    of_level <- groups[startsWith(groups, paste0("mesos/", level, "/"))]
    section(paste("Level", level), file = paste0("mesos/", level, "/index.html"), below = unlist(lapply(of_level, function(group) {
      section(paste("Group", group), entry(paste0(group, "/1_Results.html"), paste("Results", group)))
    })))
  })
  c(
    "<!DOCTYPE html>", "<html><head>", "<title>Results \u00e6\u00f8\u00e5</title>",
    sprintf("<link rel=\"next\" href=\"%smesos/programme/index.html\">", up),
    sprintf("<link href=\"%sstyles/report.css\" rel=\"stylesheet\">", up),
    sprintf("<script src=\"%ssite_libs/quarto-nav/quarto-nav.js\"></script>", up),
    "</head><body>",
    sprintf("<header><nav class=\"navbar\"><a class=\"navbar-brand\" href=\"%s\">Survey</a>", up), "<ul class=\"navbar-nav\">",
    sprintf("<li class=\"nav-item\"><a class=\"nav-link\" href=\"%sindex.html\">Home</a></li>", up),
    "<li class=\"nav-item\"><a class=\"nav-link\" href=\"https://example.org/\">Elsewhere</a></li>",
    "<li class=\"nav-item dropdown\"><a class=\"nav-link dropdown-toggle\" href=\"#\">More</a><ul class=\"dropdown-menu\">",
    sprintf("<li><a class=\"dropdown-item\" href=\"%smesos/programme/index.html\">Below more</a></li></ul></li>", up),
    "</ul></nav>",
    "<nav class=\"quarto-secondary-nav\"><nav class=\"quarto-page-breadcrumbs\"><ol class=\"breadcrumb\">",
    sprintf("<li class=\"breadcrumb-item\"><a href=\"%sindex.html\">Front</a></li>", up),
    sprintf("<li class=\"breadcrumb-item\"><a href=\"%s%s\">Here</a></li>", up, page),
    "</ol></nav></nav></header>",
    "<nav id=\"quarto-sidebar\"><ul>", section("Mesos", unlist(menu)), "</ul></nav>",
    "<main>",
    "<ul><li>A list in the text, with a link to",
    sprintf("<a class=\"far\" href=\"%smesos/programme/HVL/Nursing/1_Results.html#top\">a programme</a>.</li></ul>", up),
    sprintf("<p><a href=\"%sdocuments/questionnaire.pdf\">Questionnaire</a>", up),
    sprintf("<a href=\"%smesos/programme/HVL/Nursing/data.csv\">Data of a programme</a></p>", up),
    if (page %in% paste0(groups, "/1_Results.html")) {
      c("<a href=\"data.csv\">Data</a> <img src=\"plot.png\"> <a href='1_Results.pdf'>PDF</a> <a href=\"#top\">Top</a>")
    },
    "</main>",
    "<nav class=\"page-navigation\"><div class=\"nav-page nav-page-previous\">",
    sprintf("<a href=\"%sindex.html\" class=\"pagination-link\"><i class=\"bi\"></i> <span>Previous page</span></a>", up),
    "</div><div class=\"nav-page nav-page-next\">",
    sprintf("<a href=\"%s%s\" class=\"pagination-link\"><span>This page</span></a>", up, page),
    "</div></nav>",
    "</body></html>"
  )
}

# The project the site was rendered from, as setup_mesos() leaves it.
zip_project <- function(.local_envir = parent.frame()) {
  project <- withr::local_tempdir(.local_envir = .local_envir)
  put <- function(file, lines) {
    fs::dir_create(fs::path_dir(fs::path(project, file)))
    writeLines(lines, fs::path(project, file))
  }
  put("_quarto.yml", c("project:", "  type: website"))
  for (level in c("institution", "programme", "never_rendered")) {
    put(paste0("mesos/", level, "/_metadata.yml"), c("params:", paste0("  mesos_var: ", level), "search: false"))
    put(paste0("mesos/", level, "/HVL/_metadata.yml"), c("params:", "  mesos_group: HVL"))
  }
  # Output that lies in the project.
  put("_site/mesos/old/_metadata.yml", c("params:", "  mesos_var: old"))
  real_path(project)
}

real_path <- function(path) normalizePath(path, winslash = "/")

zipped <- function(zip) sort(zip::zip_list(zip)$filename)

unzipped <- function(zip, .local_envir = parent.frame()) {
  folder <- withr::local_tempdir(.local_envir = .local_envir)
  zip::unzip(zip, exdir = folder)
  real_path(folder)
}

# Every link and source in the pages of a folder that leads to no file.
dead_links <- function(folder) {
  pages <- list.files(folder, pattern = "\\.html$", recursive = TRUE, full.names = TRUE)
  pages <- pages[!grepl("site_libs", pages)]
  as.character(unlist(lapply(pages, function(page) {
    html <- read_html(page)
    html <- gsub("<link[^>]*rel=\"(next|prev)\"[^>]*>", "", html)
    links <- unlist(regmatches(html, gregexpr("\\s(href|src)=(\"[^\"]*\"|'[^']*')", html)))
    links <- gsub("^\\s(href|src)=.|.$", "", links)
    links <- sub("[?#].*$", "", links[!grepl("^([a-z]+:|#|//)", links)])
    links <- unique(links[nzchar(links)])
    file <- file.path(dirname(page), vapply(links, utils::URLdecode, character(1)))
    # A folder opens as a list of files.
    links[!file.exists(file) | dir.exists(file)]
  })))
}
