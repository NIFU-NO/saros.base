search_and_replace_files <- function(
  files,
  pattern,
  replacement
) {
    if (is.null(pattern) || is.null(replacement)) {
        return(files)
    }
    if (!is.character(pattern) ||
        !is.character(replacement) ||
        length(pattern) != length(replacement)) {
        cli::cli_abort("{.arg pattern} and {.arg replacement} must be character vectors of same length.")
    }

    # A replacement such as `readRDS('../../` for `readRDS('` adds to the end of
    # what it replaces, so a second run would add it once more and move the data
    # path up by as many folders again (GH #324). A match that is followed by the
    # addition already is therefore left alone. Any other match is replaced: where
    # the replacement shortens a path, the text starts with the replacement before
    # it is replaced.
    #
    # The pattern is the user's, and the replacement can refer to its groups. So
    # each match is compared with what it would itself be replaced by, which two
    # control characters mark off in the replaced line.
    done <-
        files |>
        unname() |>
        lapply(FUN = function(.x) {
            lines <- readLines(.x, warn = FALSE)
            marked <- stringi::stri_replace_all_regex(
                lines, pattern, stringi::stri_c("\001", replacement, "\002")
            )
            matches <- stringi::stri_locate_all_regex(lines, pattern, omit_no_match = TRUE)
            lines <- rep_len(lines, length(marked))
            left <- character()
            for (i in which(lengths(matches) > 0)) {
                parts <- stringi::stri_split_regex(marked[i], "[\001\002]")[[1]]
                is_new <- seq_along(parts) %% 2 == 0
                new <- parts[is_new]
                old <- stringi::stri_sub(lines[i], matches[[i]])
                rest <- stringi::stri_sub(lines[i], from = matches[[i]][, "start"])
                is_done <- new != old & startsWith(new, old) & startsWith(rest, new)
                parts[is_new] <- ifelse(is_done, old, new)
                lines[i] <- stringi::stri_c(parts, collapse = "")
                left <- c(left, new[is_done])
            }
            writeLines(lines, .x)
            left
        })

    n_done <- sum(lengths(done))
    if (n_done > 0) {
        cli::cli_inform(c(
            i = "Left {n_done} path{?s} in {.file {basename(files[lengths(done) > 0])}} as {?it is/they are}.",
            " " = "{cli::qty(n_done)}{?It starts/They start} with {.or {.code {unique(unlist(done))}}} already, which is what an earlier run writes."
        ))
    }
    files
}

# Helper: How far below `main_directory` the pages of each mesos variable are
#
# One folder for the variable, one for each folder in `mesos_var_subfolder`, and
# one for the group. `mesos_df` has one element per mesos variable.
mesos_page_depths <- function(mesos_df, mesos_var_subfolder) {
    vapply(
        seq_along(mesos_df),
        function(j) 2L + length(process_mesos_subfolders(mesos_var_subfolder, j)),
        integer(1)
    )
}

# Helper: The way from a page up to `main_directory`
#
# `mesos_var_subfolder` can differ between the mesos variables, but they share
# the source files and the stubs in `main_directory`, and each of those holds
# one path. It is then right for the pages that are the least far down, and
# warn_mesos_page_depths() names the others (GH #329).
path_up_from_mesos_page <- function(mesos_df, mesos_var_subfolder) {
    depths <- mesos_page_depths(mesos_df, mesos_var_subfolder)
    strrep("../", if (length(depths) > 0) min(depths) else 2L)
}

# Helper: Warn when one path cannot be right for all pages (GH #329)
#
# `files` are the names of the files that hold such a path.
warn_mesos_page_depths <- function(files, mesos_df, mesos_var_subfolder) {
    depths <- mesos_page_depths(mesos_df, mesos_var_subfolder)
    if (length(files) == 0L || length(unique(depths)) < 2L) {
        return(invisible())
    }
    mesos_vars <- vapply(mesos_df, function(.x) names(.x)[1], character(1))
    cli::cli_warn(c(
        "The mesos variables have their pages at different depths, but share the source files.",
        "x" = "The pages of {.val {mesos_vars[depths > min(depths)]}} will not render: the paths in {.file {files}} are right for {.val {mesos_vars[depths == min(depths)]}}.",
        "i" = "Use as many folders in {.arg mesos_var_subfolder} for every mesos variable."
    ))
}

# Helper: The names of the files with a text that `pattern` matches
files_with_match <- function(files, pattern) {
    has_match <- vapply(files, FUN.VALUE = logical(1), FUN = function(.x) {
        any(stringi::stri_detect_regex(readLines(.x, warn = FALSE), pattern))
    })
    basename(files[has_match])
}

# Helper: One spelling for a path, also when it does not exist yet
#
# A path can only be compared with another, or written relative to it, when both
# are spelled alike. normalizePath() resolves links, and on Windows short names
# and letter case, but only for what exists. `main_directory` need not exist, so
# the part that does is normalised and the rest is put back.
canonical_path <- function(path) {
    path <- as.character(fs::path_norm(fs::path_abs(path.expand(path))))
    rest <- character()
    while (!file.exists(path) && dirname(path) != path) {
        rest <- c(basename(path), rest)
        path <- dirname(path)
    }
    as.character(fs::path_join(c(normalizePath(path, winslash = "/", mustWork = FALSE), rest)))
}

# Helper: The same for files, of which only the folder is looked up
canonical_files <- function(files) {
    folders <- vapply(dirname(files), canonical_path, character(1), USE.NAMES = FALSE)
    file.path(folders, basename(files))
}

# Helper: Is `main_directory` given? If not, it is the working directory.
has_main_directory <- function(main_directory) {
    length(main_directory) > 0 && any(nzchar(main_directory))
}

