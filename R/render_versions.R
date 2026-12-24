#' Render the Versions of a Report
#'
#' @description
#' Renders a Quarto project once for each version of a report, such as a
#' public and an internal one, each into a folder of its own. A version is a
#' Quarto profile: the thresholds of the version come from the profiles of the
#' display rules file (see [read_display_rules()]), and `_quarto-<version>.yml`,
#' if the project has one, applies to it.
#'
#' Each version is rendered in a fresh copy of the project, in a temporary
#' folder, and only its output is copied to its folder. Nothing of one version
#' can reach another: not the results that Quarto keeps in `_freeze`, which
#' Quarto shares between profiles, and not the files that the chapters write
#' next to themselves, such as the data files behind the figures.
#'
#' @section What is copied:
#' The whole project, except `.git`, `.Rproj.user`, `.quarto`, `_freeze`, the
#' output folders that Quarto renders to, `_saros_render`, the folders of
#' `output_dirs` that lie inside the project, and the zip files of
#' [zip_reports()]. A version therefore starts from the source alone, and
#' computes all of its results.
#'
#' Files outside the project are read where they are. A path in a chapter
#' that leads out of the project, such as `../data.rds`, leads somewhere else
#' from the copy. Keep the data and the display rules file inside the project.
#'
#' @section Many groups:
#' Quarto renders one page at a time. A mesos report with hundreds of groups
#' takes many hours that way. With `workers`, that many groups are rendered at
#' the same time, each worker in a copy of the project of its own. A group is a
#' folder of pages with no pages further down, such as the folder that
#' [setup_mesos()] makes for a mesos group. Other pages, such as an index of the
#' groups, are rendered one by one along with them. A last call to Quarto then
#' builds the whole site from the results. It runs no code of the pages, and
#' gives them their common navigation, links and search.
#'
#' While a group is rendered, its copy of the project lacks the pages of the
#' other groups, as Quarto reads all pages of a project before it renders one.
#' Their folders and other files are there. Code in a chapter that lists the
#' pages of all groups therefore finds its own only: have it list the folders,
#' or put it in a page outside the groups, which is rendered in a full copy.
#'
#' A group that fails does not stop the others. When all are done, the call
#' stops with the errors, and no folder of a version is changed. The results of
#' the other groups are kept in the folder `_saros_render` of the project, so
#' that the same call, after the fault is corrected, renders only what is
#' missing. The same goes for a call that was interrupted. Results are used
#' again only when nothing they depend on has changed: the version, the files of
#' the group, the files of the project outside the groups, such as the data and
#' the source of the chapters, and the versions of saros, saros.base, R and
#' Quarto. A change in a file outside the project, or in another package, is
#' not noticed: delete `_saros_render` after such a change. The results are
#' deleted when the site is complete.
#'
#' `_saros_render/render_log.csv` has a row for each group, with its version,
#' its number of pages, its status, its time in seconds, and for a group that
#' failed the error and the file with the output of Quarto. The status is
#' `rendered`, `kept` for results from an earlier call, or `failed`. The table
#' is updated as the groups finish, and stays in the project. git ignores the
#' folder.
#'
#' Give `sample` first, to see how long the whole will take. Each worker needs
#' about half a gigabyte of memory. On a laptop with eight cores, eight workers
#' were hardly faster than four.
#'
#' Quarto runs the scripts under `pre-render` and `post-render` in
#' `_quarto.yml` for every call, and so for every group, and at the end for the
#' whole site. A script that is meant for the whole site can check that
#' `Sys.getenv("QUARTO_PROJECT_RENDER_ALL")` is `"1"`.
#'
#' @section Showing the version:
#' The chapters can read the version from `Sys.getenv("QUARTO_PROFILE")`. To
#' show it in the report, so that a file passed on can be recognised, give the
#' version a profile file next to `_quarto.yml`. `_quarto-internal.yml` with
#'
#' ```yaml
#' website:
#'   announcement:
#'     content: "Internal version: not for publication"
#'     dismissable: false
#' ```
#'
#' puts a banner on every page of the internal version. A version without such
#' a file looks like the others.
#'
#' @section Access restrictions:
#' [setup_access_restrictions()] writes its files into the folder of a
#' version, and `render_versions()` replaces that folder as a whole. Run
#' `setup_access_restrictions()` on the folder again after each render, before
#' it is published. `render_versions()` warns when the folder it replaced held
#' such files.
#'
#' @section Groups left out:
#' `leave_out` removes folders from the copy of a version before it is
#' rendered, such as the folder that [setup_mesos()] made for a mesos group
#' that gets an internal report and no public one. [mesos_leave_out()] gives
#' these folders for the groups of [mesos_df_from_data()]. A sidebar that
#' lists its pages by name, rather than with `auto`, must leave them out too.
#'
#' @param path *The Quarto project*
#'
#'   `scalar<character>` // *default:* `"."` (`optional`)
#'
#'   The folder with `_quarto.yml`: a website or a book, whose output goes to
#'   one folder. The folder of each version's output is read from
#'   `output-dir` under `project` in `_quarto-<version>.yml` and
#'   `_quarto.yml`, and is `_site` for a website and `_book` for a book where
#'   neither sets it. A project of another type needs `output-dir`.
#'
#' @param output_dirs *The versions and their folders*
#'
#'   `vector<character>` // Required
#'
#'   A folder for each version, named by the version, such as
#'   `c(public = "C:/sites/public", internal = "C:/sites/internal")`. The name
#'   is the Quarto profile the version is rendered with. A folder that exists
#'   is replaced as a whole, so that no page left out since an earlier render
#'   stays in it. It must then be empty, or hold the same version from an
#'   earlier call, which marks its folders with a file `.saros-version`.
#'
#' @param leave_out *Folders to leave out of a version*
#'
#'   `named list` // *default:* `NULL` (`optional`)
#'
#'   For each version named, the folders of the project to leave out of it,
#'   relative to `path`, such as `list(public = "f_uni/Uni_of_C")`.
#'
#' @param quiet *Hide the output of Quarto*
#'
#'   `scalar<logical>` // *default:* `TRUE` (`optional`)
#'
#'   With `workers`, this concerns the last call to Quarto. The output for a
#'   group that fails is saved to a file, which `render_log.csv` names.
#'
#' @param workers *How many groups to render at the same time*
#'
#'   `scalar<integer>` // *default:* `NULL` (`optional`)
#'
#'   With `NULL`, Quarto renders each version in one call, page by page. With a
#'   number, the groups are rendered one by one or side by side, as described
#'   in the section "Many groups". Four is a good start.
#'
#' @param sample *Render this many groups only, to estimate the time*
#'
#'   `scalar<integer>` // *default:* `NULL` (`optional`)
#'
#'   With a number, only that many groups of each version are rendered, and as
#'   many of the pages outside the groups. The call then says how long all of
#'   them can be expected to take with `workers`, and changes no folder of a
#'   version. The groups are spread over the whole report. Give at least as many
#'   as `workers`, since a group takes longer when all workers are busy. Their
#'   results are kept for the full run.
#'
#' @return The folders of the versions, named by version, invisibly. When a
#'   version cannot be rendered, the call stops, and no folder of a version is
#'   changed. With `sample`, the expected time of a full run, as a
#'   [difftime][base::difftime], invisibly.
#' @export
#'
#' @examples
#' \dontrun{
#' render_versions(
#'   path = "Reports/2025",
#'   output_dirs = c(public = "C:/sites/2025/public", internal = "C:/sites/2025/internal"),
#'   leave_out = list(public = "f_uni/Uni_of_C")
#' )
#'
#' # A report with many groups: first the expected time, then all of it.
#' render_versions(
#'   path = "Reports/2025",
#'   output_dirs = c(public = "C:/sites/2025/public"),
#'   workers = 4, sample = 4
#' )
#' render_versions(
#'   path = "Reports/2025",
#'   output_dirs = c(public = "C:/sites/2025/public"),
#'   workers = 4
#' )
#' }
render_versions <- function(path = ".",
                            output_dirs,
                            leave_out = NULL,
                            quiet = TRUE,
                            workers = NULL,
                            sample = NULL) {
  if (!rlang::is_bool(quiet)) {
    cli::cli_abort("{.arg quiet} must be {.code TRUE} or {.code FALSE}.")
  }
  check_versions_count(workers, "workers")
  check_versions_count(sample, "sample")
  if (!is.null(sample) && is.null(workers)) {
    cli::cli_abort("{.arg sample} needs {.arg workers}, the number of groups to render at the same time in the full run.")
  }
  project <- check_versions_project(path)
  versions <- check_versions_output_dirs(output_dirs, project)
  leave_out <- check_versions_leave_out(leave_out, names(versions), project)
  check_versions_destinations(versions)
  rlang::check_installed("quarto", reason = "to render the versions of a report.")

  # The version is passed as `--profile`, which Quarto takes over a
  # QUARTO_PROFILE set in the session rather than adding to it.
  site_dirs <- vapply(names(versions), function(version) {
    versions_site_dir(project, version)
  }, character(1))

  work <- path_clean(tempfile("saros_versions_"))
  fs::dir_create(work)
  on.exit(unlink(work, recursive = TRUE, force = TRUE), add = TRUE)
  # `_freeze` is what must stay out: Quarto would reuse the results in it. The
  # output folders are left out only to spare copying them, as Quarto empties
  # its output folder on a full render and copies no file a page does not link
  # to.
  excluded <- c(
    fs::path(project, c(".git", ".Rproj.user", ".quarto", "_freeze")),
    versions_site_dir(project, NULL, required = FALSE),
    site_dirs,
    versions[path_is_within(versions, project)],
    fs::path(project, render_store_folder),
    work
  )

  if (is.null(workers)) {
    rendered <- character()
    for (version in names(versions)) {
      copy <- fs::path(work, version)
      copy_project_except(project, copy, excluded)
      for (folder in leave_out[[version]]) {
        fs::dir_delete(fs::path(copy, folder))
      }
      rendered[[version]] <- render_version_copy(copy, version, fs::path_rel(site_dirs[[version]], project), quiet)
    }
  } else {
    rendered <- render_versions_by_group(
      project, versions, leave_out, site_dirs, excluded, work,
      workers = workers, sample = sample, quiet = quiet
    )
    if (!is.null(sample)) {
      return(invisible(rendered))
    }
  }

  # Only when every version has rendered.
  for (version in names(versions)) {
    destination <- versions[[version]]
    access_files <- character()
    if (fs::dir_exists(destination)) {
      access_files <- versions_access_files(destination)
      fs::dir_delete(destination)
    }
    fs::dir_create(fs::path_dir(destination))
    fs::dir_copy(rendered[[version]], destination)
    writeLines(
      c(version, "Written by saros.base::render_versions(), which replaces this folder when it renders the version again."),
      fs::path(destination, versions_marker)
    )
    cli::cli_inform("Version {.val {version}}: {.path {destination}}")
    if (length(access_files) > 0L) {
      cli::cli_warn(c(
        "The folder of version {.val {version}} held {length(access_files)} file{?s} of {.fn setup_access_restrictions}, such as {.file {access_files[1]}}, and {?it was/they were} replaced with the folder.",
        "i" = "Run {.fn setup_access_restrictions} on {.path {destination}} again before the folder is published."
      ))
    }
  }
  invisible(versions)
}

