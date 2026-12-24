#' Generate A Quarto Survey Report
#'
#' This function generates a set of saros chapters, collectively called a report.
#'
#' @details
#' A report consists of multiple chapters, an index file, and optionally a combined report file that merges them together.
#' A chapter can contain any user-defined set of dependent, independent or bivariate variable sets.
#' A chapter consists of multiple sections.
#' A section is defined as a group in the chapter_structure (ignoring the chapter
#' grouping level) containing variables of the same type, meaning at a minimum
#' that the variables in the section sharing the same response options, the same
#' main question, and being of the same data type.
#'
#' @inheritParams draft_report
#'
#' @param path *Output path*
#'
#'   `scalar<character>` // *default:* `NULL` (`optional`)
#'
#'   Path to save all output. Documented here rather than inherited from
#'   [draft_report()], whose default is `tempdir()` instead. This function has
#'   no such fallback, and the default is not usable: `fs::as_fs_path(NULL)` is
#'   `character(0)`, so the first `dir.create()` aborts with
#'   `invalid 'path' argument` before anything is written. A direct call must
#'   therefore supply a path. [draft_report()] always does.
#'
#' @param replace_heading_for_group *Replacing heading for group*
#'
#'   `named vector<character>` // *default:* `NULL` (`optional`)
#'
#'   As in [draft_report()], but documented here rather than inherited because
#'   no replacements are made unless asked for, whereas [draft_report()]
#'   defaults to a three-entry vector. Use the name for the replacement and the
#'   value for the original. [draft_report()] always supplies this explicitly,
#'   so the default only applies to a direct call.
#'
#' @param format *Quarto output format written into each chapter's YAML*
#'
#'   `scalar<character>` // *default:* `"html"` (`optional`)
#'
#'   Written as the `format:` field of the YAML front matter of every chapter
#'   this function writes, with a resolution for static figures of 96 for HTML
#'   and 800 for other formats. Documented here rather than inherited from
#'   [draft_report()], whose description also covers `index.qmd` and the
#'   combined report and names `index_yaml_file` and `report_yaml_file` — this
#'   function writes chapters only, and its sole YAML argument is
#'   `chapter_yaml_file`.
#'
#'   Ignored when `chapter_yaml_file` is supplied, since that file then
#'   provides the whole front matter, `format:` included.
#'
#' @param data_filename_prefix *String in front of the data file and data object of a chapter*
#'
#'   `scalar<string>` // *default:* `"data_"`
#'
#'   Documented here rather than inherited: [draft_report()] no longer takes
#'   it (GH #395), and never passed it on, so a report drafted by
#'   [draft_report()] always has the default, which the chunk templates
#'   refer to.
#'
#' @param section_layout *Sections as tabs, and collapsible sections*
#'
#'   `list` // *default:* `NULL` (`optional`)
#'
#'   Made by [draft_report()] from `tabset_heading_for_group`,
#'   `collapsible_heading_for_group`, `all_collapsed` and `section_labels`.
#'
#' @param display_rules *The display rules file, as the chapters give it*
#'
#'   `scalar<character>` // *default:* `NULL` (`optional`)
#'
#'   Documented here rather than inherited: [draft_report()] checks the file
#'   and passes on the path that each chapter gives
#'   [read_display_rules()], from the Quarto project around `path` or from
#'   `path` (GH #335). With `NULL`, no chunk for it.
#'
#' @return Side-effects: qmd-files generated in the specified working directory.
#' @keywords internal
#'
gen_qmd_chapters <-
  function(chapter_structure,
           data,
           authors_col = "author",
           path = NULL,
           ignore_heading_for_group = NULL,
           replace_heading_for_group = NULL,
           prefix_heading_for_group = NULL,
           suffix_heading_for_group = NULL,
           glue_heading_for_group = NULL,
           section_layout = NULL,
           chapter_setup_packages = c("saros", "gt"),
           chapter_setup_parameters = TRUE,
           format = "html",
           chapter_yaml_file = NULL,
           chapter_qmd_start_section_filepath = NULL,
           chapter_qmd_end_section_filepath = NULL,
           write_qmd = TRUE,
           attach_chapter_dataset = TRUE,
           chapter_dataset = c("whole", "chapter"),
           display_rules = NULL,
           auxiliary_variables = NULL,
           serialized_format = "rds",
           filename_prefix = "",
           data_filename_prefix = "data_",
           qmd_engine = c("recursion", "loop")) {
    path <- fs::as_fs_path(path)
    chapter_dataset <- rlang::arg_match(chapter_dataset)

    # Saved once, before the chapters, for all of them to load (GH #394).
    whole_dataset_file <-
      if (isTRUE(attach_chapter_dataset) && chapter_dataset == "whole") {
        attach_whole_dataset(
          data = data,
          path = path,
          data_filename_prefix = data_filename_prefix,
          filename_prefix = filename_prefix,
          serialized_format = serialized_format
        )
      }

    grouping_structure <- dplyr::group_vars(chapter_structure)

    chapter_structure_chapter_groups <-
      dplyr::grouped_df(
        chapter_structure,
        vars = grouping_structure[1]
      )


    ## Generate each chapter. Returns paths to files, which are then used for index.qmd
    chapter_filepaths <-
      chapter_structure_chapter_groups |> # CONVERT TO unlist(lapply(names(attr(chapter_structure_chapter, "groups"))[names(.) != ".rows"])) by taking dplyr::
      dplyr::group_map(
        .keep = TRUE,
        ## ALL OF THIS MOVED TO NEW FUNCTION gen_qmd_chapter and convert group_map to a for-loop?
        .f = function(chapter_structure_chapter,
                      key_chapter) {
          chapter_structure_chapter <-
            dplyr::grouped_df(
              chapter_structure_chapter,
              vars = grouping_structure
            )

          # Paths

          chapter <- unique(chapter_structure_chapter$chapter)
          chapter_number <- unique(chapter_structure_chapter$.chapter_number)
          chapter_foldername_clean <- unique(chapter_structure_chapter$.chapter_foldername)


          chapter_folderpath_absolute <- file.path(path, chapter_foldername_clean)
          dir.create(path = chapter_folderpath_absolute, recursive = TRUE, showWarnings = FALSE)

          chapter_filepath_relative <- stringi::stri_c(chapter_foldername_clean, ".qmd", ignore_null = TRUE)
          chapter_filepath_absolute <- file.path(path, chapter_filepath_relative)


          authors <- get_authors(data = chapter_structure_chapter, col = authors_col)
          yaml_section <- process_yaml(
            yaml_file = chapter_yaml_file,
            format = format,
            title = chapter,
            authors = authors,
            chapter_number = chapter_number
          )

          if (!all(is.na(chapter_structure_chapter$.variable_name_dep))) {
            chapter_contents <-
              gen_qmd_structure(
                chapter_structure = chapter_structure_chapter,
                ignore_heading_for_group = ignore_heading_for_group,
                replace_heading_for_group = replace_heading_for_group,
                prefix_heading_for_group = prefix_heading_for_group,
                suffix_heading_for_group = suffix_heading_for_group,
                glue_heading_for_group = glue_heading_for_group,
                section_layout = section_layout,
                engine = qmd_engine
              )
          } else {
            chapter_contents <- NULL
          }

          ###
          # Process template sections
          qmd_start_section <- process_template_section(
            filepath = chapter_qmd_start_section_filepath,
            chapter_structure = chapter_structure_chapter,
            arg_name = "chapter_qmd_start_section"
          )

          qmd_end_section <- process_template_section(
            filepath = chapter_qmd_end_section_filepath,
            chapter_structure = chapter_structure_chapter,
            arg_name = "chapter_qmd_end_section"
          )

          load_dataset <-
            if (!isTRUE(attach_chapter_dataset)) {
              NULL
            } else if (chapter_dataset == "whole") {
              chapter_dataset_import_chunk(
                chapter_foldername_clean = chapter_foldername_clean,
                data_filename_prefix = data_filename_prefix,
                filepath_relative = whole_dataset_file
              )
            } else {
              attach_chapter_dataset(
                data = data,
                chapter_structure_chapter = chapter_structure_chapter,
                chapter_foldername_clean = chapter_foldername_clean,
                path = path,
                auxiliary_variables = auxiliary_variables,
                serialized_format = serialized_format,
                filename_prefix = filename_prefix,
                data_filename_prefix = data_filename_prefix
              )
            }

          # After the data, against which it checks the questions (GH #335).
          display_rules_chunk <- chapter_display_rules_chunk(
            chapter_foldername_clean = chapter_foldername_clean,
            rules_path = display_rules,
            data_object = if (isTRUE(attach_chapter_dataset)) {
              stringi::stri_c(data_filename_prefix, chapter_foldername_clean)
            },
            missing_variables = if (isTRUE(attach_chapter_dataset) && chapter_dataset == "chapter") "omit" else "stop"
          )

          out <- c(
            yaml_section,
            stringi::stri_c("# ", chapter), # Should use generalized function to get also reference, prefix and suffix
            chapter_saros_check_chunk(chapter_foldername_clean, chapter_contents = chapter_contents),
            chapter_setup_chunk(chapter_foldername_clean, packages = chapter_setup_packages),
            chapter_parameters_chunk(chapter_foldername_clean, enabled = chapter_setup_parameters),
            load_dataset,
            display_rules_chunk,
            qmd_start_section,
            chapter_contents,
            qmd_end_section
          )

          # Finalize content
          out <- finalize_qmd_content(out)

          if (isTRUE(write_qmd)) {
            cat(out, file = chapter_filepath_absolute, append = FALSE)
          }

          chapter_filepath_absolute
        }
      )

    unlist(chapter_filepaths)
  }
