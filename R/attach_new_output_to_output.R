# Whether a section is written, with its heading: one at the deepest level only
# when it has a chunk (GH #239)
section_is_written <- function(new_out, level, grouping_structure) {
  new_out <- stringi::stri_remove_empty_na(new_out)
  (length(new_out) == 1 && nchar(new_out) >= 4) || level < length(grouping_structure)
}

attach_new_output_to_output <- function(output,
                                        heading_line = NULL,
                                        new_out = NULL,
                                        level = 1,
                                        grouping_structure = character()) {
  new_out <- stringi::stri_remove_empty_na(new_out)
  output <- stringi::stri_remove_empty_na(output)

  if (section_is_written(new_out, level, grouping_structure)) {
    output <- stringi::stri_c(output, heading_line, new_out, sep = "\n\n", ignore_null = TRUE)
  } else {
    output <- stringi::stri_c(output, new_out, sep = "\n\n", ignore_null = TRUE)
  }

  stringi::stri_remove_empty_na(output)
}
