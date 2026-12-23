#' Create directory structure for mesos reports (improved version)
#'
#' This is an improved, easier-to-use version of [setup_mesos()]. It creates the
#' directory structure, QMD stub files, and YAML metadata files needed for mesos
#' (multi-group) reports without requiring manual working directory management.
#'
#' @param main_directory String. Path to where the structure will be created. Can be
#'   an absolute path or relative path. The path will be created if it doesn't exist.
#'   Unlike [setup_mesos()], this parameter is required and has no default to avoid
#'   accidental file creation in unexpected locations.
#' @param files_to_process Character vector of paths to template QMD files to use
#'   as the basis for creating stub files. These files should typically have
#'   filenames starting with underscore (e.g., `_report.qmd`). They can be in
#'   `main_directory` or anywhere else on the same drive, except in the folders
#'   of the mesos variables. Where they are not in `main_directory`, it gets a
#'   stub that leads on to them. If it has a file of the same name already, the
#'   pages use that file instead. The pages are named after the files, so each
#'   file needs a name of its own.
#' @param mesos_groups A named list or data frame specifying the grouping structure.
#'   - If a **named list**: names are mesos variable names, values are character
#'     vectors of group names. Example: `list(region = c("North", "South", "East"))`
#'   - If a **data frame**: Use the same format as [setup_mesos()] - a list of
#'     single-column data frames with optional variable labels. The columns
#'     of the titles and parents of the groups, and the names of the list,
#'     work as in [setup_mesos()] (see its section Parents).
#' @param mesos_var_subfolder Optional character vector. Subfolder path(s) within
#'   each mesos variable folder where group folders should be placed. Default is
#'   no subfolder (empty character vector). A value containing `/` or `\` creates
#'   nested directories, so `"reports/Q1"` places the group folders in
#'   `<mesos_var>/reports/Q1/`.
#' @param files_taking_title Character vector of filenames that should receive
#'   title metadata. Default is `c("index.qmd", "report.qmd")`.
#' @param subtitle_separator String or NULL. If a string, adds title and subtitle
#'   fields to `_metadata.yml` files in the deepest child folders. The subtitle
#'   is a concatenation of the output directory basename, mesos variable label,
#'   and group name. Default is `" - "`. Set to `NULL` to disable.
#' @param include_prefix,include_suffix Strings for the include directive in stub
#'   QMD files. Default creates Quarto-style includes: `{{< include "..." >}}`
#' @param read_syntax_pattern,read_syntax_replacement Strings, a regex pattern to
#'   search for in `files_to_process` and what to replace it by. **This changes
#'   the source files.** A chapter from [draft_report()] reads its data with a
#'   path that is right from its own folder, but the pages are rendered from the
#'   folders of the groups. The default makes such a path lead from the pages to
#'   the folder of the source file. When that is `main_directory`, it puts
#'   `../../` in front of it, and one more `../` for each folder in
#'   `mesos_var_subfolder` and for each level of parents. Where the pages of
#'   the mesos variables lie at different depths, it takes the path from the
#'   folder of the Quarto project, as [setup_mesos()] does (see its section
#'   Pages at different depths). It leaves absolute paths alone, as well as paths
#'   that start with `../` or `./`, so the function can be run again on the same
#'   files. Where the pages lie at different depths, a path that starts with
#'   `../` stops the function instead, as it is right for one depth only. It
#'   also leaves all paths alone in a project with `execute-dir: project`,
#'   where they are right as they are. Set
#'   `read_syntax_pattern = NULL` to leave the source files unchanged. A
#'   replacement of your own is one string, or one for each of
#'   `files_to_process`.
#' @param search Flag. Whether the pages of the mesos groups are in the search
#'   of a Quarto website. The default, `FALSE`, writes `search: false` to the
#'   `_metadata.yml` of the folder of each mesos variable and of each group, so
#'   that the pages below them are left out of the search. With `TRUE`, the
#'   setting is not written, and a run with `TRUE` takes out what an earlier run
#'   wrote.
#'
#' @return Invisibly returns a list with `main_directory`, `files_to_process`,
#'   `mesos_df` (the groups as the data frames that [setup_mesos()] takes) and
#'   `left_out`. A group name that is NA, empty or spaces alone is left out,
#'   and the function says how many it left out of each mesos variable.
#'   `left_out` is a data frame of them, with the columns `mesos_var`,
#'   `group` (`NA`), `n` and `reason`, and no rows when nothing was left out.
#'   It also has `folders`, a data frame of the folder of each group, with
#'   the columns `mesos_var`, `group`, `folder` and `parent_levels`, as
#'   [mesos_leave_out()] takes it.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Simple example with a named list
#' setup_mesos_structure(
#'   main_directory = "reports/2024",
#'   files_to_process = c("_report.qmd", "_index.qmd"),
#'   mesos_groups = list(
#'     region = c("North", "South", "East", "West"),
#'     department = c("Sales", "Marketing", "IT")
#'   )
#' )
#'
#' # With subfolder and custom labels
#' setup_mesos_structure(
#'   main_directory = "./output",
#'   files_to_process = "_analysis.qmd",
#'   mesos_groups = list(
#'     country = c("Norway", "Sweden", "Denmark")
#'   ),
#'   mesos_var_subfolder = "reports/Q1"
#' )
#' }
setup_mesos_structure <- function(
    main_directory,
    files_to_process,
    mesos_groups,
    mesos_var_subfolder = character(),
    files_taking_title = c("index.qmd", "report.qmd"),
    subtitle_separator = " - ",
    include_prefix = '{{< include \"',
    include_suffix = '\" >}}',
    read_syntax_pattern = "readRDS\\('(?!\\.\\.?/|[/~\\\\]|[A-Za-z]+:)",
    read_syntax_replacement = default_read_syntax_replacement(
      files_to_process, main_directory, mesos_groups, mesos_var_subfolder
    ),
    search = FALSE) {
  ## Input validation

  # Validate main_directory
  if (missing(main_directory) || !rlang::is_string(main_directory)) {
    cli::cli_abort("{.arg main_directory} is required and must be a single string path.")
  }

  # Normalize to absolute path to avoid reliance on working directory
  main_directory <- normalizePath(main_directory, mustWork = FALSE, winslash = "/")

  # Validate files_to_process
  if (missing(files_to_process) || !is.character(files_to_process) || length(files_to_process) == 0) {
    cli::cli_abort("{.arg files_to_process} is required and must be a character vector of file paths.")
  }

  # Normalize template file paths
  files_to_process <- normalizePath(files_to_process, mustWork = TRUE, winslash = "/")

  # Check files exist
  missing_files <- files_to_process[!file.exists(files_to_process)]
  if (length(missing_files) > 0) {
    cli::cli_abort(c(
      "{.arg files_to_process} contains paths to files that don't exist:",
      "x" = "{missing_files}"
    ))
  }

  # Check for underscore prefix in template files
  check_files <- stringi::stri_extract_last_regex(files_to_process, pattern = "/[^_/\\\\]+$")
  check_files <- check_files[!is.na(check_files)]
  if (length(check_files) > 0) {
    cli::cli_warn(c(
      "!" = "Template files are expected to have filenames starting with underscore for most mesos setups.",
      "i" = "These files do not: {check_files}"
    ))
  }

  # Validate and convert mesos_groups
  if (missing(mesos_groups)) {
    cli::cli_abort("{.arg mesos_groups} is required.")
  }

  mesos_df <- convert_mesos_groups_to_df(mesos_groups)

  # Validate other parameters
  if (!inherits(files_taking_title, "character")) {
    cli::cli_abort("{.arg files_taking_title} must be a character vector, not {.obj_type_friendly {files_taking_title}}")
  }
  if (!rlang::is_string(include_prefix)) {
    cli::cli_abort("{.arg include_prefix} must be a string, not {.obj_type_friendly {include_prefix}}")
  }
  if (!rlang::is_string(include_suffix)) {
    cli::cli_abort("{.arg include_suffix} must be a string, not {.obj_type_friendly {include_suffix}}")
  }
  # The source files were not touched before GH #330, so a project that renders
  # has paths that are right already: corrected by hand, absolute, or run from
  # the project folder. The default pattern passes over the first two, and the
  # last one is settled here. Settled before `read_syntax_replacement` can be
  # set below.
  default_replacement <- missing(read_syntax_replacement)
  is_default <- missing(read_syntax_pattern) && default_replacement
  runs_from_project <- is_default && runs_in_project_folder(main_directory)
  # A data path from the pages, as a run for pages at one depth writes, is
  # right for one depth only (GH #338). The default pattern passes over it, so
  # it is looked for here.
  if (default_replacement && rlang::is_string(read_syntax_pattern) && nzchar(read_syntax_pattern) &&
    !runs_from_project && mesos_depths_differ(mesos_df, mesos_var_subfolder)) {
    check_paths_from_pages(files_to_process)
  }
  # Without a path to replace, the default replacement, which needs a Quarto
  # project where the pages lie at different depths, is not made.
  if (default_replacement && (!isTRUE(nzchar(read_syntax_pattern)) || (
    rlang::is_string(read_syntax_pattern) &&
      length(files_with_match(files_to_process, read_syntax_pattern)) == 0))) {
    read_syntax_replacement <- NULL
  }
  validate_read_syntax(read_syntax_pattern, read_syntax_replacement, files_to_process)
  if (!rlang::is_bool(search)) {
    cli::cli_abort("{.arg search} must be TRUE or FALSE, not {.obj_type_friendly {search}}.")
  }

  adjust_paths <- isTRUE(nzchar(read_syntax_pattern)) &&
    !is.null(read_syntax_replacement) && all(nzchar(read_syntax_replacement)) &&
    !runs_from_project

  ## Create the structure

  cli::cli_alert_info("Creating mesos structure in {.path {main_directory}}")

  stubs <- create_mesos_stubs_from_main_files(
    mesos_df = mesos_df,
    main_directory = main_directory,
    mesos_var_subfolder = mesos_var_subfolder,
    files_to_process = files_to_process,
    files_taking_title = files_taking_title,
    subtitle_separator = subtitle_separator,
    prefix = include_prefix,
    suffix = include_suffix,
    search = search
  )
  is_used <- stubs$is_used

  if (adjust_paths) {
    before <- lapply(files_to_process, readLines, warn = FALSE)
    adjust_data_paths(files_to_process, read_syntax_pattern, read_syntax_replacement, is_used)
    after <- lapply(files_to_process, readLines, warn = FALSE)
    n_changed <- mapply(function(x, y) sum(x != y), before, after)
    if (sum(n_changed) > 0) {
      cli::cli_alert_info("Changed the data path on {sum(n_changed)} line{?s} of {.file {basename(files_to_process[n_changed > 0])}}, to be right from the folders of the groups")
    }
  }

  # The group names that convert_mesos_groups_to_df() dropped as NA or empty
  # (GH #211): what was given for each mesos variable, less what it kept.
  legacy <- is_legacy_format(mesos_groups)
  n_given <- if (is.data.frame(mesos_groups) && !legacy) {
    rep(nrow(mesos_groups), ncol(mesos_groups))
  } else {
    vapply(mesos_groups, NROW, integer(1), USE.NAMES = FALSE)
  }
  left_out <- mesos_df_left_out(mesos_df, n_before = n_given, reason = "no group name (NA or empty)")
  inform_left_out(left_out, unit = if (legacy) "row" else "value")

  cli::cli_alert_success("Mesos structure created successfully")

  invisible(list(
    main_directory = main_directory,
    files_to_process = files_to_process,
    mesos_df = mesos_df,
    left_out = left_out,
    folders = stubs$folders
  ))
}


