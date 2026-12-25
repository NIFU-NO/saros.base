test_that("a page that Quarto renders loads the code under test, not the installed saros.base (#422)", {
  skip_if(
    length(list.files(test_path("..", "..", "R"), pattern = "[.][Rr]$")) == 0,
    "no R/ sources available (running against an installed package)"
  )
  # The gate of the render tests, which is what puts the code under test first.
  skip_unless_quarto_renders()

  dir <- withr::local_tempdir()
  writeLines(c(
    "---", "title: probe", "---", "",
    "```{r}",
    "#| echo: false",
    "#| results: asis",
    # Built from two pieces, so that the code of the chunk, if shown, does not match.
    "cat(paste0('LOADED', '-FROM-'), normalizePath(find.package('saros.base'), winslash = '/'), '-END', sep = '')",
    "```"
  ), file.path(dir, "probe.qmd"))
  withr::with_dir(dir, quarto::quarto_render("probe.qmd", quiet = TRUE))
  html <- paste(readLines(file.path(dir, "probe.html"), warn = FALSE), collapse = "\n")
  found <- regmatches(html, regexec("LOADED-FROM-(.*?)-END", html))[[1]]

  # Positive control: the page ran its chunk.
  expect_length(found, 2)
  expect_identical(dirname(found[2]), package_under_test_library())
})
