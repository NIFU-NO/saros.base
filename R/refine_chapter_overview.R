#' Processes A 'chapter_overview' Data Frame
#'
#' @param chapter_overview *What goes into each chapter and sub-chapter*
#'
#'   `obj:<data.frame>|obj:<tbl_df>` // Required
#'
#'   Data frame (or tibble, possibly grouped). One row per chapter. Should
#'   contain the columns 'chapter' and 'dep', Optionally 'indep' (independent
#'   variables) and other informative columns as needed.
#'
#' @param data *Survey data*
#'
#'   `obj:<data.frame>|obj:<tbl_df>|obj:<srvyr>` // Required
#'
#'   A data frame (or a srvyr-object) with the columns specified in the
#'   chapter_structure 'dep', etc columns.
#'
#' @param chunk_templates *Chunk templates*
#'
#'   `obj:<data.frame>|obj:<tbl_df>|NULL` // *default:* `NULL` (`optional`)
#'
#'   Must contain the columns `.template_name`, `.template`,
#'   `.template_variable_type_dep` and `.template_variable_type_indep`. See
#'   [get_chunk_template_defaults()] for what each of them holds, and for the
#'   sets that come with the package. `NULL` means the first of those.
#'   Can optionally contain columns whose names match the default options for
#'   the function. These will then override the default function-wide options
#'   for the specific template.
#'
#' @param ... *Dynamic dots*
#'
#'   <[`dynamic-dots`](https://rlang.r-lib.org/reference/dyn-dots.html)>
#'
#'   Arguments forwarded to the corresponding functions that create the elements.
#' @param label_separator *Variable label separator*
#'
#'   `scalar<character>` // *default:* `" - "` (`optional`)
#'
#'   String to split labels on main question and sub-items.
#'
#' @param name_separator *Variable name separator*
#'
#'   `scalar<character>` // *default:* `NULL` (`optional`)
#'
#'   String to split column names in data between main question and sub-items
#' @param organize_by *Grouping columns*
#'
#'   `vector<character>` // *default:* `c(".chapter_number", ".variable_label_prefix_dep", ".variable_name_indep", ".template_name")` (`optional`)
#'
#'   Column names used for identifying chapters and sections.
#'
#' @param arrange_section_by *Sorting columns*
#'
#'   `vector<character>` or `named vector<logical>` // *default:* `c(.chapter_number = FALSE, chapter = FALSE, .variable_position_dep = FALSE, .variable_position_indep = FALSE, .template_name = FALSE)` (`optional`)
#'
#'   Column names used for sorting sections within each organize_by group. Can include
#'   any column present in the output dataframe (both original and generated columns).
#'   If character vector, will assume all are to be arranged in ascending order.
#'   If a named logical vector, FALSE will indicate ascending, TRUE descending.
#'   An error will be thrown if any specified column does not exist in the output.
#'   Defaults to sorting in ascending order (alphabetical) for commonly needed
#'   variable name/label info, and in descending order for chunk_templates as one
#'   typically wants *u*nivariates before *b*ivariates.
#'
#' @param na_first_in_section *Whether to place NAs first when sorting*
#'
#'   `scalar<logical>` // *default:* `TRUE` (`optional`)
#'
#'   Default ascending and descending sorting with `dplyr::arrange()` is to place
#'   NAs at the end. This would have placed univariates at the end, etc. Thus,
#'   saros places NAs first in the section. Set this to FALSE to override.
#'
#' @param always_show_bi_for_indep *Always show bivariate for indep-variable*
#'
#'   `vector<character>` // *default:* `NULL` (`optional`)
#'
#'   Specific combinations with a by-variable where bivariates should always be shown.
#'
#' @param single_y_bivariates_if_indep_cats_above *Single y bivariates if indep-cats above ...*
#'
#'  `scalar<integer>` // *default:* `3` (`optional`)
#'
#'  Figures and tables for bivariates can become very long if the independent
#'  variable has many categories. This argument specifies the number of indep categories
#'  above which only single y bivariates should be shown.
#'
#' @param single_y_bivariates_if_deps_above *Single y bivariates if dep-vars above ...*
#'
#'  `scalar<integer>` // *default:* `20` (`optional`)
#'
#'  Figures and tables for bivariates can become very long if there are many dependent
#'  variables in a battery/question matrix. This argument specifies the number of dep variables
#'  above which only single y bivariates should be shown. Set to 0 to always show single y bivariates.
#'
#' @param hide_bi_entry_if_sig_above *p-value threshold for hiding bivariate entry*
#'
#'   `scalar<double>` // *default:* `1` (`optional`)
#'
#'   Whether to hide bivariate entry if significance is above this value.
#'   Defaults to showing all.
#'
#' @param hide_chunk_if_n_below *Hide result if N below*
#'
#'  `scalar<integer>` // *default:* `10` (`optional`)
#'
#'  Whether to hide result if N for a given dataset is below
#'  this value. NOTE: Exceptions will be made to chr_table and chr_plot as these are
#'  typically exempted in the first place. This might change in the future with
#'  a separate argument.
#'
#' @param hide_variable_if_all_na *Hide variable from outputs if containing all NA*
#'
#'   `scalar<boolean>` // *default:* `TRUE` (`optional`)
#'
#'   Whether to remove variables if all values are NA.
#'
#' @param keep_dep_indep_if_no_overlap *Keep dep-indep if no overlap*
#'
#'   `scalar<boolean>` // *default:* `FALSE` (`optional`)
#'
#'   Whether to keep dep-indep rows if there is no overlap.
#'
#' @param max_width_obj,max_width_chunk *Maximum object and chunk-label width*
#'
#'   `scalar<integer>` // *default:* `128` (`optional`)
#'
#'   Maximum width for names of objects (in R/Python environment) and
#'   chunks (#| label: ). Note, will always replace variable
#'   labels with variable names, to avoid very long names.
#'
#' @param max_width_file *Maximum file name width*
#'
#'   `scalar<integer>` // *default:* `64` (`optional`)
#'
#'   Maximum width for the names of the generated files. Shorter than
#'   `max_width_obj`/`max_width_chunk` on purpose: due to OneDrive having a max
#'   path of about 400 characters, this can quickly be exceeded with a long
#'   base path, long file names if using labels as part of structure, and
#'   hashing with Quarto's `cache: true` feature. Thus consider restricting
#'   `max_width_file` to lower still than what you optimally would have wished
#'   for.
#'
#' @param sep_obj *Separator string for object names*
#'
#'   `scalar<character>` // *default:* `"_"` (`optional`)
#'
#'   Separator to use between grouping variables in object names.
#'
#' @param sep_chunk,sep_file *Separator string for chunk labels and file names*
#'
#'   `scalar<character>` // *default:* `"-"` (`optional`)
#'
#'   Separator to use between grouping variables in chunk labels and file
#'   names. A hyphen rather than the underscore used for object names: only
#'   `.obj_name` becomes an R identifier in the generated chunks, so only it is
#'   bound by R's syntactic naming rules.
#'
#' @param filename_prefix *Prefix string for all qmd filenames*
#'
#'   `scalar<character>` // *default:* `""` (`optional`)
#'
#'   For mesos setup it might be useful to set these files (and related sub-folders) with an underscore
#'   (`filename_prefix = "_"`) in front as other stub files will include these main qmd files.
#'
#' @param max_width_folder_name *Maximum clean folder name length*
#'
#'   `scalar<integer>` // *default:* `12` (`optional`)
#'
#'   Whereas `max_width_file` truncates the file name, this argument truncates
#'   the folder name. It will not impact the report or chapter names in website,
#'   only the folders.
#'
#' @param variable_group_dep *Name for the variable_group_dep column*
#'
#'   `scalar<string>` // *default:* `".variable_group_dep"`
#'
#'   This column is used to group variables that are part of the same bivariate analysis.
#'
#' @param variable_group_prefix *Set a prefix to more easily find it in your labels*
#'
#'   `scalar<string>` // *default:* `NULL`
#'
#'   By default, the .variable_group column is just integers. If you wish to
#'   use this as part of your object/label/filename numbering scheme, a number
#'   by itself will not be very informative. Hence you could set a prefix such
#'   as "Group" to distinguish this column from other columns in the chapter_structure.
#'
#' @param progress *Whether to display progress message*
#'
#'    `scalar<logical>` // *default:* `TRUE`
#'
#'    Mostly useful when hide_bi_entry_if_sig_above < 1
#'
#' @param log_file *Path to log file*
#'
#'   `scalar<string>` // *default:* `NULL` (`optional`)
#'
#'   Path to a log file, which is appended to rather than overwritten. `NULL`,
#'   the default, disables logging entirely; nothing is written and no file is
#'   created.
#'
#'   When a path is given, every entry this function drops is recorded together
#'   with the reason: variables that are all `NA`, entries whose `n` falls below
#'   `hide_chunk_if_n_below`, bivariate entries above `hide_bi_entry_if_sig_above`
#'   or with no non-`NA` overlap, entries with no chunk-template type match, and
#'   the columns of `data` left unused. Nothing is written when a category has
#'   nothing to report.
#'
#'   Note that the unused-variable entry does not know about
#'   [draft_report()]'s `auxiliary_variables`, so columns kept only for that
#'   purpose are listed here as unused; `draft_report(log_file = )` writes the
#'   `auxiliary_variables`-aware list. The same path may be passed to both;
#'   entries accumulate.
#'
#' @param indices *Indices of related questions*
#'
#'   `obj:<data.frame>|NULL` // *default:* `NULL` (`optional`)
#'
#'   For chunk templates that make an index, as those of variant 6 and 7 of
#'   [get_chunk_template_defaults()]. A data frame as [propose_indices()]
#'   makes, with a row for each question, in the columns `index` (the name of
#'   the index) and `variable`, and optionally `use` and `reverse`. Questions
#'   that are not in it go into no index. With `NULL`, each set of questions
#'   that share the first part of their labels gets an index, by the rules of
#'   [propose_indices()].
#'
#'   `hide_bi_entry_if_sig_above` and the `single_y_bivariates_if_*`
#'   arguments do not apply to an index.
#'
#' @param n_range_glue_template_1 *Glue template when N does not vary*
#'
#'   `scalar<string>` // *default:* `"{n}"` (`optional`)
#'
#'   Glue template for the n_range column when every item shares one N.
#'
#' @param n_range_glue_template_2 *Glue template when N varies*
#'
#'   `scalar<string>` // *default:* `"[{n[1]}-{n[2]}]"` (`optional`)
#'
#'   Glue template for the n_range column when N differs across items, taking
#'   the lowest and highest as `n[1]` and `n[2]`.
#'
#' @return
#' A grouped tibble (data.frame) with columns that fall into two main categories:
#'
#' **Input columns (from user data):**
#' - `chapter` (character): Chapter name (input)
#' - `dep` (character): Dependent variable selector (input)
#' - `indep` (character, optional): Independent variable selector (input)
#'
#' **Constructed columns (all start with a dot):**
#' - `.variable_name`, `.variable_position` (character/integer): Variable name and position
#' - `.variable_label`, `.variable_label_prefix`, `.variable_label_suffix` (character): Variable label and its components
#' - `.variable_type`, `.variable_type_dep`, `.variable_type_indep` (character): Variable type(s)
#' - `.variable_name_dep`, `.variable_name_indep` (character): Names of dependent/independent variables
#' - `.variable_label_prefix_dep`, `.variable_label_prefix_indep` (character): Label prefixes for dep/indep
#' - `.variable_group_dep` (character/factor): Grouping variable for bivariate analysis
#' - `.variable_group_id` (integer): Numeric group identifier for bivariate analysis
#' - `.chapter_number` (integer): Chapter number
#' - `.template_name` (character): Name of chunk template used
#' - `.obj_name`, `.chunk_name`, `.file_name` (character): Object, chunk, and file names (for output)
#' - `.n`, `.n_range` (integer/character): Sample size and range
#' - `.n_cats_dep`, `.n_cats_indep` (integer): Number of categories for dep/indep
#' - `.max_chars_labels_dep`, `.max_chars_labels_indep` (integer): Max label length for dep/indep
#' - `.max_chars_cats_dep`, `.max_chars_cats_indep` (integer): Max category label length for dep/indep
#' - `.n_dep`, `.n_indep` (integer): Number of dep/indep variables in group
#' - `.bi_test`, `.p_value` (character/numeric): Statistical test name and p-value for bivariates
#' - `.keep_bi_rows` (logical): Whether bivariate row is kept
#' - Other columns may be present depending on chunk templates and options.
#'
#' **Row count estimate:**
#' - The number of rows in the output depends on the number of chapters,
#'   dep/indep combinations, and chunk templates. Typically, it is the sum of
#'   all unique variable combinations specified in `chapter_overview`, expanded
#'   by chunk templates and filtered by significance and other options.
#'   For a simple overview, expect one row per variable per chapter; for
#'   bivariates, one row per dep-indep pair.
#'
#' **Grouping variables:**
#' - The columns used for grouping (i.e., `dplyr::grouped_df`) are determined
#'   by the `organize_by` argument. By default, this includes
#'   `.chapter_number`, `.variable_label_prefix_dep`, `.variable_name_indep`,
#'    and `.template_name`, but can be customized. These columns define how
#'   the output is grouped for further analysis or reporting.
#'
#' See function source and documentation for details on each column's meaning and usage.
#' @export
#'
#' @examples
#' ref_df <- refine_chapter_overview(
#'   chapter_overview = ex_survey_ch_overview
#' )
#'
#' # Recording what was dropped, and why. Write the log to a tempfile(), not to
#' # a bare filename -- a relative path would land in the user's working
#' # directory. Logging is off unless `log_file` is set.
#' log_file <- tempfile(fileext = ".txt")
#' ref_df_logged <- refine_chapter_overview(
#'   chapter_overview = data.frame(chapter = "Background", dep = "x1_sex", indep = ""),
#'   data = ex_survey,
#'   log_file = log_file
#' )
#' cat(readLines(log_file), sep = "\n")
refine_chapter_overview <-
  function(chapter_overview = NULL,
           data = NULL,
           chunk_templates = NULL,
           # Splitting the variables labels and names
           label_separator = " - ",
           name_separator = NULL,
           # What sections to display (and their structure)
           single_y_bivariates_if_indep_cats_above = 3,
           single_y_bivariates_if_deps_above = 20,
           always_show_bi_for_indep = NULL,
           hide_bi_entry_if_sig_above = 1,
           hide_chunk_if_n_below = 10,
           hide_variable_if_all_na = TRUE,
           keep_dep_indep_if_no_overlap = FALSE,
           organize_by = c(
             ".chapter_number",
             ".variable_label_prefix_dep",
             ".variable_name_indep",
             ".template_name"
           ),
           arrange_section_by = c(
             .chapter_number = FALSE,
             chapter = FALSE,
             .variable_position_dep = FALSE,
             .variable_position_indep = FALSE,
             .template_name = FALSE
           ),
           na_first_in_section = TRUE,
           # Path limits
           max_width_obj = 128,
           max_width_chunk = 128,
           max_width_file = 64,
           max_width_folder_name = 12,
           sep_obj = "_",
           sep_chunk = "-",
           sep_file = "-",
           filename_prefix = "",
           ...,
           progress = TRUE,
           variable_group_dep = ".variable_group_dep",
           variable_group_prefix = NULL,
           n_range_glue_template_1 = "{n}",
           n_range_glue_template_2 = "[{n[1]}-{n[2]}]",
           log_file = NULL,
           indices = NULL) {
    args <- utils::modifyList(
      as.list(environment()),
      rlang::list2(...)
    )

    args <- validate_refine_chapter_overview_args(args)

    # Things changed during validate_refine_chapter_overview_args should be set anew here:
    out <- args$chapter_overview
    # Allow chapter to be factor, convert to character for downstream compatibility
    if ("chapter" %in% names(out) && is.factor(out$chapter)) {
      out$chapter <- as.character(out$chapter)
    }
    # Capture original chapter order for later reordering (GH #110)
    original_chapter_order <- unique(out$chapter)

    chunk_templates <- args$chunk_templates

    if (is.null(data)) arrange_section_by <- NULL


    if (progress) cli::cli_progress_message(msg = "Refining chapter_overview into a chapter_structure ...\n")


    out <- add_core_info_to_chapter_structure(chapter_structure = out)

    out <-
      add_chapter_foldername_to_chapter_structure(
        chapter_structure = out, # Current
        max_width_folder_name = max_width_folder_name,
        filename_prefix = filename_prefix
      )


    if (is.null(data) || !is.data.frame(data)) {
      cli::cli_warn("{.arg data} is empty")
      return(out)
    }

    out <- add_parsed_vars_to_chapter_structure(
      chapter_structure = out,
      data = data
    )


    out <- remove_from_chapter_structure_if_all_na(
      chapter_structure = out,
      data = data,
      hide_variable_if_all_na = hide_variable_if_all_na,
      log_file = log_file
    )

    present_variable_names <-
      stringi::stri_remove_empty_na(unique(out$.variable_name))

    if (length(present_variable_names) == 0) {
      # No variables were selected from the provided chapter_overview selectors.
      # This is almost always unintended (e.g. matches('non_existent_cols')).
      cli::cli_abort(c("No variables were selected from {.arg chapter_overview$dep}.",
        i = "This usually means the selector(s) do not match any columns in {.arg data}."
      ))
    }

    if (length(present_variable_names) > 0) {
      extended_info <-
        look_for_extended(
          data = data,
          cols = present_variable_names,
          label_separator = label_separator,
          name_separator = name_separator
        )
      out <-
        dplyr::left_join(
          x = out,
          y = extended_info,
          by = dplyr::join_by(".variable_position", ".variable_name")
        )

      out <-
        trim_columns(out, cols = c(".variable_label_prefix", ".variable_label_suffix"))
      out <-
        validate_labels(out)

      out <-
        add_indep_to_chapter_structure(out)


      # An index is the average of all its questions, so the ones it is made
      # of do not depend on the test of each
      indices <- validate_indices(indices, data)
      is_index <- makes_index(chunk_templates$.template)
      all_entries <- out

      out <-
        remove_from_chapter_structure_if_non_significant(
          chapter_structure = out,
          data = data,
          hide_bi_entry_if_sig_above = hide_bi_entry_if_sig_above,
          always_show_bi_for_indep = always_show_bi_for_indep,
          progress = progress,
          log_file = log_file
        )


      out <-
        add_chunk_templates_to_chapter_structure(
          chapter_structure = out,
          chunk_templates = chunk_templates[!is_index, , drop = FALSE]
        )
      if (any(is_index)) {
        out <- dplyr::bind_rows(
          out,
          add_chunk_templates_to_chapter_structure(
            chapter_structure = vctrs::vec_slice(
              all_entries, !is.na(all_entries$.variable_name_dep)
            ),
            chunk_templates = chunk_templates[is_index, , drop = FALSE]
          )
        )
      }
      # Kept to name the variables, should none of them be left (GH #299), or
      # none of a chapter's (GH #310). Only the columns that takes, with one
      # row for each variable or pair of variables in each chapter. The
      # structure itself has a row for every template as well, and would
      # otherwise stay in memory until the function returns.
      before_type_match <- unique(as.data.frame(out)[
        intersect(
          c(
            "chapter",
            ".variable_name_dep", ".variable_type_dep",
            ".variable_name_indep", ".variable_type_indep"
          ),
          colnames(out)
        )
      ])
      out <- remove_from_chapter_structure_if_no_type_match(out, log_file = log_file)

      if (nrow(out) == 0) {
        warn_no_chunk_template_matched(before_type_match)
        return(out)
      }
      out <- add_index_to_chapter_structure(
        chapter_structure = out,
        data = data,
        indices = indices,
        log_file = log_file
      )
      if (nrow(out) == 0) {
        cli::cli_warn(c(
          "No chapter has anything to show: the templates only make indices, and no set of questions got one.",
          i = "{.fn propose_indices} shows why."
        ))
        return(out)
      }
      if ("chapter" %in% colnames(before_type_match)) {
        warn_chapters_without_chunk_template(before_type_match, out)
      }

      out <-
        dplyr::distinct(out, dplyr::pick(tidyselect::everything()), .keep_all = TRUE)


      validate_chapter_structure_has_not_chapter_with_all_vars(chapter_structure = out, data = data)


      log_unused_variables(
        chapter_structure = out,
        data = data,
        log_file = log_file
      )


      out <-
        set_chapter_structure_cols_as_factor_with_na(
          chapter_structure = out,
          data = data,
          chunk_template_names = chunk_templates$name
        )

      # The split may add `variable_group_dep` to `organize_by`, so both come
      # back: everything downstream must group by the extended vector.
      split <-
        split_chapter_structure_groups_if_single_y_bivariates(
          chapter_structure = out,
          data = data,
          single_y_bivariates_if_indep_cats_above = single_y_bivariates_if_indep_cats_above,
          single_y_bivariates_if_deps_above = single_y_bivariates_if_deps_above,
          variable_group_dep = variable_group_dep,
          organize_by = organize_by
        )
      out <- split$chapter_structure
      organize_by <- split$organize_by

      # After the split, so each split group gets its own id (object, chunk
      # and file names are derived per id).
      out <-
        add_group_id_to_chapter_structure(
          chapter_structure = out,
          grouping_vars = organize_by[organize_by %in% colnames(out)],
          variable_group_prefix = NULL
        )
    }


    out <- dplyr::grouped_df(data = out, vars = if (is.character(organize_by)) organize_by else character())


    out <-
      add_n_to_chapter_structure(
        chapter_structure = out,
        data = data,
        variable_name = ".n"
      )

    out <-
      remove_from_chapter_structure_if_n_below(
        chapter_structure = out,
        n_variable_name = ".n",
        hide_chunk_if_n_below = hide_chunk_if_n_below,
        log_file = log_file
      )

    out <-
      add_n_range_to_chapter_structure(
        chapter_structure = out,
        data = data,
        glue_template_1 = n_range_glue_template_1,
        glue_template_2 = n_range_glue_template_2,
        variable_name = ".n_range"
      )

    out <-
      add_n_cats_to_chapter_structure(
        chapter_structure = out,
        data = data,
        target_variable = ".variable_name_dep",
        variable_name_n_cats = ".n_cats_dep",
        variable_name_max_label_char = ".max_chars_labels_dep",
        variable_name_max_cat_char = ".max_chars_cats_dep",
        drop_na = TRUE
      )

    out <-
      add_n_cats_to_chapter_structure(
        chapter_structure = out,
        data = data,
        target_variable = ".variable_name_indep",
        variable_name_n_cats = ".n_cats_indep",
        variable_name_max_label_char = ".max_chars_labels_indep",
        variable_name_max_cat_char = ".max_chars_cats_indep",
        drop_na = TRUE
      )

    out <-
      add_max_chars_labels_to_chapter_structure(
        chapter_structure = out,
        target_variable = ".variable_label_suffix_dep",
        variable_name_max_label_char = ".max_chars_labels_dep"
      )

    out <-
      add_max_chars_labels_to_chapter_structure(
        chapter_structure = out,
        target_variable = ".variable_label_suffix_indep",
        variable_name_max_label_char = ".max_chars_labels_indep"
      )


    out <-
      add_n_vars_to_chapter_structure(
        chapter_structure = out,
        target_variable = ".variable_name_dep",
        variable_name = ".n_dep"
      )

    out <-
      add_n_vars_to_chapter_structure(
        chapter_structure = out,
        target_variable = ".variable_name_indep",
        variable_name = ".n_indep"
      )


    out <-
      add_obj_name_to_chapter_structure(
        chapter_structure = out,
        variable_name = ".obj_name",
        sep = sep_obj,
        ignore_vars = variable_group_dep,
        max_width = max_width_obj,
        make_unique = TRUE,
        to_lower = TRUE
      )

    out <-
      add_obj_name_to_chapter_structure(
        chapter_structure = out,
        variable_name = ".chunk_name",
        sep = sep_chunk,
        ignore_vars = variable_group_dep,
        max_width = max_width_chunk,
        make_unique = TRUE,
        to_lower = TRUE
      )

    out <-
      add_obj_name_to_chapter_structure(
        chapter_structure = out,
        variable_name = ".file_name",
        sep = sep_file,
        ignore_vars = variable_group_dep,
        max_width = max_width_file,
        make_unique = TRUE,
        to_lower = TRUE
      )

    if (isFALSE(keep_dep_indep_if_no_overlap)) {
      out <-
        remove_from_chapter_structure_if_no_overlap(
          chapter_structure = out, # Current
          data = data,
          log_file = log_file
        )
    }

    out <- arrange_arrangers_and_groups(
      chapter_structure = out,
      arrange_vars = arrange_section_by,
      group_by_vars = organize_by,
      na_first = na_first_in_section
    )

    check_chapter_structure_for_duplicates(chapter_structure = out, organize_by = organize_by)

    # Ensure chapter column is character before reordering and returning (GH #110)
    if ("chapter" %in% names(out) && !is.character(out$chapter)) {
      out$chapter <- as.character(out$chapter)
    }
    # Reorder output to match original chapter order (GH #110)
    # Use stable sort to preserve within-chapter ordering
    if ("chapter" %in% names(out) && length(original_chapter_order) > 1) {
      out <- out[order(match(out$chapter, original_chapter_order), seq_len(nrow(out))), , drop = FALSE]
    }
    out
  }