# Do the chunks of the pages below `path` run in the folder of the Quarto
# project? Quarto runs them in the folder of the page unless the project sets
# `execute-dir: project`.
#
# A project file that cannot be read is Quarto's to report, not a reason to stop
# here.
runs_in_project_folder <- function(path) {
  root <- find_quarto_project_root(fs::path_norm(fs::path_abs(path)))
  if (is.null(root)) {
    return(FALSE)
  }
  for (file in fs::path(root, c("_quarto.yml", "_quarto.yaml"))) {
    contents <- tryCatch(suppressWarnings(read_metadata_file(file)), error = function(e) NULL)
    if (is.list(contents[["project"]]) &&
      identical(contents[["project"]][["execute-dir"]], "project")) {
      return(TRUE)
    }
  }
  FALSE
}


#' Convert mesos_groups to internal data frame format
#'
#' @param mesos_groups Named list or data frame
#' @return List of single-column data frames (internal format)
#' @keywords internal
convert_mesos_groups_to_df <- function(mesos_groups) {
  # Validate input
  validate_mesos_groups(mesos_groups)

  # Handle different formats
  if (is_legacy_format(mesos_groups)) {
    return(handle_legacy_format(mesos_groups))
  }

  if (is_named_list(mesos_groups)) {
    return(handle_named_list(mesos_groups))
  }

  if (is.data.frame(mesos_groups)) {
    return(handle_data_frame(mesos_groups))
  }

  cli::cli_abort(c(
    "{.arg mesos_groups} must be one of:",
    "*" = "A named list (e.g., list(region = c('North', 'South'))",
    "*" = "A data frame with columns representing mesos variables",
    "*" = "A list of single-column data frames (legacy format from setup_mesos)",
    "i" = "Got: {.obj_type_friendly {mesos_groups}}"
  ))
}