# Helper: The way from `main_directory` to the folder of each source file
#
# Ends in a slash, and is "" for a source file that is in `main_directory`.
path_to_mesos_sources <- function(files_to_process, main_directory) {
    main <- canonical_path(
        if (has_main_directory(main_directory)) fs::path_join(main_directory) else "."
    )
    folders <- vapply(dirname(files_to_process), canonical_path, character(1), USE.NAMES = FALSE)

    # There is no relative path from one drive to another; fs::path_rel() returns
    # something like "../../D:/reports".
    drive <- function(path) toupper(vapply(fs::path_split(path), function(.x) .x[1], character(1)))
    elsewhere <- drive(folders) != drive(main)
    if (any(elsewhere)) {
        cli::cli_abort(c(
            "{.arg files_to_process} and {.arg main_directory} must be on the same drive, as the pages include the files with a relative path.",
            "x" = "{.arg main_directory} is {.path {main}}.",
            "x" = "These files are on another drive: {.file {files_to_process[elsewhere]}}."
        ))
    }

    way <- as.character(fs::path_rel(folders, start = main))
    ifelse(way == ".", "", paste0(way, "/"))
}

# Helper: The default of `read_syntax_replacement`, one for each source file
#
# The data lie next to the source file, so the path goes from the page up to
# `main_directory` and from there to the folder of the source file. A folder
# name can hold characters that mean something in the R string (a quote) or in
# the replacement of a regex (a dollar sign, a backslash).
default_read_syntax_replacement <- function(files_to_process, main_directory,
                                            mesos_df, mesos_var_subfolder) {
    way <- path_to_mesos_sources(files_to_process, main_directory)
    way <- gsub("'", "\\'", way, fixed = TRUE)
    way <- gsub("([\\\\$])", "\\\\\\1", way)
    paste0("readRDS('", path_up_from_mesos_page(mesos_df, mesos_var_subfolder), way)
}

# Helper: Replace in each source file by its own replacement
#
# A source file that no page includes is left alone: the new path would be right
# from the pages, and no longer from where the file is used.
adjust_data_paths <- function(files, pattern, replacement, is_used) {
    replacement <- rep_len(replacement, length(files))
    for (one in unique(replacement[is_used])) {
        search_and_replace_files(files[is_used & replacement == one], pattern, one)
    }
    invisible(files)
}

# Helper: The name under which the stubs look for each source file in
# `main_directory`
#
# With a `main_directory`, every stub includes a file with an underscore in
# front. Without one, the outermost stub includes the source file by the name it
# has, and only a file that needs a stub of its own gets the underscore: without
# it, Quarto would render that stub as a page.
mesos_names_in_main <- function(files_to_process, main_directory) {
    names <- basename(files_to_process)
    with_underscore <- sub("^(?!_)", "_", names, perl = TRUE)
    if (has_main_directory(main_directory)) {
        return(with_underscore)
    }
    ifelse(path_to_mesos_sources(files_to_process, main_directory) == "", names, with_underscore)
}

# Helper: The stubs in `main_directory` that lead on to the source files
#
# The other stubs end in `main_directory`. Where the source file is there under
# the name they look for, the chain is complete, and a stub would overwrite it
# (GH #212). Where it is not, the chain needs one more link, or no page renders
# (GH #331).
#
# Returns the stubs, and for each source file whether the pages include it.
main_directory_stubs <- function(files_to_process, main_directory, mesos_df,
                                 mesos_var_subfolder, prefix, suffix) {
    way <- path_to_mesos_sources(files_to_process, main_directory)
    names <- mesos_names_in_main(files_to_process, main_directory)
    up <- path_up_from_mesos_page(mesos_df, mesos_var_subfolder)
    stubs <- data.frame(
        path = if (has_main_directory(main_directory)) {
            as.character(fs::path(fs::path_join(main_directory), names))
        } else {
            names
        },
        content = paste0(prefix, up, way, basename(files_to_process), suffix),
        source = files_to_process,
        stringsAsFactors = FALSE
    )
    needs_stub <- !(way == "" & names == basename(files_to_process))

    # A double quote would end the path in the include. A backslash, which can
    # be part of a name on Linux and macOS, is read as a separator by fs, so it
    # is looked for in the path as given.
    has_quote <- grepl("\"", paste0(way, basename(files_to_process)), fixed = TRUE)
    has_backslash <- !is_windows() & grepl("\\", files_to_process, fixed = TRUE)
    unusable <- needs_stub & (has_quote | has_backslash)
    if (any(unusable)) {
        cli::cli_abort(c(
            "{.arg files_to_process} cannot be included from {.arg main_directory} by a path with a double quote or a backslash in it.",
            "x" = "Such a path leads to {.file {files_to_process[unusable]}}.",
            "i" = "Rename the folder, or keep the files in {.arg main_directory}."
        ))
    }

    # A file that is there already and is not a stub holds someone's text. The
    # pages include it, as they did before, and it is never written over. It can
    # still lead on to the source file, as a stub with a text added to it does.
    is_taken <- vapply(seq_len(nrow(stubs)), FUN.VALUE = logical(1), FUN = function(i) {
        needs_stub[i] && file.exists(stubs$path[i]) &&
            !is_include_stub(stubs$path[i], basename(stubs$source[i]), prefix, suffix)
    })
    main <- canonical_path(if (has_main_directory(main_directory)) fs::path_join(main_directory) else ".")
    page_folders <- vapply(unique(mesos_page_depths(mesos_df, mesos_var_subfolder)), function(depth) {
        paste(c(main, rep("page", depth)), collapse = "/")
    }, character(1))
    leads_on <- vapply(seq_len(nrow(stubs)), FUN.VALUE = logical(1), FUN = function(i) {
        is_taken[i] && has_include_of(stubs$path[i], stubs$source[i], page_folders, prefix, suffix)
    })
    is_unused <- is_taken & !leads_on
    if (any(leads_on)) {
        cli::cli_inform(c(
            "i" = "Left {.file {stubs$path[leads_on]}} as {?it is/they are}, as {?it is/they are} not written by this function. The pages include {.file {stubs$source[leads_on]}} through {?it/them}."
        ))
    }
    if (any(is_unused)) {
        cli::cli_inform(c(
            "i" = "Left {.file {stubs$path[is_unused]}} as {?it is/they are}, as {?it is/they are} not written by this function. The pages include {?it/them}, and not {.file {stubs$source[is_unused]}}."
        ))
    }
    list(stubs = stubs[needs_stub & !is_taken, , drop = FALSE], is_used = !is_unused)
}

