#' Automatically Draft a Quarto Report
#'
#' @description
#' The `draft_report()` function takes a raw dataset (`data`-argument) and the
#' output from the `refine_chapter_overview()`-function as the
#' `chapter_structure`-argument and outputs a set of pre-populated qmd-files in the
#' specified `path`-folder. You can edit, render, and
#' ultimately publish these as usual with Quarto features in RStudio. See also
#' `{saros.post}`-package for post-processing tools.
#'
#' @details
#' Note that saros treats data as they are stored: numeric,
#' integer, factor, ordinal, character, and datetime. Currently, only
#' factor/ordinal and character are implemented.
#'
#' @inheritParams refine_chapter_overview
#' @param chapter_structure *What goes into each chapter and sub-chapter*
#'
#'   `obj:<data.frame>|obj:<tbl_df>` // Required
#'
#'   Data frame (or tibble, possibly grouped). One row per chapter. Should
#'   contain the columns 'chapter' and 'dep', Optionally 'indep' (independent
#'   variables) and other informative columns as needed.
#'
#' @param ... *Dynamic dots*
#'
#'   <[`dynamic-dots`](https://rlang.r-lib.org/reference/dyn-dots.html)>
#'
#'   Arguments forwarded to the corresponding functions that create the elements.
#'
#' @param title *Title of report*
#'
#'   `scalar<character>` // *default:* `NULL` (`optional`)
#'
#'   Added automatically to the YAML-header of the index.qmd and report.qmd-files.
#'   If `NULL`, no `title` field is written to those files.
#'
#'   Each chapter qmd-file instead receives its own value of the
#'   `chapter`-column as its YAML title, so chapters are titled correctly
#'   regardless of this argument.
#'
#' @param authors *Authors of entire report*
#'
#'   `vector<character>` // *default:* `NULL` (`optional`)
#'
#'   If NULL, infers from `chapter_structure[[authors_col]]`, and collates for entire report.
#'   If multiple authors per chapter, separate with semicolon. Ensure consistency.
#'
#' @param authors_col *Column name for author*
#'
#'   `scalar<character>` // *default:* `"author"` (`optional`)
#'
#'   Only used if it exists. Multiple authors are separated by semicolon (and optionally with a subsequent space).
#'
#' @param index_yaml_file,report_yaml_file *Path to YAML-file to insert into index.qmd and report.qmd respectively*
#'
#'   `scalar<character>` // *default:* `NULL` (`optional`)
#'
#'   Path to file used to insert header YAML, in index and report files.
#'
#' @param chapter_yaml_file *Path to YAML-file to insert into each chapter qmd-file*
#'
#'   `scalar<character>` // *default:* `NULL` (`optional`)
#'
#'   Path to file used to insert header YAML, in each chapter.
#'
#' @param index_filename *Index filename*
#'
#'   `scalar<character>` // *default:* `"index"` (`optional`)
#'
#'   The name of the main index Quarto file used as landing
#'   page for each report. Will link to a PDF (report.qmd) which collects all chapters.
#'
#' @param report_filename *Report filename*
#'
#'   `scalar<character>` // *default:* `"report"` (`optional`)
#'
#'   The name of the main report QMD-file used when compiling a complete report
#'   collecting all chapters in its folder (except itself).
#'   If provided, will be linked to in the index.
#'   If NULL, will generate a filename based on the report title, prefixed with "0_".
#'   To turn off, set `pdf=FALSE`.
#'
#'
#' @param report_includes_files *Whether report.qmd includes \{\{< include 'chapter.qmd' >\}\}*
#'
#'   `scalar<logical>` // *default:* `FALSE`
#'
#'   Useful to have in mesos reports. However, bear in mind that including other qmd files with conflicting YAML-headers might be risky.
#'
#'
#' @param report_includes_prefix *String before each file in report.qmd*
#'
#'   `scalar<string>` // *default:* `'{{< include "'`
#'
#'   The prefix placed before each of the chapters being included in the
#'   report.qmd file if `report_includes_files = TRUE`. Shown single-quoted
#'   because the value itself ends in the double quote that opens the included
#'   filename, which `report_includes_suffix` then closes with `'" >}}'`.
#'
#' @param report_includes_suffix *String after each file in report.qmd*
#'
#'   `scalar<string>` // *default:* `'" >}}'`
#'
#'   The suffix placed after each of the chapters being included in the
#'   report.qmd file if `report_includes_files = TRUE`. It opens with the
#'   double quote that closes the filename opened by
#'   `report_includes_prefix`, whose default is `'{{< include "'`.
#'
#' @param chapter_qmd_start_section_filepath,chapter_qmd_end_section_filepath,index_qmd_start_section_filepath,index_qmd_end_section_filepath,report_qmd_start_section_filepath,report_qmd_end_section_filepath *Path to qmd-bit for start/end of each qmd*
#'
#'   `scalar<character>` // *default:* `NULL` (`optional`)
#'
#'   Path to qmd-snippet placed before/after body of all chapter/index/report qmd-files.
#'
#'   **The contents are processed as a [glue::glue()] template**, with the
#'   chapter's own metadata available as `{.chapter}`, `{.variable_name_dep}`
#'   and so on. Braces that are meant to survive into the generated file must
#'   therefore be doubled: an R chunk has to open with ```` ```{{r}} ````, not
#'   ```` ```{r} ````, or the run aborts with `object 'r' not found`.
#'
#'   Note that a start section is no longer needed merely to make a chapter
#'   render. The default `chunk_templates` are namespace-qualified, and every
#'   generated chapter opens with a setup chunk attaching `saros` and `gt`, so
#'   a chapter renders as generated. A snippet is still the place for anything
#'   project-specific, including further `library()` calls if your own
#'   `chunk_templates` reach for other packages.
#'
#'   It is also the place for a ggplot2 theme. `saros::makeme()` leaves the
#'   look of the figures to the project, and without a theme the legend takes
#'   width from the bars and the axes have internal column names as titles.
#'   `vignette("vig_03_configure_report_cycle")` gives a theme to start from
#'   and a snippet that sets it.
#'
#' @param chapter_setup_packages *Packages attached at the top of each chapter*
#'
#'   `vector<character>` // *default:* `c("saros", "gt")` (`optional`)
#'
#'   Every generated chapter opens with a setup chunk attaching these, so that
#'   a chunk template calling `makeme(...)` or `gt(...)` unqualified still
#'   works. The default `chunk_templates` do not rely on this — they are
#'   namespace-qualified — but a project supplying its own templates written
#'   the older way does.
#'
#'   Set to `NULL` or `character()` to emit no setup chunk at all. That matters
#'   because neither `saros` nor `gt` is a dependency of this package: if your
#'   own `chunk_templates` need neither, attaching them would fail every
#'   chapter of a project that has not installed them.
#'
#' @param chapter_setup_parameters *Build `parameters` at the top of each chapter*
#'
#'   `scalar<logical>` // *default:* `TRUE` (`optional`)
#'
#'   Every generated chapter opens with a chunk that builds `parameters` from
#'   the `_metadata.yml` inheritance chain, using [aggregate_metadata_yml()],
#'   and falls back to `parameters$save = TRUE` when nothing in the chain sets
#'   it. The mesos `chunk_templates` read `parameters$save`, so without this a
#'   chapter generated without a `chapter_qmd_start_section_filepath` refers to
#'   an object nothing assigns.
#'
#'   The chunk leaves an existing `parameters` untouched, so a project that
#'   establishes its own — typically by sourcing a `general_formatting.R`
#'   earlier in the render — keeps it. A `save:` set anywhere in the
#'   `_metadata.yml` chain likewise wins over the fallback.
#'
#'   The chunk also gives `params` the content of `parameters` where the page
#'   has no `params` in its own YAML. The mesos `chunk_templates` read
#'   `params$mesos_var` and `params$mesos_group`. [setup_mesos()] writes both
#'   to the `_metadata.yml` files, and Quarto does not turn those into `params`.
#'   To render a mesos chapter by itself, set both under `params:` in the
#'   chapter's YAML.
#'
#'   Independent of `chapter_setup_packages`: suppressing the attached packages
#'   does not suppress this chunk. Set to `FALSE` if your project supplies
#'   `parameters` some other way.
#'
#' @param format *Quarto output format written into each file's YAML*
#'
#'   `scalar<character>` // *default:* `"html"` (`optional`)
#'
#'   Written as the `format:` field of the YAML front matter of every generated
#'   chapter, plus `index.qmd` and the combined report. The name of any format
#'   Quarto knows works, such as `"html"`, `"pdf"`, `"docx"`, or that of an
#'   extension, such as `"myextension-html"`. Options of the format cannot be
#'   given here.
#'
#'   Each file also sets the resolution of static figures, `fig-dpi`: 800, and
#'   96 for HTML, where the figures of the default chunk templates are
#'   interactive and a high resolution only makes the rendering slow. For
#'   sharper static figures in HTML, change the 96 in the file.
#'
#'   Ignored for any file whose YAML comes from a file instead: when
#'   `chapter_yaml_file`, `index_yaml_file` or `report_yaml_file` is supplied,
#'   that file provides the whole front matter, `format:` included. Supplying a
#'   YAML file remains the way to set anything beyond the format itself.
#'
#' @param path *Output path*
#'
#'   `scalar<character>` // *default:* `tempdir()` (`optional`)
#'
#'   Path to save all output. Defaults to a temporary directory.
#'
#' @param require_common_categories *Check common categories*
#'
#'   `scalar<logical>` // *default:* `TRUE` (`optional`)
#'
#'   Whether to check if all items share common categories. On by default: a
#'   section whose factor `dep` columns have no response category in common
#'   aborts the run, before any file is written. Set to `FALSE` to skip.
#'
#'
#' @param replace_heading_for_group *Replacing heading for group*
#'
#'  `named vector<character>` // *default:* `c("chapter" = ".chapter_number", ".variable_label_suffix_dep" = ".variable_name_dep", ".variable_label_suffix_indep" = ".variable_name_indep")`
#'
#'  Occasionally, one needs to replace the heading with another piece of information
#'  in the refined chapter_structure. For instance, one may want to organize output
#'  by variable_name_indep, but to display the variable_label_indep instead. Use
#'  the name for the replacement and the value for the original.
#'
#' @param ignore_heading_for_group *Ignore heading for group*
#'
#'  `vector<character>` // *default:* see Usage (`optional`)
#'
#'  Grouping columns of the refined chapter_structure for which to suppress the
#'  heading in the report output. Typically variable_name_dep,
#'  variable_name_indep, etc. Names must match the columns actually grouped on,
#'  i.e. the `organize_by`-argument of [refine_chapter_overview()]; an entry
#'  that is not a grouping column simply has no effect.
#'
#'  `.chapter_number` is suppressed by default because the chapter heading is
#'  written directly by the chapter file, so leaving it enabled produces two
#'  first-level headings. Remove it from this argument to get the chapter
#'  heading from the grouping machinery instead, which gives it a `{#sec-}`
#'  anchor and makes `prefix_heading_for_group`/`suffix_heading_for_group`
#'  apply to it.
#'
#'
#' @param prefix_heading_for_group,suffix_heading_for_group *Prefix and suffix headings*
#'
#'  `vector<named character>` // *default:* `NULL` (`optional`)
#'
#'  Names are heading_groups, values are the prefixes and suffixes. These are
#'  placed on their own lines, above and below the heading; to change the
#'  heading text itself use `glue_heading_for_group`. Note
#'  that prefixes should end with a `\n` as headings must begin on a new line.
#'
#'
#' @param glue_heading_for_group *Glue templates for heading text*
#'
#'  `vector<named character>` // *default:* `NULL` (`optional`)
#'
#'  Rewrites the text of the headings at one level of the grouping tree.
#'  Names are grouping columns, following the same rule as
#'  `ignore_heading_for_group`: they must match the columns actually grouped
#'  on, i.e. the `organize_by`-argument of [refine_chapter_overview()], and an
#'  entry that is not a grouping column simply has no effect. Note that this is
#'  the grouped column, not the one `replace_heading_for_group` may have chosen
#'  to supply the label -- with the defaults, `.variable_name_indep` rather
#'  than `.variable_label_suffix_indep`.
#'
#'  Values are [glue::glue()] templates in which `{heading}` is the heading
#'  text that would otherwise have been written. Because each grouping column
#'  occupies a fixed level, this targets a heading level:
#'  `c(.variable_name_indep = "By {tolower(heading)}")` turns
#'
#'  ```
#'  ## Self-efficacy
#'  ### Gender
#'  ```
#'
#'  into
#'
#'  ```
#'  ## Self-efficacy
#'  ### By gender
#'  ```
#'
#'  which reads correctly for someone who sees the sub-heading and the figure
#'  without the parent heading above them. Arbitrary R runs inside the braces,
#'  so `{sub("^(.)", "\\L\\1", heading, perl = TRUE)}` lowercases only the
#'  first letter, and a template needs no placeholder at all if a fixed
#'  heading is wanted.
#'
#'  The `{#sec-}` anchor is derived from the group's value rather than from the
#'  heading text, so changing a template moves no cross-reference and
#'  invalidates no Quarto `freeze` cache. A group listed in
#'  `ignore_heading_for_group` emits no heading and so is unaffected.
#'
#'
#' @param tabset_heading_for_group *Sections as tabs*
#'
#'  `vector<character>` // *default:* `NULL` (`optional`)
#'
#'  Grouping columns whose sections are shown as tabs next to each other, and
#'  not one below the other. `".variable_name_indep"` gives each question a tab
#'  for each independent variable, and `".template_name"` a tab for the figure
#'  and one for the table. The names are those of the `organize_by`-argument of
#'  [refine_chapter_overview()], except its first, which makes the chapters. Any
#'  other name stops the function.
#'
#'  The heading of a section is the text on its tab. A group in
#'  `ignore_heading_for_group` has no headings, so its tabs get their texts from
#'  `section_labels`. A section with no other beside it is not made a tab.
#'
#'  Tabs are for HTML. In other formats, such as Word and PDF, the sections
#'  stand one below the other, with their headings. Quarto leaves headings in
#'  tabs out of the table of contents of a page.
#'
#'
#' @param collapsible_heading_for_group *Sections that can be collapsed*
#'
#'  `vector<character>` // *default:* `NULL` (`optional`)
#'
#'  Grouping columns whose sections the reader can open and close, named as in
#'  `tabset_heading_for_group`. A column cannot be in both.
#'
#'  Below the heading of the section there is a line to click on, and the
#'  content of the section follows it. The heading stays visible, and in the
#'  table of contents, but headings in the content are left out of that table. A
#'  group in `ignore_heading_for_group` has no headings, so there the line has
#'  the text from `section_labels`, such as `Table`.
#'
#'  This too is for HTML. In other formats the whole content is shown, without
#'  the line. In HTML, each such section is a `<details>` element with the class
#'  `saros-collapsible`, for use in the CSS of a project.
#'
#'
#' @param all_collapsed *Whether the sections are closed at first*
#'
#'  `scalar<logical>` // *default:* `TRUE` (`optional`)
#'
#'  Whether the sections of `collapsible_heading_for_group` are closed when the
#'  page is opened.
#'
#'
#' @param section_labels *Texts on tabs and collapsible sections*
#'
#'  `vector<named character>` // *default:* see Usage (`optional`)
#'
#'  The texts for sections without a heading of their own. A name is a value of
#'  the grouping column, such as the name of a chunk template, and it is used
#'  instead of a heading too. Two names are special: `.no_indep` is for the
#'  results without an independent variable, next to those with one, and
#'  `.collapsible` is the line to click on below a heading.
#'
#'  The texts you give replace those with the same name, and the others stay as
#'  they are: `c(cat_plot_html = "Figur", cat_table_html = "Tabell")`.
#'
#'
#' @param write_qmd *Toggle whether to make qmd-files*
#'
#'   `scalar<logical>` // *default:* `TRUE`
#'
#'   Sometimes it is useful to only create chapter_dataset files if these have been updated,
#'   without having to overwrite the qmd files.
#'
#' @param attach_chapter_dataset *Toggle inclusion of datasets in qmd-files*
#'
#'   `scalar<logical>` // *default:* `TRUE`
#'
#'   Whether to save the data as an 'Rds'-file and load it at the top of each
#'   QMD-file, as `data_<chapter>`. Which data, and where, is set by
#'   `chapter_dataset`.
#'
#' @param chapter_dataset *The data each chapter loads*
#'
#'   `scalar<character>` // *default:* `"whole"`
#'
#'   * `"whole"`: `data` is saved once, as `data_report.rds` in `path`, and
#'     every chapter loads all of it.
#'   * `"chapter"`: each chapter folder gets an 'Rds'-file with the columns
#'     of that chapter and `auxiliary_variables`, and the chapter loads that.
#'     This is for chapters that are edited outside the project, each with
#'     its own data. A setting that names a variable of another chapter, such
#'     as a threshold of `saros::makeme()` named by variable, then stops the
#'     chapter.
#'
#'   Only used when `attach_chapter_dataset = TRUE`.
#'
#' @param display_rules *The display rules of the report*
#'
#'   `scalar<character>` // *default:* `NULL` (`optional`)
#'
#'   The path of a YAML file with settings of `saros::makeme()`, such as the
#'   thresholds of the `hide_for_crowd_if_*` rules. See
#'   [read_display_rules()] for the file. It is checked against `data` before
#'   anything is written, with every profile in it. Each chapter then gets a
#'   chunk, after the one that loads its data, that reads the file and sets
#'   the settings with `saros::global_settings_set()`. Changing a value in the
#'   file and rendering again is then enough.
#'
#'   The chunk gives the path from the folder of the Quarto project around
#'   `path`, where it finds the file from every page of a mesos report, and
#'   from `path` when there is no project.
#'
#' @param auxiliary_variables *Auxiliary variables to be included in datasets*
#'
#'   `vector<character>` // *default:* `NULL` (`optional`)
#'
#'   Column names in `data` that should always be included in the dataset of
#'   each chapter, with `chapter_dataset = "chapter"`. The whole dataset of
#'   `"whole"` has them anyway. Not publicly available.
#'
#' @param combined_report *Create a combined report?*
#'
#'   `scalar<logical>` // *default:* `TRUE` (`optional`)
#'
#'   Whether to create a qmd file that merges all chapters into
#'   a combined report.
#'
#' @param max_path_warning_threshold *Maximum number of characters in paths warning*
#'
#'   `scalar<integer>` // *default:* `260` (`optional`)
#'
#'   Microsoft has set an absolute limit of 260 characters for its Sharepoint/OneDrive
#'   file paths. This will mean that files with cache (hash suffixes are added) will
#'   quickly breach this limit. When set, a warning will be returned if files are found
#'   to be longer than this threshold. Also note that spaces count as three characters
#'   due to its URL-conversion: %20. To avoid test, set to Inf
#'
#' @param log_file *Path to log file*
#'
#'   `scalar<string>` // *default:* `NULL` (`optional`)
#'
#'   Path to a log file, which is appended to rather than overwritten. `NULL`,
#'   the default, disables logging entirely; nothing is written and no file is
#'   created.
#'
#'   When a path is given, the columns of `data` that this report does not use
#'   are recorded. `auxiliary_variables` counts as used, since those columns are
#'   deliberately carried into the chapter datasets — which is why this entry is
#'   worth having in addition to the one [refine_chapter_overview()] writes:
#'   that function has no `auxiliary_variables` argument, so its own list
#'   reports auxiliary columns as unused.
#'
#'   Nothing is written, and the file is therefore not created, when every
#'   column of `data` is used. An absent log file means there was nothing to
#'   report rather than that logging failed.
#'
#'   The same path may be passed to both functions; entries accumulate.
#'
#' @param qmd_engine *Traversal engine for the grouping tree*
#'
#'   `scalar<string>` // *default:* `"recursion"`
#'
#'   Which implementation walks the grouping tree when assembling each chapter.
#'   Both produce byte-identical output; this exists so the newer one can be
#'   adopted, benchmarked and backed out of independently.
#'
#'   - `"recursion"`: the original implementation. One R function call per
#'     node, so a deep `organize_by` is bounded by the expression nesting limit
#'     (`options("expressions")`) and by C stack size.
#'   - `"loop"`: the same traversal driven by an explicit stack, so depth is
#'     bounded by heap instead.
#'
#'   Equivalence is asserted in `tests/testthat/test-qmd_engines.R`, which
#'   compares the two engines' output byte-for-byte across several report
#'   shapes.
#'
#' @param serialized_format *Serialized format*
#'
#'   `scalar<string>` // *default:* `"rds"`
#'
#'   Format for serialized data when storing chapter dataset.
#'   Currently only `"rds"` is supported.
#'
#' @param data_filename_prefix *Removed*
#'
#'   Removed in saros.base 2.x. It never had an effect: the data file and the
#'   data object of each chapter are named `data_<chapter>`, whatever it was.
#'   A call that gives it stops, and says so.
#'
#'
#' @importFrom rlang !!!
#'
#' @return The `path`-argument.
#' @export
#'
#' @examples
#' \donttest{
#' ex_survey_ch_structure <-
#'   refine_chapter_overview(
#'     chapter_overview = ex_survey_ch_overview,
#'     data = ex_survey
#'   )
#' index_filepath <-
#'   draft_report(
#'     chapter_structure = ex_survey_ch_structure,
#'     data = ex_survey,
#'     path = tempdir()
#'   )
#'
#' # Recording which columns of `data` went unused. Write the log to a
#' # tempfile(), not to a bare filename -- a relative path would land in the
#' # user's working directory.
#' log_file <- tempfile(fileext = ".txt")
#' index_filepath_logged <-
#'   draft_report(
#'     chapter_structure = ex_survey_ch_structure,
#'     data = ex_survey,
#'     path = tempdir(),
#'     auxiliary_variables = "resp_status",
#'     log_file = log_file
#'   )
#' cat(readLines(log_file), sep = "\n")
#' }
draft_report <-
  function(data,
           chapter_structure,
           ...,
           path = tempdir(),
           title = NULL,
           authors = NULL,
           authors_col = "author",
           chapter_yaml_file = NULL,
           chapter_qmd_start_section_filepath = NULL,
           chapter_qmd_end_section_filepath = NULL,
           index_filename = "index",
           index_yaml_file = NULL,
           index_qmd_start_section_filepath = NULL,
           index_qmd_end_section_filepath = NULL,
           report_filename = "report",
           report_yaml_file = NULL,
           report_qmd_start_section_filepath = NULL,
           report_qmd_end_section_filepath = NULL,
           report_includes_files = FALSE,
           ignore_heading_for_group = c(
             ".template_name",
             ".variable_type_dep",
             ".variable_type_indep",
             ".variable_group_dep",
             ".chapter_number",
             "chapter"
           ),
           replace_heading_for_group = c(
             "chapter" = ".chapter_number",
             ".variable_label_suffix_dep" = ".variable_name_dep",
             ".variable_label_suffix_indep" = ".variable_name_indep"
           ),
           prefix_heading_for_group = NULL,
           suffix_heading_for_group = NULL,
           glue_heading_for_group = NULL,
           tabset_heading_for_group = NULL,
           collapsible_heading_for_group = NULL,
           all_collapsed = TRUE,
           section_labels = c(
             "cat_plot_html" = "Figure",
             "int_plot_html" = "Figure",
             "index_plot_html" = "Index",
             "cat_table_html" = "Table",
             "int_table_html" = "Table",
             "chr_table" = "Answers",
             ".no_indep" = "All",
             ".collapsible" = "Show or hide"
           ),
           chapter_setup_packages = c("saros", "gt"),
           chapter_setup_parameters = TRUE,
           format = "html",
           require_common_categories = TRUE, # Not in use, should be merged with chunk_templates?
           # Formats and attachments
           combined_report = TRUE,
           write_qmd = TRUE,
           attach_chapter_dataset = TRUE,
           chapter_dataset = c("whole", "chapter"),
           display_rules = NULL,
           auxiliary_variables = NULL,
           serialized_format = "rds", # For attach_chapter_dataset
           max_path_warning_threshold = 260, # Tidy up argument name: max_width_path_warning. Keep here
           data_filename_prefix = NULL,
           report_includes_prefix = '{{< include "',
           report_includes_suffix = '" >}}',
           qmd_engine = c("recursion", "loop"),
           log_file = NULL) {
    check_data_filename_prefix_removed(!missing(data_filename_prefix))

    args <- utils::modifyList(
      as.list(environment()),
      rlang::list2(...)
    )


    args <- validate_draft_report_args(params = args)
    # Matched here, before anything is written, so that a wrong value is
    # reported against this call (GH #394).
    args$chapter_dataset <- rlang::arg_match(chapter_dataset)
    # A wrong value stops the call, where the siblings of these arguments give a
    # warning and use the default: a report without its tabs is a different one
    # (GH #50, #72).
    check_section_layout(
      tabset_heading_for_group = tabset_heading_for_group,
      collapsible_heading_for_group = collapsible_heading_for_group,
      all_collapsed = all_collapsed,
      section_labels = section_labels,
      prefix_heading_for_group = args$prefix_heading_for_group,
      chapter_structure = chapter_structure,
      call = rlang::current_env()
    )
    # Checked against the whole data, every profile included, before anything
    # is written (GH #335).
    if (!is.null(display_rules)) {
      check_display_rules_for_report(display_rules, data = data)
    }


    # `combined_report` defaults to TRUE and `report_includes_files` to FALSE,
    # so the shipped combination writes a `report.qmd` and leaves it with no
    # chapters in it (GH #119). Quarto renders that file without complaint,
    # into a document whose entire body is the title, which is why it reads as
    # "the report setup does not work" rather than as an error.
    #
    # Reported rather than corrected: flipping either default would change the
    # generated output of every existing caller. Raised before anything is
    # written, so it arrives with the run rather than after it.
    #
    # `cli_inform()` rather than `cli_warn()` deliberately. This fires on the
    # *default* pairing, so a warning would fire on essentially every call --
    # 55 times across this package's own suite -- which is the shape that
    # trains people to ignore warnings. A message is also what draft_report()
    # already uses to report a defaulted argument ("`chunk_templates` is NULL.
    # Using global defaults."), so this arrives in the console the same way.
    if (isTRUE(args$combined_report) && !isTRUE(args$report_includes_files)) {
      # `report_filename` is documented and validated as accepting NULL, in
      # which case gen_qmd_file() names the file from the title instead. Naming
      # a file here would then mean pasting onto nothing -- `paste0(NULL,
      # ".qmd")` is `".qmd"`, a plausible-looking filename that is not the one
      # written -- so the message describes the file rather than naming it.
      combined_file <- if (rlang::is_string(args$report_filename)) {
        cli::format_inline("{.file {paste0(args$report_filename, '.qmd')}}")
      } else {
        "the combined report file"
      }
      cli::cli_inform(c(
        "!" = "{.arg combined_report} is {.code TRUE} but {.arg report_includes_files} is {.code FALSE}, so {combined_file} will contain no chapters.",
        i = "Set {.code report_includes_files = TRUE} to include them, or {.code combined_report = FALSE} to stop writing the file."
      ))
    }


    data <- ungroup_data(data)


    # Checked before anything is written, so a mismatch does not leave a
    # half-generated report behind.
    #
    # `current_env()` is this frame, so cli_abort() reports the failure against
    # the user's own `draft_report(...)` call. `caller_env()` here would name
    # whatever called draft_report() instead, which is one frame too far out.
    if (isTRUE(args$require_common_categories)) {
      check_common_categories_in_sections(
        chapter_structure = chapter_structure,
        data = data,
        call = rlang::current_env()
      )
    }


    all_authors <- get_authors(data = chapter_structure, col = args$authors_col)


    chapter_filepaths <-
      gen_qmd_chapters(
        chapter_structure = chapter_structure,
        data = data,
        path = args$path,
        ignore_heading_for_group = args$ignore_heading_for_group,
        replace_heading_for_group = args$replace_heading_for_group,
        prefix_heading_for_group = args$prefix_heading_for_group,
        suffix_heading_for_group = args$suffix_heading_for_group,
        glue_heading_for_group = args$glue_heading_for_group,
        section_layout = section_layout(
          tabset = tabset_heading_for_group,
          collapsible = collapsible_heading_for_group,
          collapsed = all_collapsed,
          labels = section_labels
        ),
        chapter_setup_packages = args$chapter_setup_packages,
        chapter_setup_parameters = args$chapter_setup_parameters,
        format = args$format,
        chapter_yaml_file = args$chapter_yaml_file,
        chapter_qmd_start_section_filepath = args$chapter_qmd_start_section_filepath,
        chapter_qmd_end_section_filepath = args$chapter_qmd_end_section_filepath,
        write_qmd = args$write_qmd,
        attach_chapter_dataset = args$attach_chapter_dataset,
        chapter_dataset = args$chapter_dataset,
        display_rules = if (!is.null(display_rules)) display_rules_path_for_chapters(display_rules, args$path),
        auxiliary_variables = args$auxiliary_variables,
        serialized_format = args$serialized_format,
        qmd_engine = args$qmd_engine
      )

    processed_files <- chapter_filepaths



    if (isTRUE(args$combined_report)) {
      report_filepath <-
        gen_qmd_file(
          path = args$path,
          filename = args$report_filename,
          yaml_file = args$report_yaml_file,
          format = args$format,
          qmd_start_section_filepath = args$report_qmd_start_section_filepath,
          qmd_end_section_filepath = args$report_qmd_end_section_filepath,
          chapter_structure = args$chapter_structure,
          include_files = if (isTRUE(args$report_includes_files)) sort(basename(chapter_filepaths)),
          title = args$title,
          authors = all_authors,
          output_formats = NULL,
          output_filename = NULL,
          includes_prefix = report_includes_prefix,
          includes_suffix = report_includes_suffix,
          call = rlang::caller_env()
        )
      processed_files <- c(processed_files, report_filepath)
    }

    index_filepath <-
      gen_qmd_file(
        path = args$path,
        filename = args$index_filename,
        yaml_file = args$index_yaml_file,
        format = args$format,
        qmd_start_section_filepath = args$index_qmd_start_section_filepath,
        qmd_end_section_filepath = args$index_qmd_end_section_filepath,
        chapter_structure = args$chapter_structure,
        title = args$title,
        authors = all_authors,
        output_formats = if (!is.null(args$report_yaml_file)) find_yaml_formats(args$report_yaml_file),
        output_filename = if (rlang::is_string(args$report_filename)) {
          stringi::stri_replace_first_regex(str = args$report_filename, pattern = "^_", replacement = "")
        } else if (isTRUE(args$combined_report)) {
          # report_filename = NULL: gen_qmd_file() named the report from the
          # title, so take the name it wrote rather than re-deriving one.
          stringi::stri_replace_first_regex(basename(report_filepath), "[.]qmd$", "")
        },
        call = rlang::caller_env()
      )
    processed_files <- c(processed_files, index_filepath)


    validate_path_lengths_on_win(
      path = args$path,
      max_path_warning_threshold = max_path_warning_threshold
    )


    # Written last, so the log describes a run that actually completed rather
    # than one that aborted partway through. (This is where the argument's
    # original run-time entry lived before c73000f dropped the timing and left
    # `log_file` wired to nothing.)
    #
    # `draft_report()` does not call `refine_chapter_overview()` -- it receives
    # an already-refined `chapter_structure` -- so none of the removal helpers
    # that take a `log_file` are on this path, and there is nothing to thread
    # through. `log_unused_variables()` is the one existing logger whose inputs
    # this function has, and it is the only caller able to supply
    # `auxiliary_variables`: `refine_chapter_overview()` has no such argument,
    # so its own call reports auxiliary columns as unused even though they are
    # deliberately carried into the chapter datasets.
    #
    # Guarded on the path rather than called unconditionally, because
    # `log_unused_variables()` also informs via cli irrespective of `log_file`.
    # Calling it always would add a message to every existing `draft_report()`
    # call; with the default (`log_file = NULL`) behaviour is unchanged.
    if (is_string(args$log_file)) {
      log_unused_variables(
        data = data,
        chapter_structure = chapter_structure,
        auxiliary_variables = args$auxiliary_variables,
        log_file = args$log_file
      )
    }


    stringi::stri_replace_all_regex(processed_files, pattern = "\\\\+", replacement = "/")
  }
