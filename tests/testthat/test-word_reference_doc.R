# GH #405. The Word reference document: which text its "Table" style reaches,
# and the copy that initialize_saros_project() puts in a new project. The sizes
# were checked in Word itself; here the size of a style is resolved as Word does.

skip_without_quarto <- function() {
  testthat::skip_on_cran()
  testthat::skip_if(!nzchar(find_quarto_cli()), "Quarto CLI not found")
}

part_of <- function(docx, part = "word/styles.xml") {
  dir <- withr::local_tempdir()
  zip::unzip(docx, exdir = dir)
  paste(readLines(file.path(dir, part), warn = FALSE, encoding = "UTF-8"), collapse = "\n")
}

style_of <- function(styles, id) {
  found <- stringi::stri_extract_all_regex(
    styles, paste0("(?s)<w:style\\b[^>]*w:styleId=\"", id, "\"[^>]*>.*?</w:style>")
  )[[1]]
  testthat::expect_length(found, 1)
  found
}

# The size that a paragraph style, or a style it is based on, sets: NA when
# none does, and the text then has the size of the table it is in.
own_size <- function(styles, id) {
  while (!is.na(id)) {
    style <- style_of(styles, id)
    size <- stringi::stri_match_first_regex(style, "<w:sz w:val=\"([0-9]+)\"")[, 2]
    if (!is.na(size)) {
      return(size)
    }
    id <- stringi::stri_match_first_regex(style, "<w:basedOn w:val=\"([^\"]+)\"")[, 2]
  }
  NA_character_
}

testthat::test_that("the reference document styles the tables and leaves captions and callouts at the body size (#405)", {
  skip_without_quarto()
  dir <- withr::local_tempdir()
  file <- file.path(dir, "new folder", "reference.docx")
  testthat::expect_identical(testthat::expect_invisible(write_word_reference_doc(file)), file)
  styles <- part_of(file)

  table <- style_of(styles, "Table")
  whole <- sub("<w:tblStylePr.*$", "", table)
  header <- sub("^.*(<w:tblStylePr w:type=\"firstRow\">)", "\\1", table)
  testthat::expect_match(whole, "<w:sz w:val=\"21\"/>", fixed = TRUE)
  testthat::expect_match(whole, "<w:jc w:val=\"center\"/>", fixed = TRUE)
  # Bold text or a line for the whole style would reach the table that Quarto
  # puts around each table with its caption.
  testthat::expect_no_match(whole, "<w:b/>|w:tcBorders|w:tblBorders")
  testthat::expect_match(header, "<w:b/>", fixed = TRUE)
  testthat::expect_match(header, "<w:bottom w:val=\"single\"", fixed = TRUE)

  # The text of the cells takes the size of the table. The rest keeps 12 points.
  testthat::expect_identical(own_size(styles, "Compact"), NA_character_)
  for (id in c("BodyText", "FirstParagraph", "Caption", "ImageCaption", "TableCaption")) {
    testthat::expect_identical(own_size(styles, id), "24", info = id)
  }
})

testthat::test_that("the reference document is the one of Pandoc in everything but four styles (#405)", {
  skip_without_quarto()
  dir <- withr::local_tempdir()
  new <- file.path(dir, "new.docx")
  old <- file.path(dir, "old.docx")
  write_word_reference_doc(new)
  write_pandoc_reference_doc(old)
  testthat::expect_setequal(zip::zip_list(new)$filename, zip::zip_list(old)$filename)
  without <- function(styles) {
    for (id in c("Table", "Compact", "BodyText", "Caption")) {
      styles <- sub(style_of(styles, id), "", styles, fixed = TRUE)
    }
    styles
  }
  testthat::expect_identical(without(part_of(new)), without(part_of(old)))
  testthat::expect_identical(part_of(new, "word/document.xml"), part_of(old, "word/document.xml"))
})