# Helper: Does a file hold one include of a file called `name`, and nothing else?
is_include_stub <- function(file, name, prefix, suffix) {
    text <- trimws(paste(readLines(file, warn = FALSE), collapse = "\n"))
    if (grepl("\n", text, fixed = TRUE) || !startsWith(text, trimws(prefix)) ||
        !endsWith(text, trimws(suffix))) {
        return(FALSE)
    }
    target <- substr(text, nchar(trimws(prefix)) + 1L, nchar(text) - nchar(trimws(suffix)))
    identical(basename(trimws(target)), name)
}

# Helper: Is this Windows? A function of its own, so that tests can say no.
is_windows <- function() {
    .Platform$OS.type == "windows"
}

# Helper: Does a file include `source`, among whatever else it holds?
#
# Quarto resolves an include from the folder of the page, so each target is
# resolved from `page_folders`, the folders that the pages can be in. A file of
# the same name elsewhere does not count.
has_include_of <- function(file, source, page_folders, prefix, suffix) {
    lines <- readLines(file, warn = FALSE)
    as_written <- stringi::stri_match_all_regex(
        lines, "\\{\\{<\\s*include\\s+[\"']?([^\"'>]+?)[\"']?\\s*>\\}\\}"
    )
    with_prefix <- stringi::stri_match_all_regex(
        lines, paste0("\\Q", trimws(prefix), "\\E(.+?)\\Q", trimws(suffix), "\\E")
    )
    targets <- trimws(unlist(lapply(c(as_written, with_prefix), function(.x) .x[, 2])))
    targets <- unique(targets[!is.na(targets) & nzchar(targets)])
    if (length(targets) == 0L) {
        return(FALSE)
    }
    resolved <- unlist(lapply(targets, function(target) {
        if (fs::is_absolute_path(target)) target else file.path(page_folders, target)
    }))
    canonical_files(source) %in% canonical_files(as.character(fs::path_norm(resolved)))
}

# Helper: Paths as the file system compares them
#
# Windows, and macOS by default, see `INDEX.qmd` and `index.qmd` as one file.
# Case is left out on every system, so that the checks below give the same
# answer everywhere. On Linux that also refuses two names that differ in case
# only.
same_file_key <- function(paths) {
    tolower(paths)
}

# Helper: Refuse to write a stub over a source file
#
# The folders of the mesos variables get a stub for every source file, so a
# source file that is kept in one of them would be replaced by an include of
# itself, as in GH #212.
validate_stubs_spare_sources <- function(paths, files_to_process) {
    folders <- unique(dirname(paths))
    canonical <- vapply(folders, canonical_path, character(1))
    written <- file.path(canonical[match(dirname(paths), folders)], basename(paths))
    lost <- files_to_process[
        same_file_key(canonical_files(files_to_process)) %in% same_file_key(written)
    ]
    if (length(lost) > 0) {
        cli::cli_abort(c(
            "{.arg files_to_process} cannot be in a folder that gets stubs, as the stubs would overwrite them.",
            "x" = "In such a folder: {.file {lost}}.",
            "i" = "Keep the files in {.arg main_directory}, or in a folder of their own."
        ))
    }
}

# Helper: Refuse two source files for one page
#
# A page is named after its source file, so `a/_ch.qmd` and `b/_ch.qmd` give one
# page, and so do `a/ch.qmd` and `a/_ch.qmd`. The stub in `main_directory` can
# lead on to one of them only, and the other would be left out without a word.
#
# Source files that are in `main_directory` already need no such stub, and are
# passed over: what their pages show does not depend on it.
validate_one_source_per_page <- function(files_to_process, names_in_main, stubs) {
    needs_stub <- files_to_process %in% stubs$source
    # A file at the path of such a stub is not a second source: it is the stub
    # from an earlier run, given along with the source file.
    is_stub <- !needs_stub & same_file_key(names_in_main) %in% same_file_key(basename(stubs$path))
    sources <- same_file_key(canonical_files(files_to_process))
    pages <- sub("^_", "", names_in_main)
    clashes <- vapply(seq_along(pages), FUN.VALUE = logical(1), FUN = function(i) {
        same_page <- same_file_key(pages) == same_file_key(pages[i]) & !is_stub
        same_page[i] && any(needs_stub[same_page]) && length(unique(sources[same_page])) > 1
    })
    if (any(clashes)) {
        cli::cli_abort(c(
            "Each of {.arg files_to_process} needs a name of its own, as the pages are named after them.",
            "x" = "These files would share {.file {unique(pages[clashes])}}: {.file {files_to_process[clashes]}}.",
            "i" = "An underscore in front makes no difference. Rename the files, or use one {.arg main_directory} for each."
        ))
    }
}

# Helper: Validate the pattern and the replacement for the data paths
#
# Any other number of replacements than one, or one for each file, would be
# recycled, and a file would get the path of another.
validate_read_syntax <- function(read_syntax_pattern, read_syntax_replacement,
                                 files_to_process, call = rlang::caller_env()) {
    if (!is.null(read_syntax_pattern) && !rlang::is_string(read_syntax_pattern)) {
        cli::cli_abort("{.arg read_syntax_pattern} must be a string (regex) or NULL (i.e. ignore), not {.obj_type_friendly {read_syntax_pattern}}.", call = call)
    }
    if (!is.null(read_syntax_replacement) && (
        !is.character(read_syntax_replacement) || anyNA(read_syntax_replacement) ||
            !length(read_syntax_replacement) %in% c(1L, length(files_to_process)))) {
        cli::cli_abort(c(
            "{.arg read_syntax_replacement} must be a string, one string for each of {.arg files_to_process}, or NULL (i.e. ignore), not {.obj_type_friendly {read_syntax_replacement}}.",
            "i" = "It has length {length(read_syntax_replacement)}, and {.arg files_to_process} has length {length(files_to_process)}."
        ), call = call)
    }
}