# Renders the whole of a copy, and returns the folder of its output.
render_version_copy <- function(copy, version, site, quiet) {
  tryCatch(
    quarto::quarto_render(input = as.character(copy), profile = version, as_job = FALSE, quiet = quiet),
    error = function(e) {
      cli::cli_abort(c(
        "Version {.val {version}} could not be rendered.",
        "i" = "No folder of a version was changed.",
        "i" = if (quiet) "Set {.code quiet = FALSE} to see the output of Quarto."
      ), parent = e)
    }
  )
  rendered <- fs::path(copy, site)
  if (!fs::dir_exists(rendered)) {
    cli::cli_abort(c(
      "Version {.val {version}} was rendered, but its output is not in {.path {rendered}}.",
      "i" = "No folder of a version was changed."
    ))
  }
  rendered
}

versions_marker <- ".saros-version"

# The files that setup_access_restrictions() writes into a site, for Apache,
# Netlify and IIS. For nginx it writes outside the site.
versions_access_names <- c(".htaccess", ".htpasswd", "_headers", "web.config")

versions_access_files <- function(folder) {
  files <- fs::dir_ls(folder, recurse = TRUE, all = TRUE, type = "file")
  as.character(fs::path_rel(files[fs::path_file(files) %in% versions_access_names], folder))
}