# Helper functions

validate_mesos_groups <- function(mesos_groups) {
  if (is.null(mesos_groups)) {
    cli::cli_abort("{.arg mesos_groups} cannot be NULL.")
  }
}

is_legacy_format <- function(mesos_groups) {
  is.list(mesos_groups) && all(vapply(mesos_groups, is.data.frame, FUN.VALUE = logical(1)))
}

handle_legacy_format <- function(mesos_groups) {
  # The names are kept: they name the folders of the elements with a title or
  # parents (GH #338).
  out <- lapply(seq_along(mesos_groups), function(i) {
    df <- mesos_groups[[i]]

    if (ncol(df) == 0) {
      cli::cli_abort(c(
        "Data frame {i} in {.arg mesos_groups} has no columns.",
        "i" = "Each data frame should have 1-2 columns: group names (required) and abbreviations (optional)."
      ))
    }

    # Filter rows, not columns (GH #248).
    #
    # This used to be `df[[1]] <- clean_group_data(df[[1]])` with the same for
    # `df[[2]]`. clean_group_data() drops NA, "" and spaces alone, so it can
    # hand back a vector shorter than the column it replaces, and
    # `[[<-.data.frame` then
    # recycles that vector back over the original number of rows: the group
    # names and their abbreviations came out of step, and one group's value was
    # silently copied onto another. Where the length did not divide evenly it
    # failed instead, inside `[[<-.data.frame`.
    #
    # A missing group name is what makes a row unusable, so the row is what
    # goes -- taking its abbreviation with it. NA in the group column has always
    # been ignored silently here, and `?setup_mesos` documents that for
    # `mesos_df`; "" is treated the same way, as it was before, and spaces alone
    # too (GH #369).
    #
    # Row-subsetting costs the columns their attributes (GH #254): `[
    # .data.frame` subsets each column with `[`, which keeps names/dim/dimnames
    # and drops everything else -- a `label` among them. extract_mesos_metadata()
    # reads that label through get_raw_labels(col_pos = 1), so losing it made a
    # labelled data frame come out with the bare column name as its display name
    # here, while the same input through setup_mesos() kept the label. Labels
    # belong on this path: handle_named_list() and handle_data_frame() both set
    # one explicitly, and this was the only one of the three that did not.
    #
    # Only `label` is restored, because that is the only attribute anything
    # downstream reads, and by position rather than by name, because a legacy
    # data frame may repeat a column name. No column-name fallback is added:
    # extract_mesos_metadata() already has one (GH #188).
    labels <- lapply(df, function(column) attr(column, "label"))

    # Spaces alone are no group name either, as in setup_mesos() and
    # mesos_df_from_data() (GH #369).
    keep <- !is_no_group_name(df[[1]])
    df <- df[keep, , drop = FALSE]

    if (nrow(df) == 0) {
      cli::cli_abort(c(
        "Data frame {i} in {.arg mesos_groups} has no usable group names.",
        "i" = "Group names must be non-empty and not {.val {NA}} or spaces alone."
      ))
    }

    # The abbreviation column is deliberately not filtered. An empty or missing
    # abbreviation is a fault, not a row to drop, and dropping it is what
    # shortened the column in the first place. Both spellings of "absent" are
    # normalised to "" so that validate_mesos_groups_abbr() (GH #244) rejects
    # it as an empty abbreviation, naming the group it belongs to, instead of
    # the fault reaching the user as a fabricated duplicate.
    if (ncol(df) >= 2 && !startsWith(names(df)[2], ".")) {
      abbr <- as.character(df[[2]])
      abbr[is.na(abbr)] <- ""
      df[[2]] <- abbr
    }

    # After the abbreviation column has been rebuilt, so that replacing it does
    # not undo the restoration.
    for (k in seq_along(labels)) {
      if (!is.null(labels[[k]])) attr(df[[k]], "label") <- labels[[k]]
    }

    df
  })
  names(out) <- names(mesos_groups)
  out
}