# Helper: Validate input parameters for includes creation
validate_includes_params <- function(prefix, suffix, files_to_process) {
    if (!rlang::is_string(prefix)) cli::cli_abort("{.arg prefix} must be a string.")
    if (!rlang::is_string(suffix)) cli::cli_abort("{.arg suffix} must be a string.")
    if (missing(files_to_process) || !is.character(files_to_process)) cli::cli_abort("{.arg files_to_process} must be a character vector.")
}

# Helper: Process filename based on path level
process_filename_by_level <- function(filename, path_lvl, total_levels, is_child = TRUE) {
    if (is_child && path_lvl == 1) {
        # Inner-most child: remove leading underscore
        stringi::stri_replace_first_regex(filename, pattern = "^_", replacement = "")
    } else if (is_child && path_lvl != 1) {
        # Add leading underscore if not present
        stringi::stri_replace_first_regex(filename, pattern = "^(?!_)", replacement = "_")
    } else if (!is_child && path_lvl != total_levels) {
        # Parent file: add leading underscore if not at top level
        stringi::stri_replace_first_regex(filename, pattern = "^(?!_)", replacement = "_")
    } else {
        filename
    }
}

# Helper: Create include content with relative path
#
# Every stub includes the file one directory above it, but the path is written
# for the folder of the page being rendered: Quarto resolves a nested include
# from there, not from the folder of the file that holds it. The page is at
# level 1, so the file above a stub at level `path_lvl` is `path_lvl`
# directories above the page. `create_includes_content_path_df()` emits one
# stub per level and `process_mesos_subfolders()` has already split
# `mesos_var_subfolder` into one element per directory, so a level is always
# one directory.
#
# Read on its own, a stub therefore seems to point too far up. It was changed
# to a single "../" for that reason (GH #212), after which every stub above the
# page included itself and no page rendered (GH #276).
create_include_content <- function(filename_parent, path_lvl, prefix, suffix) {
    paste0(prefix, strrep("../", path_lvl), filename_parent, suffix)
}

# Helper: Add title YAML if file requires it
add_title_if_needed <- function(content, path, mesos_group_pretty, files_taking_title) {
    if (basename(path) %in% files_taking_title && !is.na(mesos_group_pretty)) {
        yaml_header <- add_yaml_fences(yaml::as.yaml(list(title = mesos_group_pretty)))
        paste(yaml_header, content, sep = "\n\n")
    } else {
        content
    }
}

# Helper: Process a single file at a specific path level
process_file_at_level <- function(filename_parent, path_lvl, total_levels,
                                  mesos_groups_abbr, mesos_groups_pretty,
                                  prefix, suffix, files_taking_title) {
    filename_child <- process_filename_by_level(filename_parent, path_lvl, total_levels, is_child = TRUE)
    filename_parent_processed <- process_filename_by_level(filename_parent, path_lvl, total_levels, is_child = FALSE)

    mesos_group <- NA_character_
    mesos_group_pretty <- NA_character_

    # Add mesos group folders for innermost level
    if (path_lvl == 1 && length(mesos_groups_abbr) > 0) {
        mesos_group <- mesos_groups_abbr
        mesos_group_pretty <- mesos_groups_pretty
        filename_child <- fs::path(mesos_groups_abbr, filename_child)
    }

    content <- create_include_content(filename_parent_processed, path_lvl, prefix, suffix)

    data.frame(
        content = content,
        mesos_group = mesos_group,
        mesos_group_pretty = mesos_group_pretty,
        path = filename_child,
        stringsAsFactors = FALSE
    ) |>
        dplyr::rowwise() |>
        dplyr::mutate(
            content = add_title_if_needed(
                .data$content, .data$path,
                .data$mesos_group_pretty, files_taking_title
            )
        ) |>
        dplyr::ungroup()
}

create_includes_content_path_df <-
    function(files_to_process,
             main_directory = character(),
             mesos_var = character(),
             mesos_var_subfolders = character(), # Assumed always a character vector or NULL
             mesos_groups_abbr = character(),
             mesos_groups_pretty = character(),
             files_taking_title = c("index.qmd", "report.qmd"),
             prefix = '{{< include \"',
             suffix = '\" >}}') {
        validate_includes_params(prefix, suffix, files_to_process)

        ## By design, the order of this vector does not match the working order
        full_dir_path <- c(
            main_directory, mesos_var, mesos_var_subfolders,
            if (length(mesos_groups_abbr) > 0) ""
        )
        total_levels <- length(full_dir_path)

        # Levels are walked from the deepest (group folders) upwards. The
        # directory holding the authored sources is the terminus of the include
        # chain and must not receive a stub -- writing one there would overwrite
        # the sources with an include pointing outside the tree. Where the
        # sources are kept elsewhere, main_directory_stubs() adds the last link.
        #
        # Where that directory sits depends on `main_directory`:
        #   supplied  -> it is `full_dir_path[1]`, so the outermost level is
        #                skipped;
        #   empty     -> the sources live in the working directory, which is not
        #                part of `full_dir_path` at all, so every level here is
        #                an intermediate one and all of them need a stub.
        n_stub_levels <- if (has_main_directory(main_directory)) total_levels - 1L else total_levels

        includes_df <-
            seq_len(max(n_stub_levels, 0L)) |>
            lapply(FUN = function(path_lvl) {
                dir_path <- fs::path_join(stringi::stri_remove_empty_na(
                    full_dir_path[seq_len(total_levels - path_lvl + 1)]
                ))

                lapply(files_to_process, function(filename_parent) {
                    process_file_at_level(
                        filename_parent, path_lvl, total_levels,
                        mesos_groups_abbr, mesos_groups_pretty,
                        prefix, suffix, files_taking_title
                    )
                }) |>
                    dplyr::bind_rows() |>
                    dplyr::mutate(
                        path = if (nchar(dir_path)) fs::path(dir_path, .data$path) else .data$path
                    )
            }) |>
            dplyr::bind_rows()

        includes_df
    }


