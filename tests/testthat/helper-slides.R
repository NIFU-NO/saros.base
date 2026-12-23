# The slides of a presentation: title, all text, and the numbers of pictures
# and tables of each
slides_of <- function(pptx) {
  dir <- withr::local_tempdir()
  zip::unzip(pptx, exdir = dir)
  files <- list.files(file.path(dir, "ppt", "slides"), "^slide[0-9]+\\.xml$", full.names = TRUE)
  files <- files[order(as.integer(gsub("\\D", "", basename(files))))]
  text_of <- function(xml) {
    found <- stringi::stri_match_all_regex(xml, "<a:t>([^<]*)</a:t>")[[1]][, 2]
    text <- paste(found[!is.na(found)], collapse = "")
    # Quarto puts a non-breaking space between "Figure" and its number
    stringi::stri_replace_all_fixed(text, "\u00a0", " ")
  }
  rows <- lapply(files, function(file) {
    xml <- paste(readLines(file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
    shapes <- stringi::stri_extract_all_regex(xml, "(?s)<p:sp>.*?</p:sp>")[[1]]
    title <- shapes[grepl("type=\"title\"", shapes, fixed = TRUE)]
    data.frame(
      title = if (length(title)) text_of(title[1]) else NA_character_,
      text = text_of(xml),
      pictures = stringi::stri_count_fixed(xml, "<p:pic>"),
      tables = stringi::stri_count_fixed(xml, "<a:tbl>")
    )
  })
  slides <- do.call(rbind, rows)
  attr(slides, "notes") <- length(list.files(file.path(dir, "ppt", "notesSlides"), "\\.xml$"))
  slides
}
