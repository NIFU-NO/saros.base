attach_chapter_dataset <- function(chapter_structure_chapter,
                                   data,
                                   path,
                                   chapter_foldername_clean,
                                   auxiliary_variables,
                                   data_filename_prefix = "data_",
                                   filename_prefix = "",
                                   serialized_format = "rds") {
  if (is.null(chapter_foldername_clean) || is.na(chapter_foldername_clean)) {
    cli::cli_abort("{.arg chapter_foldername_clean} must be a string (without a dot), not {.val {chapter_foldername_clean}} ({.obj_type_pretty {chapter_foldername_clean}}).")
  }
  if (is.null(serialized_format) || is.na(serialized_format)) {
    cli::cli_abort("{.arg serialized_format} must be a string (without a dot), not {.val {serialized_format}} ({.obj_type_pretty {serialized_format}}).")
  }


  dep_vars <- names(unlist(eval_cols(unique(as.character(chapter_structure_chapter$.variable_selection_dep)), data = data)))
  indep_vars <- names(unlist(eval_cols(unique(as.character(chapter_structure_chapter$.variable_selection_indep)), data = data)))

  data_chapter <- data[, names(data) %in% unique(c(
    dep_vars,
    indep_vars,
    auxiliary_variables
  )), drop = FALSE]

  filename_chapter_dataset <-
    stringi::stri_c(data_filename_prefix, filename_prefix, chapter_foldername_clean, ".", serialized_format, ignore_null = TRUE)
  filepath_chapter_dataset_absolute <- file.path(path, chapter_foldername_clean, filename_chapter_dataset)
  filepath_chapter_dataset_relative <- file.path(chapter_foldername_clean, filename_chapter_dataset)


  saveRDS(
    object = data_chapter,
    file = filepath_chapter_dataset_absolute
  )

  chapter_dataset_import_chunk(
    chapter_foldername_clean = chapter_foldername_clean,
    data_filename_prefix = data_filename_prefix,
    filepath_relative = filepath_chapter_dataset_relative
  )
}

# The whole dataset, saved once in `path` for every chapter to load (GH #394).
# With a dataset for each chapter, a setting that names a variable of another
# chapter stopped the chapter: saros::makeme() checks a threshold named by
# variable against the columns of `data`, also when it was set with
# saros::global_settings_set(). The file lies next to the chapter files, where
# setup_mesos() expects the data that a source file reads.
#
# Returns the path of the file relative to `path`, which is how a chapter reads
# it.
attach_whole_dataset <- function(data,
                                 path,
                                 data_filename_prefix = "data_",
                                 filename_prefix = "",
                                 serialized_format = "rds") {
  if (is.null(serialized_format) || is.na(serialized_format)) {
    cli::cli_abort("{.arg serialized_format} must be a string (without a dot), not {.val {serialized_format}} ({.obj_type_pretty {serialized_format}}).")
  }
  filename <- stringi::stri_c(data_filename_prefix, filename_prefix, "report.", serialized_format, ignore_null = TRUE)
  dir.create(path, recursive = TRUE, showWarnings = FALSE)
  saveRDS(object = data, file = file.path(path, filename))
  filename
}

# The chunk at the top of a chapter that loads its data as
# `<data_filename_prefix><chapter>`, the name the chunk templates use.
chapter_dataset_import_chunk <- function(chapter_foldername_clean,
                                         data_filename_prefix,
                                         filepath_relative) {
  r_chunk_header <- stringi::stri_c("```{r}\n",
    "#| label: 'Import data for ",
    chapter_foldername_clean,
    "'",
    sep = "", ignore_null = TRUE
  )
  import_code <- stringi::stri_c(data_filename_prefix,
    chapter_foldername_clean,
    " <- ",
    "readRDS",
    "('", filepath_relative, "')",
    sep = "", ignore_null = TRUE
  )
  stringi::stri_c(r_chunk_header, import_code, "```", sep = "\n")
}