is_named_list <- function(mesos_groups) {
  is.list(mesos_groups) && !is.data.frame(mesos_groups)
}

handle_named_list <- function(mesos_groups) {
  if (is.null(names(mesos_groups)) || any(names(mesos_groups) == "")) {
    cli::cli_abort(c(
      "{.arg mesos_groups} must be a named list.",
      "i" = "Example: list(region = c('North', 'South'), department = c('Sales', 'IT'))"
    ))
  }

  lapply(names(mesos_groups), function(var_name) {
    groups <- clean_group_data(mesos_groups[[var_name]])

    df <- data.frame(groups, stringsAsFactors = FALSE)
    names(df) <- var_name
    attr(df[[1]], "label") <- var_name
    df
  })
}

handle_data_frame <- function(mesos_groups) {
  if (ncol(mesos_groups) == 0) {
    cli::cli_abort("{.arg mesos_groups} data frame has no columns.")
  }

  out <- lapply(seq_len(ncol(mesos_groups)), function(i) {
    col_data <- clean_group_data(mesos_groups[[i]])
    col_name <- names(mesos_groups)[i]

    df <- data.frame(group = col_data, stringsAsFactors = FALSE)
    names(df) <- col_name

    label <- attr(mesos_groups[[i]], "label")
    if (!is.null(label)) {
      attr(df[[1]], "label") <- label
    } else {
      attr(df[[1]], "label") <- col_name
    }

    df
  })

  Filter(Negate(is.null), out)
}

# Helper function to clean group data
#
# Only for the paths that build a data frame *from* a bare vector --
# handle_named_list() and handle_data_frame(). There is no second column to
# fall out of step with there, so shortening the vector is safe. Do not use it
# to clean a column of an existing data frame in place: assigning a shortened
# vector back makes `[[<-.data.frame` recycle it over the original rows (GH
# #248). handle_legacy_format() filters rows instead, and carries its own
# emptiness check because it can say which of the data frames was empty.
clean_group_data <- function(groups) {
  groups <- as.character(groups)

  groups <- groups[!is_no_group_name(groups)]

  if (!is.character(groups) || length(groups) == 0) {
    cli::cli_abort("Group data must be a non-empty character vector.")
  }

  groups
}