check_versions_count <- function(x, arg) {
  if (!is.null(x) && !(rlang::is_scalar_integerish(x, finite = TRUE) && x >= 1)) {
    cli::cli_abort("{.arg {arg}} must be a whole number of at least 1, or {.code NULL}.", call = rlang::caller_env())
  }
}

check_versions_project <- function(path) {
  if (!is_string(path) || !nzchar(path) || !fs::dir_exists(path)) {
    cli::cli_abort("{.arg path} must be the folder of a Quarto project.")
  }
  project <- path_clean(path)
  if (!any(fs::file_exists(fs::path(project, c("_quarto.yml", "_quarto.yaml"))))) {
    cli::cli_abort("{.path {project}} has no {.file _quarto.yml}, so it is not the folder of a Quarto project.")
  }
  project
}

check_versions_output_dirs <- function(output_dirs, project) {
  if (!is.character(output_dirs) || length(output_dirs) == 0L || anyNA(output_dirs) || any(!nzchar(output_dirs))) {
    cli::cli_abort("{.arg output_dirs} must give a folder for each version, such as {.code c(public = \"C:/sites/public\")}.")
  }
  versions <- names(output_dirs)
  if (is.null(versions) || anyNA(versions) || any(!nzchar(versions))) {
    cli::cli_abort("Each folder of {.arg output_dirs} must be named by its version, such as {.code c(public = \"C:/sites/public\")}.")
  }
  # The name is a Quarto profile, and the name of a folder in the copy. A comma
  # would make two profiles of it.
  bad <- versions[!grepl("^[A-Za-z0-9_.-]+$", versions) | versions %in% c(".", "..")]
  if (length(bad) > 0L) {
    cli::cli_abort("The version{?s} {.val {bad}} must be named with letters, digits, {.code _}, {.code -} and {.code .} only, as {?it is a Quarto profile/they are Quarto profiles}.")
  }
  if (anyDuplicated(versions) > 0L) {
    cli::cli_abort("{.arg output_dirs} names the version {.val {unique(versions[duplicated(versions)])}} more than once.")
  }
  folders <- stats::setNames(path_clean(output_dirs), versions)
  same <- duplicated(path_key(folders)) | duplicated(path_key(folders), fromLast = TRUE)
  if (any(same)) {
    cli::cli_abort("The versions {.val {versions[same]}} have the same folder, {.path {folders[same][1]}}.")
  }
  for (version in versions) {
    folder <- folders[[version]]
    if (path_is_within(project, folder)) {
      cli::cli_abort(c(
        "The folder of version {.val {version}}, {.path {folder}}, holds the project.",
        "i" = "It is replaced as a whole. Give a folder outside the project, or one inside it."
      ))
    }
    others <- folders[names(folders) != version]
    inside <- names(others)[path_is_within(folder, others)]
    if (length(inside) > 0L) {
      cli::cli_abort("The folder of version {.val {version}} lies in the folder of version {.val {inside[1]}}, which is replaced as a whole.")
    }
  }
  folders
}

