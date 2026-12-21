# Helper: Stop a call of draft_report() that gives `data_filename_prefix` (GH #395)
#
# draft_report() validated it and never passed it on, so the data of a chapter
# was `data_<chapter>` whatever it was. Passing it on would not have helped:
# every chunk template refers to `data_{.chapter_foldername}`. A YAML file of
# write_default_draft_report_args() written before 2.x has a line for it, which
# is why the message mentions that file. Checked before anything is written.
check_data_filename_prefix_removed <- function(given, call = rlang::caller_env()) {
  if (!isTRUE(given)) {
    return(invisible(NULL))
  }
  cli::cli_abort(c(
    "{.arg data_filename_prefix} was removed from {.fn draft_report} in saros.base 2.x.",
    "i" = "It never had an effect: the data file and the data object of each chapter are named {.code data_<chapter>}, whatever it was. Leave it out of the call.",
    "i" = "If it comes from a YAML file written by {.fn write_default_draft_report_args}, delete its line there.",
    "i" = "To stay on the 1.x line of saros.base instead, install it with {.code pak::pak(\"NIFU-NO/saros.base@v1\")}."
  ), call = call)
}

# Helper: Check if argument is a scalar finite numeric
is_scalar_finite_doubleish <- function(x) {
  is.numeric(x) && length(x) == 1 && is.finite(x)
}

# Helper: Check if argument is a boolean
is_bool <- function(x) {
  is.logical(x) && length(x) == 1 && !is.na(x)
}

# Helper: Create validator that warns and uses defaults instead of aborting
create_arg_validator_with_default <- function(env) {
  function(target, param_name, validation_fun) {
    if (!validation_fun(target[[param_name]])) {
      default <- env[[param_name]]
      cli::cli_warn(paste0("{.arg {(param_name)}} is invalid (it is {.obj_type_friendly {target[[param_name]]}}, and specified as {target[[param_name]]}). Using default: {default}"))
      default
    } else {
      target[[param_name]]
    }
  }
}

# Helper: Get validation rules for draft_report parameters
get_draft_report_validation_rules <- function(params, env, core_chapter_structure_cols) {
  list(
    # Data frames
    data = list(fun = function(x) inherits(x, "data.frame") || inherits(x, "survey")),
    chapter_structure = list(fun = function(x) validate_chapter_structure(x, core_chapter_structure_cols = core_chapter_structure_cols)),

    # Character vectors (not enums)
    auxiliary_variables = list(fun = function(x) is.null(x) || (is.character(x) && all(x %in% colnames(params$data)))),
    path = list(fun = function(x) is_string(x)),
    chapter_yaml_file = list(fun = function(x) is.null(x) || (is_string(x) && file.exists(x))),
    index_yaml_file = list(fun = function(x) is.null(x) || (is_string(x) && file.exists(x))),
    report_yaml_file = list(fun = function(x) is.null(x) || (is_string(x) && file.exists(x))),
    chapter_qmd_start_section_filepath = list(fun = function(x) is.null(x) || (is_string(x) && file.exists(x))),
    chapter_qmd_end_section_filepath = list(fun = function(x) is.null(x) || (is_string(x) && file.exists(x))),
    index_qmd_start_section_filepath = list(fun = function(x) is.null(x) || (is_string(x) && file.exists(x))),
    index_qmd_end_section_filepath = list(fun = function(x) is.null(x) || (is_string(x) && file.exists(x))),
    report_qmd_start_section_filepath = list(fun = function(x) is.null(x) || (is_string(x) && file.exists(x))),
    report_qmd_end_section_filepath = list(fun = function(x) is.null(x) || (is_string(x) && file.exists(x))),
    index_filename = list(fun = function(x) is_string(x) || is.null(x)),
    report_filename = list(fun = function(x) is_string(x) || is.null(x)),
    ignore_heading_for_group = list(fun = function(x) is.null(x) || is.character(x) && !rlang::is_named(x)),
    replace_heading_for_group = list(fun = function(x) is.null(x) || (is.character(x) && rlang::is_named(x) && sum(duplicated(names(x))) == 0)),
    prefix_heading_for_group = list(fun = function(x) is.null(x) || (is.character(x) && rlang::is_named(x) && sum(duplicated(names(x))) == 0)),
    suffix_heading_for_group = list(fun = function(x) is.null(x) || (is.character(x) && rlang::is_named(x) && sum(duplicated(names(x))) == 0)),
    glue_heading_for_group = list(fun = function(x) is.null(x) || (is.character(x) && rlang::is_named(x) && sum(duplicated(names(x))) == 0)),
    chapter_setup_packages = list(fun = function(x) is.null(x) || is.character(x)),
    format = list(fun = function(x) is_string(x)),
    report_includes_prefix = list(fun = function(x) is_string(x)),
    report_includes_suffix = list(fun = function(x) is_string(x)),
    # `nzchar()` matters: `cat(file = "")` writes to stdout rather than to a
    # file, so an empty string would dump the log to the console and create
    # nothing, while `is_string("")` is TRUE.
    log_file = list(fun = function(x) is.null(x) || (is_string(x) && nzchar(x))),

    # Boolean
    chapter_setup_parameters = list(fun = is_bool),
    write_qmd = list(fun = is_bool),
    attach_chapter_dataset = list(fun = is_bool),
    require_common_categories = list(fun = is_bool),
    combined_report = list(fun = is_bool),
    report_includes_files = list(fun = is_bool),

    # Numeric and integer
    # hide_chunk_if_n_below = list(fun = function(x) rlang::is_scalar_integerish(x) && x >= 0),

    # Enums
    serialized_format = list(fun = function(x) is.character(x) && any(env$serialized_format == x[1]))
  )
}

validate_draft_report_args <- function(params) {
  # Check for required data argument
  if (!"data" %in% names(params) || is.null(params$data)) {
    cli::cli_abort("{.arg data} argument must be provided.")
  }

  # Check for unwanted arguments
  unwanted_args <- names(params)[!names(params) %in% c(names(formals(draft_report)))]
  if (length(unwanted_args) > 0) {
    cli::cli_abort("{.arg {unwanted_args}} are not recognized valid arguments.")
  }

  # Get default values and create validator
  env <- lapply(formals(draft_report)[!names(formals(draft_report)) %in% .saros.env$ignore_args], eval)
  check_and_set_default <- create_arg_validator_with_default(env)

  core_chapter_structure_cols <- .saros.env$core_chapter_structure_cols

  # Get validation rules and validate all parameters
  arg_params <- get_draft_report_validation_rules(params, env, core_chapter_structure_cols)
  for (par in names(arg_params)) {
    params[[par]] <-
      check_and_set_default(
        target = params,
        param_name = par,
        validation_fun = arg_params[[par]]$fun
      )
  }

  params
}
