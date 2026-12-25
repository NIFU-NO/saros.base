# Shared by test-render_versions.R and test-render_groups.R.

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
  local_package_under_test(envir = parent.frame())
}
