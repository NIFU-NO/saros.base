write_htpasswd_file <- function(x, file) {
  # Written as UTF-8 bytes. write.table(fileEncoding = "UTF-8") converts
  # through the native encoding first, so in a locale that lacks a letter
  # such as "å" the file got the text "<U+00E5>" instead.
  lines <- if (nrow(x) > 0) {
    paste0(as.character(x[[1]]), ":", as.character(x[[2]]))
  } else {
    character()
  }
  writeLines(enc2utf8(lines), file, useBytes = TRUE)
}
