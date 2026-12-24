# NIFU-NO/saros.base#206. The Quarto format for slides: the function that puts
# it in a project, and what its filter makes of a chapter.

testthat::test_that("write_pptx_format() writes the format, and replaces it only when asked (#206)", {
  dir <- withr::local_tempdir()
  folder <- testthat::expect_invisible(write_pptx_format(dir))
  testthat::expect_identical(folder, file.path(dir, "_extensions", "saros"))
  testthat::expect_setequal(list.files(folder), c("_extension.yml", "slides.lua"))

  yaml <- file.path(folder, "_extension.yml")
  original <- readLines(yaml)
  writeLines("changed: true", yaml)
  testthat::expect_error(write_pptx_format(dir), "has the format")
  testthat::expect_identical(readLines(yaml), "changed: true")
  write_pptx_format(dir, overwrite = TRUE)
  testthat::expect_identical(readLines(yaml), original)
})

testthat::test_that("write_pptx_format() checks its arguments (#206)", {
  dir <- withr::local_tempdir()
  testthat::expect_error(write_pptx_format(1), "path")
  testthat::expect_error(write_pptx_format(file.path(dir, "missing")), "does not exist")
  testthat::expect_error(write_pptx_format(dir, overwrite = "yes"), "overwrite")
  testthat::expect_length(list.files(dir), 0)
})

# A picture of 3 by 1 pixels
tiny_png <- local({
  hex <- paste0(
    "89504e470d0a1a0a0000000d49484452000000030000000108000000003e8b4b68000000",
    "0c4944415478da636068f80f00020301801a9c263b0000000049454e44ae426082"
  )
  first <- seq(1, nchar(hex), by = 2)
  as.raw(strtoi(substring(hex, first, first + 1), 16L))
})

# Renders `lines` with the format. Without R code in them, so that the tests
# are of the filter alone.
render_slides <- function(lines, tables = FALSE) {
  testthat::skip_on_cran()
  testthat::skip_if(!nzchar(find_quarto_cli()), "Quarto CLI not found")
  dir <- withr::local_tempdir()
  write_pptx_format(dir)
  writeBin(tiny_png, file.path(dir, "p.png"))
  # The YAML of a chapter drafted for HTML
  yaml <- c(
    "---", "title: T", "format:", "  html:", "    fig-dpi: 96", "engine: markdown",
    if (tables) "saros-tables: true", "---"
  )
  writeLines(enc2utf8(c(yaml, lines)), file.path(dir, "chapter.qmd"), useBytes = TRUE)
  log <- withr::with_dir(dir, suppressWarnings(system2(
    find_quarto_cli(), c("render", "chapter.qmd", "--to", "saros-pptx"),
    stdout = TRUE, stderr = TRUE
  )))
  file <- file.path(dir, "chapter.pptx")
  testthat::expect_true(file.exists(file), info = paste(log, collapse = "\n"))
  slides <- slides_of(file)
  attr(slides, "log") <- paste(log, collapse = "\n")
  slides
}

image <- c("::: {.cell-output-display}", "![](p.png)", ":::")

testthat::test_that("a slide has the names of all tabs around its figure (#50)", {
  crowds <- c(
    ":::: {.cell}", "::: {.panel-tabset}", "##### Target", "", "![](p.png)", "", "##### Others", "",
    "![](p.png)", "", ":::", "::::", "", "_Hours_.", ""
  )
  slides <- render_slides(c(
    "# Chapter", "", "## Hours", "", "::: {.panel-tabset}", "",
    "### All", "", "::: {#fig-one}", "", crowds, ":::", "",
    "### Gender", "", "#### By hour", "", "::: {#fig-two}", "", crowds, ":::", "",
    "### Age", "", "::: {.saros-collapsible-content}", "", "::: {#fig-three}", "", image, "", "_Hours_ by _age_.", "", ":::", "", ":::", "",
    ":::", "", "## Days", "", "::: {#fig-four}", "", image, "", "_Days_.", "", ":::"
  ))
  testthat::expect_identical(slides$title[slides$pictures > 0], c(
    "Hours \u2013 All \u2013 Target", "Hours \u2013 All \u2013 Others",
    "Hours \u2013 Gender \u2013 By hour \u2013 Target", "Hours \u2013 Gender \u2013 By hour \u2013 Others",
    "Hours \u2013 Age", "Days"
  ))
})