create_index_qmd <- function(
  main_directory = character(),
  mesos_var = character(),
  mesos_var_pretty = character()
) {
    if (length(mesos_var) != length(mesos_var_pretty)) cli::cli_abort("mesos_var and mesos_var_pretty must be of same length.")
    for (i in seq_along(mesos_var)) {
        contents <- add_yaml_fences(yaml::as.yaml(list(title = mesos_var_pretty[i])))
        # Trailing newline: without it readLines() and other text tools warn
        # about an "incomplete final line".
        cat(contents, "\n", sep = "", file = fs::path_join(c(main_directory, mesos_var[i], "index.qmd")))
    }
}

create_metadata_yml <- function(main_directory = character(),
                                mesos_var = character(),
                                mesos_var_pretty = character(),
                                mesos_var_subfolder = character(),
                                mesos_groups_pretty,
                                mesos_groups_abbr,
                                subtitle_separator = " - ",
                                search = TRUE) {
    if (length(mesos_groups_pretty) != length(mesos_groups_abbr)) cli::cli_abort("{.arg mesos_groups_pretty} must be of same length as {.arg mesos_groups_abbr}")
    ###
    main_dir <- if (is.null(main_directory)) character() else main_directory
    mesos_var_subfolder <- if (is.null(mesos_var_subfolder)) character() else mesos_var_subfolder
    base_path <- fs::path_join(stringi::stri_remove_empty_na(c(main_dir, mesos_var, mesos_var_subfolder)))


    lapply(mesos_groups_pretty, function(mesos_group_pretty) {
        out <- list(params = list(mesos_group = mesos_group_pretty))
        if (rlang::is_string(subtitle_separator)) {
            out$title <- mesos_group_pretty
            out$subtitle <- paste(c(basename(main_dir), mesos_var_pretty, mesos_group_pretty), collapse = subtitle_separator)
        }
        if (!search) {
            out$search <- FALSE
        }
        out
    }) |>
        stats::setNames(nm = fs::path(base_path, mesos_groups_abbr, "_metadata.yml"))
}


# Helper: Refuse abbreviations that cannot address a folder of their own (GH #244)
#
# Each abbreviation names one group folder. An empty one makes fs::path() drop
# the segment, so the group's _metadata.yml lands on <mesos_var>/_metadata.yml
# and destroys params$mesos_var for every sibling group, while the group's own
# folder is never created. A duplicated one makes two groups share a folder, and
# the last group written wins. Both failures are silent and both destroy files
# that already exist, so this aborts rather than warns.
#
# This guards the abbreviations however they arose -- filename_sanitizer() no
# longer returns "", but an explicit abbreviation column is passed through
# untouched and make.unique() is not applied to it.
validate_mesos_groups_abbr <- function(mesos_var,
                                       mesos_groups_pretty,
                                       mesos_groups_abbr) {
    # The pretty names identify the offending groups in the message, but the
    # two vectors are NA-filtered independently above and can differ in length;
    # fall back to positions when they do not line up.
    labels <- if (length(mesos_groups_pretty) == length(mesos_groups_abbr)) {
        mesos_groups_pretty
    } else {
        paste("group", seq_along(mesos_groups_abbr))
    }

    # The messages name no argument. This helper is reached from setup_mesos(),
    # whose argument is `mesos_df`, and from setup_mesos_structure(), whose
    # argument is `mesos_groups` and may be a named list in which "a column of
    # abbreviations" is not a thing the caller can point at. Naming either one
    # misdirects half the callers, so the messages state the property that must
    # hold instead.
    is_empty <- is.na(mesos_groups_abbr) | !nzchar(mesos_groups_abbr)
    if (any(is_empty)) {
        cli::cli_abort(c(
            "Every mesos group needs a non-empty abbreviation, as it names the group's folder.",
            "x" = "Mesos variable {.val {mesos_var}} has no usable abbreviation for {.val {labels[is_empty]}}.",
            "i" = "Give each of these groups an explicit, non-empty abbreviation."
        ))
    }

    duplicates <- unique(mesos_groups_abbr[duplicated(mesos_groups_abbr)])
    if (length(duplicates) > 0) {
        cli::cli_abort(c(
            "Mesos group abbreviations must be unique, as each names its own folder.",
            "x" = "Mesos variable {.val {mesos_var}} uses {.val {duplicates}} for more than one group.",
            "i" = "Groups sharing an abbreviation: {.val {labels[mesos_groups_abbr %in% duplicates]}}."
        ))
    }

    invisible(mesos_groups_abbr)
}

# Helper: Extract mesos variable metadata from data frame
extract_mesos_metadata <- function(mesos_df_entry) {
    mesos_var <- names(mesos_df_entry)[1]
    # get_raw_labels() returns NA_character_ for an unlabelled column, never
    # NULL, so an is.null() guard here never fired: the display name stayed NA
    # and yaml::as.yaml() wrote it out as `.na.character` -- visible as the
    # title of <mesos_var>/index.qmd. Fall back to the column name instead.
    mesos_var_pretty <- unname(get_raw_labels(mesos_df_entry, col_pos = 1))
    if (length(mesos_var_pretty) != 1 || is.na(mesos_var_pretty) || !nzchar(mesos_var_pretty)) {
        mesos_var_pretty <- mesos_var
    }

    # One mask over both columns (GH #253), the same shape as #248's fix in
    # handle_legacy_format().
    #
    # These two vectors used to be filtered for NA independently, and nothing
    # held them in step: an NA in one column but not the other shifted every
    # later element of that vector relative to the other, so a group was paired
    # with the abbreviation belonging to a different group.
    # validate_mesos_groups_abbr() (GH #244) did not object, because the
    # borrowed abbreviation is neither empty nor duplicated.
    #
    # `keep` is derived from the group names because a missing group name is
    # what makes a row unusable, and `?setup_mesos` documents that a row with
    # NA, "" or spaces alone there is left out (GH #369; it left out NA only).
    # setup_mesos() reports those rows, counting them with the same test (GH
    # #211). The abbreviation column is indexed by that same mask rather than
    # filtered on its own, so the row's abbreviation goes with the row.
    mesos_groups_pretty <- as.character(mesos_df_entry[[1]])
    keep <- !is_no_group_name(mesos_groups_pretty)
    mesos_groups_pretty <- mesos_groups_pretty[keep]

    if (ncol(mesos_df_entry) >= 2 && !is.null(mesos_df_entry[[2]])) {
        # A missing abbreviation is a fault to be reported, not a row to drop --
        # dropping it is what shortened the column in the first place. Both
        # spellings of "absent" become "" so that validate_mesos_groups_abbr()
        # rejects it by naming the group it belongs to, as #252 already arranged
        # for the setup_mesos_structure() route.
        #
        # That includes an abbreviation column of nothing but NA. Filtering used
        # to reduce such a column to length zero, which did not mean "generate
        # abbreviations": it made create_includes_content_path_df() skip the
        # group-folder level and create_metadata_yml() abort on its length
        # guard, after <mesos_var>/_metadata.yml, index.qmd and the stubs had
        # been written, with a message naming two internal variables. Only an
        # absent column means "generate them".
        mesos_groups_abbr <- as.character(mesos_df_entry[[2]])[keep]
        mesos_groups_abbr[is.na(mesos_groups_abbr)] <- ""
    } else {
        mesos_groups_abbr <- filename_sanitizer(mesos_groups_pretty, max_chars = 12, accept_hyphen = TRUE, make_unique = TRUE)
    }

    validate_mesos_groups_abbr(
        mesos_var = mesos_var,
        mesos_groups_pretty = mesos_groups_pretty,
        mesos_groups_abbr = mesos_groups_abbr
    )

    list(
        mesos_var = mesos_var,
        mesos_var_pretty = mesos_var_pretty,
        mesos_groups_pretty = mesos_groups_pretty,
        mesos_groups_abbr = mesos_groups_abbr
    )
}