check_versions_leave_out <- function(leave_out, versions, project) {
  if (is.null(leave_out)) {
    return(list())
  }
  if (!is.list(leave_out) || is.null(names(leave_out)) || anyNA(names(leave_out)) || any(!nzchar(names(leave_out)))) {
    cli::cli_abort("{.arg leave_out} must be a list named by version, such as {.code list(public = \"f_uni/Uni_of_C\")}.")
  }
  unknown <- setdiff(names(leave_out), versions)
  if (length(unknown) > 0L) {
    cli::cli_abort(c(
      "{.arg leave_out} names {.val {unknown}}, which {?is not a version/are not versions} of {.arg output_dirs}.",
      "i" = "The versions are {.val {versions}}."
    ))
  }
  out <- lapply(names(leave_out), function(version) {
    folders <- leave_out[[version]]
    if (!is.character(folders) || anyNA(folders) || any(!nzchar(folders))) {
      cli::cli_abort("{.arg leave_out} must give the folders of version {.val {version}} as a character vector.")
    }
    vapply(folders, function(folder) {
      full <- path_clean(fs::path(project, folder))
      if (fs::is_absolute_path(folder) || full == project || !path_is_within(full, project)) {
        cli::cli_abort("The folder {.path {folder}} to leave out of version {.val {version}} must be a folder of the project, given from {.path {project}}.")
      }
      if (!fs::dir_exists(full)) {
        cli::cli_abort("The folder {.path {folder}} to leave out of version {.val {version}} is not in {.path {project}}.")
      }
      as.character(fs::path_rel(full, project))
    }, character(1), USE.NAMES = FALSE)
  })
  stats::setNames(out, names(leave_out))
}

