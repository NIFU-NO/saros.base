process_yaml <- function(yaml_file = NULL,
                         format = "html",
                         title = NULL,
                         authors = NULL,
                         add_fences = TRUE,
                         chapter_number = NA_integer_) {
  if (!is_string(yaml_file)) {
    yaml_section <-
      list(
        title = title,
        format = yaml_format_field(format),
        echo = FALSE,
        # For the formats where figures are printed on the image device, such
        # as Word and PDF. HTML has a value of its own, see
        # `yaml_format_field()`.
        `fig-dpi` = 800L,
        authors = authors
      )
    # `list()` retains NULL entries, which yaml::as.yaml() would render as
    # `title: ~`. Drop them so an absent title stays absent.
    yaml_section <- yaml_section[!vapply(yaml_section, is.null, logical(1))]
  } else {
    yaml_section <- yaml::read_yaml(file = yaml_file)
    if (any(names(yaml_section) == "translations")) {
      yaml_section$translations <- unlist(yaml_section$translations, recursive = FALSE)
    }
    yaml_section$title <- title

    if (is.character(authors)) {
      yaml_section$authors <- authors
    }
  }

  if (is.null(yaml_section$authors) || all(nchar(yaml_section$authors) == 0)) {
    yaml_section$authors <- NULL
  }
  if (!is.na(chapter_number)) {
    yaml_section[["number-offset"]] <- chapter_number - 1
  }


  yaml_section <- yaml::as.yaml(yaml_section,
    handlers = list(
      logical = function(x) {
        result <- ifelse(x, "true", "false")
        class(result) <- "verbatim"
        result
      }
    )
  )

  if (add_fences) {
    yaml_section <- add_yaml_fences(yaml_section)
  }
  yaml_section
}

# The `format:` field, with the default resolution of Quarto for HTML.
#
# knitr opens an image device for every chunk, at the resolution of `fig-dpi`,
# also when the chunk prints an interactive figure, which does not use it. At
# 800 dpi that took most of the time of an HTML page (#408). A value under the
# format goes before the one of the page, so a page that is rendered with
# `--to docx` still gets the high resolution. Extension formats that build on
# HTML are named `<extension>-html`.
yaml_format_field <- function(format) {
  if (!is_string(format) || !grepl("^(.+-)?html$", format)) {
    return(format)
  }
  stats::setNames(list(list(`fig-dpi` = 96L)), format)
}

add_yaml_fences <- function(x) {
  stringi::stri_c("---",
    x,
    "---",
    sep = "\n",
    ignore_null = TRUE
  )
}


find_yaml_formats <- function(yaml_file) {
  x <- yaml::read_yaml(file = yaml_file)
  x <- names(x$format)
  stringi::stri_extract_last_words(x)
}