# Helper: Process mesos variable subfolders
process_mesos_subfolders <- function(mesos_var_subfolder, j) {
    if (length(mesos_var_subfolder)) {
        mesos_var_subfolders <- stringi::stri_split_regex(mesos_var_subfolder, pattern = "[/\\\\]")
        mesos_var_subfolders <- mesos_var_subfolders[[min(c(j, length(mesos_var_subfolder)))]]
        stringi::stri_remove_empty_na(mesos_var_subfolders)
    } else {
        character()
    }
}

# Helper: Write stub QMD files from includes data frame
write_stub_files <- function(includes_df) {
    for (i in seq_len(nrow(includes_df))) {
        fs::dir_create(dirname(includes_df[i, "path", drop = TRUE]))
        cat(includes_df[i, "content", drop = TRUE], "\n",
            sep = "", file = includes_df[i, "path", drop = TRUE])
    }
}

# Helper: Write a _metadata.yml file
#
# yaml::write_yaml() writes FALSE as `no`, which YAML 1.2, and so Quarto, reads
# as a string. Logical values are written as `true` and `false` instead.
write_metadata_file <- function(x, file) {
    yaml::write_yaml(x = x, file = file, handlers = list(logical = function(x) {
        out <- ifelse(x, "true", "false")
        class(out) <- "verbatim"
        out
    }))
}

# Helper: Write mesos variable metadata files
#
# With `search = FALSE` the pages below the folder are left out of the search of
# a Quarto website. The group folders get the same setting.
write_mesos_var_metadata <- function(main_directory, mesos_var, mesos_var_pretty, search = TRUE) {
    contents <- list(params = list(
        mesos_var = mesos_var,
        mesos_var_pretty = mesos_var_pretty
    ))
    if (!search) {
        contents$search <- FALSE
    }
    write_metadata_file(
        x = contents,
        file = fs::path(if (length(main_directory)) main_directory else ".", mesos_var, "_metadata.yml")
    )

    create_index_qmd(
        main_directory = main_directory,
        mesos_var = mesos_var,
        mesos_var_pretty = mesos_var_pretty
    )
}

# Helper: Write placeholder metadata files for subfolders
#
# `mesos_var_subfolders` holds one element per directory level, so the paths
# must nest cumulatively. `fs::path()` vectorises over them instead, which for
# c("Rapport", "Del1") yields the siblings <var>/Rapport and <var>/Del1 -- the
# second does not exist, and writing to it errors.
#
# These files carry nothing the package has to say, but they cannot be *empty*
# (GH #272): Quarto rejects a zero-byte `_metadata.yml` at project level with
# "Directory metadata validation failed ... YAML value is missing", which takes
# down the whole render before any R runs. Nor does the obvious fix work --
# `yaml::write_yaml(list(), f)` emits `[]`, a sequence rather than a mapping,
# which Quarto also rejects. Measured:
#
#   no file at all   accepted        "{}"           accepted
#   zero bytes       REJECTED        "[]"           REJECTED
#   a comment alone  REJECTED        "# ...\n{}"    accepted
#
# Hence a literal `{}`, written by hand rather than serialised.
write_subfolder_metadata <- function(main_directory, mesos_var, mesos_var_subfolders) {
    base <- if (length(main_directory)) main_directory else "."
    placeholder <- c(
        "# Placeholder written by saros.base. Quarto rejects an empty _metadata.yml,",
        "# so this is an empty mapping rather than an empty file. Add keys freely.",
        "{}"
    )
    for (depth in seq_along(mesos_var_subfolders)) {
        f <- fs::path_join(c(
            base, mesos_var, mesos_var_subfolders[seq_len(depth)], "_metadata.yml"
        ))
        # A file a project has filled in is left alone -- that is what the
        # previous `cat(append = TRUE)` bought, and it must survive. A
        # zero-byte one is overwritten rather than kept: it is the artifact of
        # #272 and leaves the project unrenderable, so re-running repairs it.
        if (fs::file_exists(f) && file.size(f) > 0) next
        writeLines(placeholder, con = f)
    }
}

# Helper: Write group-level metadata files
write_group_metadata <- function(yml_contents) {
    fs::dir_create(dirname(names(yml_contents)))
    for (i in seq_along(yml_contents)) {
        write_metadata_file(x = yml_contents[[i]], file = names(yml_contents)[i])
    }
}