# A folder that exists is replaced as a whole. It must be empty, or one that
# this function wrote for the same version: a mistake in `output_dirs` must not
# delete another folder, or put one version in the folder of another.
check_versions_destinations <- function(versions) {
  for (version in names(versions)) {
    folder <- versions[[version]]
    if (fs::file_exists(folder) && !fs::dir_exists(folder)) {
      cli::cli_abort("The folder of version {.val {version}}, {.path {folder}}, is a file.")
    }
    if (!fs::dir_exists(folder) || length(fs::dir_ls(folder, all = TRUE)) == 0L) {
      next
    }
    marker <- fs::path(folder, versions_marker)
    if (!fs::file_exists(marker)) {
      cli::cli_abort(c(
        "The folder of version {.val {version}}, {.path {folder}}, is not empty, and was not written by {.fn render_versions}.",
        "i" = "It would be replaced as a whole. Give an empty or new folder."
      ))
    }
    held <- readLines(marker, n = 1L, warn = FALSE)
    if (!identical(held, version)) {
      cli::cli_abort(c(
        "The folder of version {.val {version}}, {.path {folder}}, holds the version {.val {held}}.",
        "i" = "Check {.arg output_dirs}, or delete the folder."
      ))
    }
  }
}

# The folder Quarto renders the project to with a profile (NULL for none).
# With `required = FALSE`, character() when there is none inside the project.
#
# It is read from `project:` in `_quarto-<version>.yml` over `_quarto.yml`, as
# Quarto merges them, with the folder Quarto uses for a website or a book when
# neither sets `output-dir`. `quarto inspect` cannot be asked (GH #400): it
# stops on the pages of setup_mesos(), as it resolves the include in the stub
# of a mesos variable from the folder of the stub, where `quarto render`
# resolves it from the page.
versions_site_dir <- function(project, version, required = TRUE) {
  config <- versions_project_options(project, NULL)
  if (!is.null(version)) {
    config <- utils::modifyList(config, versions_project_options(project, version))
  }
  output_dir <- config[["output-dir"]]
  if (is.null(output_dir) && !is.null(config$type)) {
    output_dir <- switch(as.character(config$type)[1],
      website = "_site",
      book = "_book"
    )
  }
  if (!is_string(output_dir) || !nzchar(output_dir)) {
    if (!required) {
      return(character())
    }
    type <- config$type
    if (is_string(type) && !type %in% c("default", "website", "book")) {
      cli::cli_abort(c(
        "{.fn render_versions} does not know which folder a project of {.code type: {type}} renders to.",
        "i" = "Set it as {.field output-dir} under {.field project} in {.file _quarto.yml} of {.path {project}}."
      ))
    }
    cli::cli_abort(c(
      "The project {.path {project}} renders version {.val {version}} next to its sources, not into one folder.",
      "i" = "{.fn render_versions} needs a website or a book, as {.code project: type: website} in {.file _quarto.yml}."
    ))
  }
  site <- path_clean(if (fs::is_absolute_path(output_dir)) output_dir else fs::path(project, output_dir))
  if (site == project || !path_is_within(site, project)) {
    if (!required) {
      return(character())
    }
    cli::cli_abort(c(
      "With version {.val {version}}, Quarto renders the project to {.path {site}}, which is not a folder inside it.",
      "i" = "{.arg output_dirs} gives each version its folder. Leave {.field output-dir} out of the profile, or keep it inside the project."
    ))
  }
  as.character(site)
}