testthat::test_that("write_word_reference_doc() checks its arguments and spares a file that exists (#405)", {
  file <- withr::local_tempfile(fileext = ".docx", lines = "mine")
  testthat::expect_error(write_word_reference_doc(file), "exists")
  testthat::expect_identical(readLines(file), "mine")
  testthat::expect_error(write_word_reference_doc("reference.doc"), "ends in")
  testthat::expect_error(write_word_reference_doc(c("a.docx", "b.docx")), "ends in")
  testthat::expect_error(write_word_reference_doc(file, overwrite = NA), "TRUE or FALSE")
  skip_without_quarto()
  write_word_reference_doc(file, overwrite = TRUE)
  testthat::expect_match(part_of(file), "w:styleId=\"Table\"", fixed = TRUE)
})

testthat::test_that("a reference document with other styles stops, and names the style (#405)", {
  defaults <- "<w:docDefaults><w:rPrDefault><w:rPr><w:sz w:val=\"24\" /></w:rPr></w:rPrDefault></w:docDefaults>"
  testthat::expect_error(set_word_table_styles("<w:styles></w:styles>"), "sets no size")
  testthat::expect_error(set_word_table_styles(defaults), "\"Table\"")
  based_elsewhere <- "<w:style w:styleId=\"Table\"></w:style><w:style w:styleId=\"Compact\"><w:basedOn w:val=\"Other\"/></w:style>"
  testthat::expect_error(set_word_table_styles(paste0(defaults, based_elsewhere)), "\"Compact\"")
})

testthat::test_that("without Quarto the function stops, and a project is set up all the same (#405)", {
  testthat::local_mocked_bindings(find_quarto_cli = function() "")
  file <- withr::local_tempfile(fileext = ".docx")
  testthat::expect_error(write_word_reference_doc(file), "was not found")
  testthat::expect_false(file.exists(file))
  project <- withr::local_tempdir()
  said <- cli::ansi_strip(paste(testthat::capture_messages(initialize_saros_project(project)), collapse = " "))
  testthat::expect_match(said, "was not made")
  testthat::expect_true(dir.exists(file.path(project, "Saros_{{project_initials}}", "Resources")))
})

testthat::test_that("initialize_saros_project() puts the document in the folder of its name, whatever that is called on disk (#405)", {
  # What is written is tested above, without the time that Quarto takes here.
  # As the function does, it makes the folder: a dry run must not call it.
  testthat::local_mocked_bindings(write_word_reference_doc = function(path, ...) {
    dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
    writeLines("new", path)
  })
  documents <- function(dir) list.files(dir, "[.]docx$", recursive = TRUE)
  set_up <- function(...) {
    project <- withr::local_tempdir(.local_envir = parent.frame())
    suppressMessages(initialize_saros_project(project, ...))
    project
  }
  project <- set_up()
  testthat::expect_identical(documents(project), "Saros_{{project_initials}}/Resources/word_reference.docx")
  project <- set_up(
    numbering_prefix = "max_local", case = "lower", word_separator = "_",
    replacement_list = c(project_initials = "abc")
  )
  testthat::expect_match(documents(project), "^[0-9]+.*saros_.*/[0-9_]+ resources/word_reference[.]docx$")

  # A file that is there is left as it is.
  file <- file.path(project, documents(project))
  writeLines("mine", file)
  suppressMessages(initialize_saros_project(
    project, numbering_prefix = "max_local", case = "lower", word_separator = "_",
    replacement_list = c(project_initials = "abc")
  ))
  testthat::expect_identical(readLines(file), "mine")

  testthat::expect_identical(documents(set_up(word_reference_folder = NULL)), character())
  testthat::expect_identical(documents(set_up(create = FALSE)), character())
  structure <- withr::local_tempfile(fileext = ".yaml", lines = c("Rapport:", "  Ressurser: []", "Data: []"))
  testthat::expect_identical(documents(set_up(structure_path = structure)), character())
  testthat::expect_identical(
    documents(set_up(structure_path = structure, word_reference_folder = "Ressurser")),
    "Rapport/Ressurser/word_reference.docx"
  )
  empty <- withr::local_tempdir()
  testthat::expect_error(initialize_saros_project(empty, word_reference_folder = "Nowhere"), "no folder with that name")
  testthat::expect_error(initialize_saros_project(empty, word_reference_folder = 1), "string or NULL")
  testthat::expect_identical(list.files(empty), character())
})