# Returns `is_used`, for each of `files_to_process` whether the pages include
# it, and `folders`, the folder of each group.
create_mesos_stubs_from_main_files <- function(mesos_df,
                                               main_directory,
                                               mesos_var_subfolder,
                                               files_to_process,
                                               files_taking_title,
                                               subtitle_separator = " - ",
                                               prefix = '{{< include \"',
                                               suffix = '\" >}}',
                                               search = TRUE) {
    # Metadata for every mesos_var is extracted -- and therefore validated by
    # validate_mesos_groups_abbr() -- before the writing loop starts, so a bad
    # abbreviation in the second mesos variable does not leave the first one
    # half-written (GH #244).
    metadata_per_var <- lapply(mesos_df, extract_mesos_metadata)

    # All the brief qmd stubs, for each mesos_var. They are made before any is
    # written, so that a source file in the way stops the function in time.
    files_to_process <- unname(files_to_process)
    names_in_main <- mesos_names_in_main(files_to_process, main_directory)
    includes_per_var <- lapply(seq_along(mesos_df), function(j) {
        metadata <- metadata_per_var[[j]]
        create_includes_content_path_df(
            files_to_process = names_in_main,
            main_directory = main_directory,
            mesos_var = metadata$mesos_var,
            mesos_var_subfolders = process_mesos_subfolders(mesos_var_subfolder, j),
            mesos_groups_abbr = metadata$mesos_groups_abbr,
            mesos_groups_pretty = metadata$mesos_groups_pretty,
            files_taking_title = files_taking_title,
            prefix = prefix,
            suffix = suffix
        )
    })
    # The index page of each mesos variable is written as well.
    index_pages <- vapply(metadata_per_var, FUN.VALUE = character(1), FUN = function(.x) {
        as.character(fs::path_join(c(main_directory, .x$mesos_var, "index.qmd")))
    })
    validate_stubs_spare_sources(
        c(unlist(lapply(includes_per_var, function(.x) as.character(.x$path))), index_pages),
        files_to_process
    )

    # The link from `main_directory` to source files that are kept elsewhere
    in_main <- main_directory_stubs(
        files_to_process = files_to_process,
        main_directory = main_directory,
        mesos_df = mesos_df,
        mesos_var_subfolder = mesos_var_subfolder,
        prefix = prefix,
        suffix = suffix
    )
    validate_one_source_per_page(files_to_process, names_in_main, in_main$stubs)
    warn_mesos_page_depths(in_main$stubs$path, mesos_df, mesos_var_subfolder)
    write_stub_files(in_main$stubs)

    # For each mesos_var, and the folder of each group, for mesos_leave_out()
    folders <- vector("list", length(mesos_df))
    for (j in seq_len(length(mesos_df))) {
        # Extract metadata
        metadata <- metadata_per_var[[j]]
        mesos_var_subfolders <- process_mesos_subfolders(mesos_var_subfolder, j)

        # Write stub files
        write_stub_files(includes_per_var[[j]])

        # Write _metadata.yml and index.qmd in each mesos_var folder
        write_mesos_var_metadata(main_directory, metadata$mesos_var, metadata$mesos_var_pretty, search = search)

        # Write empty metadata.yml files in subfolders that are not mesos_group folders
        write_subfolder_metadata(main_directory, metadata$mesos_var, mesos_var_subfolders)

        # Write group-level metadata
        yml_contents <- create_metadata_yml(
            main_directory = main_directory,
            mesos_var = metadata$mesos_var,
            mesos_var_pretty = metadata$mesos_var_pretty,
            mesos_var_subfolder = mesos_var_subfolders,
            mesos_groups_pretty = metadata$mesos_groups_pretty,
            mesos_groups_abbr = metadata$mesos_groups_abbr,
            subtitle_separator = subtitle_separator,
            search = search
        )
        write_group_metadata(yml_contents)
        # The folder of each group is the one its _metadata.yml went to.
        folders[[j]] <- data.frame(
            mesos_var = rep(metadata$mesos_var, length(metadata$mesos_groups_pretty)),
            group = metadata$mesos_groups_pretty,
            folder = as.character(fs::path_dir(as.character(names(yml_contents)))),
            stringsAsFactors = FALSE
        )
    }
    folders <- do.call(rbind, c(
        list(data.frame(mesos_var = character(), group = character(), folder = character(), stringsAsFactors = FALSE)),
        folders
    ))
    rownames(folders) <- NULL

    invisible(list(is_used = in_main$is_used, folders = folders))
}