# The options under `project:` in `_quarto.yml`, or for a version in
# `_quarto-<version>.yml`, as a list: empty when there is no such file or key.
# Quarto reads `.yml` before `.yaml`.
versions_project_options <- function(project, version) {
  stem <- if (is.null(version)) "_quarto" else paste0("_quarto-", version)
  files <- as.character(fs::path(project, paste0(stem, c(".yml", ".yaml"))))
  files <- files[fs::file_exists(files)]
  if (length(files) == 0L) {
    return(list())
  }
  config <- tryCatch(yaml::read_yaml(files[1]), error = function(e) {
    cli::cli_abort("{.file {fs::path_file(files[1])}} of {.path {project}} could not be read.", parent = e)
  })
  options <- if (is.list(config)) config$project
  if (is.list(options)) options else list()
}

# Copies `from` to `to`, leaving out the folders and files of `excluded`, and
# the zip files of zip_reports(), which can be larger than all the rest. The
# excluded folders are not entered, so a large `.git` costs nothing.
copy_project_except <- function(from, to, excluded) {
  excluded <- path_key(path_clean(excluded))
  walk <- function(dir) {
    entries <- as.character(fs::dir_ls(dir, all = TRUE))
    entries <- entries[!path_key(path_clean(entries)) %in% excluded]
    entries <- entries[!fs::path_file(entries) %in% listed_zips(dir)]
    is_folder <- fs::is_dir(entries)
    below <- lapply(entries[is_folder], walk)
    list(
      files = c(entries[!is_folder], unlist(lapply(below, `[[`, "files"), use.names = FALSE)),
      folders = c(entries[is_folder], unlist(lapply(below, `[[`, "folders"), use.names = FALSE))
    )
  }
  found <- walk(from)
  fs::dir_create(c(to, fs::path(to, fs::path_rel(found$folders, from))))
  if (length(found$files) > 0L) {
    fs::file_copy(found$files, fs::path(to, fs::path_rel(found$files, from)))
  }
  invisible(to)
}

path_clean <- function(path) {
  as.character(fs::path_norm(fs::path_abs(path)))
}

# Paths compared by name; Windows does not tell upper and lower case apart.
path_key <- function(path) {
  if (.Platform$OS.type == "windows") tolower(path) else path
}

# Whether each of `path` is `parent` or lies inside one of `parent`, by name.
path_is_within <- function(path, parent) {
  path <- path_key(path_clean(path))
  parent <- path_key(path_clean(parent))
  vapply(path, function(one) {
    any(one == parent | startsWith(one, paste0(sub("/$", "", parent), "/")))
  }, logical(1), USE.NAMES = FALSE)
}