testthat::test_that("each figure has a slide with the headings and the tab as title (#206)", {
  slides <- render_slides(c(
    "# Chapter", "", "## Hours", "", "See @fig-one.", "",
    "::: {#fig-one}", "", "::: {.cell}", image, ":::", "", "_Hours_. N = 10.", "", ":::", "",
    "### Gender", "",
    # Tabs, as crowd_plots_as_tabset() writes them in the chunk of a figure
    "::: {#fig-two}", "", ":::: {.cell}", "::: {.panel-tabset}", "##### Target", "",
    "![](p.png)", "", "N = 3", "", "##### Others", "", "![](p.png)", "", "N = 7", "",
    ":::", "::::", "", "_Hours_ by _gender_.", "", ":::", "", "The groups differ."
  ))
  testthat::expect_identical(slides$title, c(
    NA, "Chapter", "Hours", "Hours", "Hours \u2013 Gender \u2013 Target",
    "Hours \u2013 Gender \u2013 Others", "Hours \u2013 Gender"
  ))
  testthat::expect_identical(slides$pictures, c(0L, 0L, 0L, 1L, 1L, 1L, 0L))
  # Numbered as in the report, with a working reference
  testthat::expect_match(slides$text[3], "See Figure 1.", fixed = TRUE)
  testthat::expect_match(slides$text[4], "Figure 1: Hours. N = 10.", fixed = TRUE)
  testthat::expect_match(slides$text[5], "Figure 2: N = 3", fixed = TRUE)
  testthat::expect_match(slides$text[6], "N = 7", fixed = TRUE)
  testthat::expect_no_match(slides$text[6], "Figure")
  testthat::expect_match(slides$text[7], "The groups differ.", fixed = TRUE)
})

testthat::test_that("the parts of a divided figure are numbered, and other figures are not (#206)", {
  slides <- render_slides(c(
    "## Tall", "", "::: {#fig-tall}", "", ":::: {.cell}", image, "", image, "::::", "", "_Tall_.", "", ":::", "",
    "## Two chunks", "", ":::: {.cell}", image, "::::", "", ":::: {.cell}", image, "::::"
  ))
  testthat::expect_identical(
    slides$title,
    c(NA, "Tall (1/2)", "Tall (2/2)", "Two chunks", "Two chunks")
  )
  testthat::expect_identical(slides$pictures, c(0L, 1L, 1L, 1L, 1L))
  testthat::expect_match(slides$text[2], "Figure 1: Tall.", fixed = TRUE)
  testthat::expect_match(slides$text[3], "Tall.", fixed = TRUE)
})

tables <- c(
  "## Hours", "",
  "::: {#tbl-html}", "", "```{=html}", "<div><style>td {color: red;}</style>",
  "<table><thead><tr><th>Group</th><th>N</th></tr></thead><tbody><tr><td>Men</td><td>4</td></tr></tbody></table>",
  "</div>", "```", "", "_Hours_. N = 4.", "", ":::", "",
  "::: {#tbl-md}", "", "| a | b |", "|---|---|", "| 1 | 2 |", "", "_Second_.", "", ":::", "",
  "## Own", "", "| c | d |", "|---|---|", "| 1 | 2 |"
)

testthat::test_that("labelled tables are left out, with a message, and an author's own table stays (#206)", {
  slides <- render_slides(tables)
  testthat::expect_identical(slides$title, c(NA, "Own"))
  testthat::expect_identical(slides$tables, c(0L, 1L))
  testthat::expect_match(attr(slides, "log"), "left out 2 table(s)", fixed = TRUE)
})

testthat::test_that("saros-tables: true includes the tables, those of gt too (#206)", {
  slides <- render_slides(tables, tables = TRUE)
  testthat::expect_identical(slides$title, c(NA, "Hours", "Hours", "Own"))
  testthat::expect_identical(slides$tables, c(0L, 1L, 1L, 1L))
  testthat::expect_match(slides$text[2], "Hours. N = 4.", fixed = TRUE)
  testthat::expect_match(slides$text[2], "Men", fixed = TRUE)
  testthat::expect_no_match(attr(slides, "log"), "left out")
})

testthat::test_that("text, notes and the note on hidden results are kept, and empty slides are not made (#206)", {
  slides <- render_slides(c(
    "## Text", "", "One.", "", "Two.", "", "::: {.notes}", "Say this.", ":::", "",
    "## Hidden", "", "::: {#fig-hidden}", "", "Not shown, as too few have answered.", "", "_Question_.", "", ":::", "",
    "## Nothing", "", "::: {#fig-empty}", "", "_Question_.", "", ":::", "",
    "## Tabs", "",
    # As variant 3 of the chunk templates: the figures in the tabs, and a
    # caption for them all below the last
    "::: {.panel-tabset}", "##### Target", "", ":::: {#fig-t}", "![](p.png)", "", "N = 3.", "::::", "",
    "##### Others", "", ":::: {#fig-o}", "![](p.png)", "", "N = 7.", "::::", "", "_Question_ by _gender_.", "", ":::"
  ))
  testthat::expect_identical(slides$title, c(
    NA, "Text", "Hidden", "Tabs \u2013 Target", "Tabs \u2013 Others"
  ))
  testthat::expect_match(slides$text[2], "One.Two.", fixed = TRUE)
  testthat::expect_match(slides$text[3], "Not shown, as too few have answered.", fixed = TRUE)
  testthat::expect_identical(attr(slides, "notes"), 1L)
})