#' Simply create qmd-files and yml-files for mesos reports
#' @param main_directory String, path to where the _metadata.yml, stub QMD-files
#'      and their subfolders are created.
#' @param mesos_var_subfolder String, optional name of a subfolder of the
#'      mesos_var folder in where to place all mesos_group folders. A value
#'      containing `/` or `\` creates nested directories, so `"Rapport/Del1"`
#'      places the group folders in `<mesos_var>/Rapport/Del1/`.
#' @param files_to_process Character vector of files used as templates for the
#'      mesos stubs. They can be in `main_directory` or anywhere else on the same
#'      drive, except in the folders of the mesos variables. Where they are not
#'      in `main_directory`, it gets a stub that leads on to them. If it has a
#'      file of the same name already, the pages use that file instead. The pages
#'      are named after the files, so each file needs a name of its own.
#' @param mesos_df List of data frames where each is a mesos variable, optionally
#'      with a variable label indicating its pretty name. The values in the first
#'      column are the mesos groups. A row where it is NA, empty or spaces
#'      alone is left out, and the function says how many it left out, and
#'      returns them in `left_out`.
#'      [mesos_df_from_data()] makes this list from the data of the survey,
#'      leaving out groups with too few respondents. An optional second column
#'      gives each group's
#'      abbreviation, which names its folder; supply one for every group, as an
#'      abbreviation that is NA or empty is an error naming the group it belongs
#'      to. Omit the column entirely to have abbreviations generated from the
#'      group names.
#' @param files_taking_title Character vector of files for which titles should
#'      be set. Optional but recommended.
#' @param read_syntax_pattern,read_syntax_replacement Optional strings, any
#'      regex pattern to search and replace in the qmd-files. If NULL, will ignore it.
#'      A replacement that adds to the end of what it replaces, as the default
#'      does, is not added a second time, so the function can be run again on the
#'      same files. Any other replacement is made on every run.
#'
#'      The default makes the data paths lead from the pages to the folder of the
#'      source file. When that is `main_directory`, it puts `../../` in front of
#'      them, and one more `../` for each folder in `mesos_var_subfolder`. Set
#'      `read_syntax_pattern = NULL` in a project with `execute-dir: project`,
#'      where the paths are right as they are. A replacement of your own is one
#'      string, or one for each of `files_to_process`.
#' @param qmd_regex String. Experimental feature for allowing Rmarkdown, not yet tested.
#' @param subtitle_separator String or NULL. If a string will add title and subtitle
#'     fields to the _metadata.yml-files in the deepest child folders. The title is
#'     the mesos_group. The subtitle is a concatenation of the folder name of the
#'     main_directory and the mesos_var label.
#' @param prefix,suffix String for the include section of the stub qmd files.
#' @param search Flag. Whether the pages of the mesos groups are in the search
#'     of a Quarto website. The default, `FALSE`, writes `search: false` to the
#'     `_metadata.yml` of the folder of each mesos variable and of each group, so
#'     that the pages below them are left out of the search. With `TRUE`, the
#'     setting is not written, and a run with `TRUE` takes out what an earlier
#'     run wrote.
#' @return A list with `files_renamed`, which is `files_to_process`,
#'     `left_out`, a data frame of the rows of `mesos_df` that were left out,
#'     with the columns `mesos_var`, `group` (`NA`), `n` (the number of rows)
#'     and `reason`, and no rows when nothing was left out, and `folders`, a
#'     data frame of the folder of each group, with the columns `mesos_var`,
#'     `group` and `folder`, as [mesos_leave_out()] takes it.
#' @export
setup_mesos <- function(
  main_directory = character(),
  mesos_var_subfolder = character(),
  files_to_process,
  mesos_df,
  files_taking_title = c("index.qmd", "report.qmd"),
  read_syntax_pattern = "readRDS\\('",
  read_syntax_replacement = default_read_syntax_replacement(
    files_to_process, main_directory, mesos_df, mesos_var_subfolder
  ),
  qmd_regex = "\\.qmd",
  subtitle_separator = " - ",
  prefix = '{{< include \"',
  suffix = '\" >}}',
  search = FALSE
) {
    ## Checks

    if (!is.character(files_to_process) ||
        length(files_to_process) == 0 ||
        !all(file.exists(files_to_process))) {
        cli::cli_abort("{.arg files_to_process} must be a character vector of paths to existing files, not {.obj_type_friendly {files_to_process}}: {files_to_process}.")
    }
    check_files_to_process <- stringi::stri_extract_last_regex(files_to_process, pattern = "/[^_/\\\\]+$")
    check_files_to_process <- check_files_to_process[!is.na(check_files_to_process)]
    if (length(check_files_to_process)) {
        cli::cli_warn(c(
            "{.arg files_to_process} are expected to have filenames starting with underscore for most mesos setups. These are not:",
            "{check_files_to_process}"
        ))
    }
    if (!is.list(mesos_df)) {
        cli::cli_abort("{.arg mesos_df} must be a list of single-column data.frames, not {.obj_type_friendly {mesos_df}}")
    }
    if (!inherits(files_taking_title, "character")) {
        cli::cli_abort("{.arg files_taking_title} must be a character vector, not a {.obj_type_friendly {files_taking_title}}")
    }
    validate_read_syntax(read_syntax_pattern, read_syntax_replacement, files_to_process)
    if (!inherits(qmd_regex, "character") || length(qmd_regex) != 1) {
        cli::cli_abort("{.arg qmd_regex} must be a string, not a {.obj_type_friendly {qmd_regex}}")
    }
    if (!inherits(prefix, "character") || length(prefix) != 1) {
        cli::cli_abort("{.arg prefix} must be a string, not a {.obj_type_friendly {prefix}}")
    }
    if (!inherits(suffix, "character") || length(suffix) != 1) {
        cli::cli_abort("{.arg suffix} must be a string, not a {.obj_type_friendly {suffix}}")
    }
    if (!rlang::is_bool(search)) {
        cli::cli_abort("{.arg search} must be TRUE or FALSE, not {.obj_type_friendly {search}}.")
    }
    if (missing(read_syntax_replacement) && rlang::is_string(read_syntax_pattern) &&
        nzchar(read_syntax_pattern)) {
        warn_mesos_page_depths(
            files_with_match(files_to_process, read_syntax_pattern), mesos_df, mesos_var_subfolder
        )
    }

    stubs <- create_mesos_stubs_from_main_files(
        mesos_df = mesos_df,
        main_directory = main_directory,
        mesos_var_subfolder = mesos_var_subfolder,
        files_to_process = files_to_process,
        files_taking_title = files_taking_title,
        subtitle_separator = subtitle_separator,
        prefix = prefix,
        suffix = suffix,
        search = search
    )
    is_used <- stubs$is_used

    if (is.character(read_syntax_pattern) &&
        is.character(read_syntax_replacement) &&
        nchar(read_syntax_pattern) > 0 &&
        all(nchar(read_syntax_replacement) > 0)) {
        adjust_data_paths(
            files = files_to_process,
            pattern = read_syntax_pattern,
            replacement = read_syntax_replacement,
            is_used = is_used
        )
    }

    # The rows that extract_mesos_metadata() dropped, with the same test
    # (GH #211). Counted once the folders are written, as by then every entry
    # has been used as a data frame.
    left_out <- unnamed_left_out(
        mesos_var = vapply(mesos_df, function(df) names(df)[1], character(1)),
        n = vapply(mesos_df, function(df) sum(is_no_group_name(df[[1]])), integer(1)),
        reason = "no group name (NA or empty)"
    )
    inform_left_out(left_out, unit = "row")

    list(
        files_renamed = files_to_process,
        left_out = left_out,
        folders = stubs$folders
    )
}
