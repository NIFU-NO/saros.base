# Create directory structure for mesos reports (improved version)

This is an improved, easier-to-use version of
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md).
It creates the directory structure, QMD stub files, and YAML metadata
files needed for mesos (multi-group) reports without requiring manual
working directory management.

## Usage

``` r
setup_mesos_structure(
  main_directory,
  files_to_process,
  mesos_groups,
  mesos_var_subfolder = character(),
  files_taking_title = c("index.qmd", "report.qmd"),
  subtitle_separator = " - ",
  include_prefix = "{{< include \"",
  include_suffix = "\" >}}",
  read_syntax_pattern = "readRDS\\('(?!\\.\\.?/|[/~\\\\]|[A-Za-z]+:)",
  read_syntax_replacement = paste0("readRDS('", path_up_from_mesos_page(mesos_groups,
    mesos_var_subfolder))
)
```

## Arguments

- main_directory:

  String. Path to where the structure will be created. Can be an
  absolute path or relative path. The path will be created if it doesn't
  exist. Unlike
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md),
  this parameter is required and has no default to avoid accidental file
  creation in unexpected locations.

- files_to_process:

  Character vector of paths to template QMD files to use as the basis
  for creating stub files. These files should typically have filenames
  starting with underscore (e.g., `_report.qmd`).

- mesos_groups:

  A named list or data frame specifying the grouping structure.

  - If a **named list**: names are mesos variable names, values are
    character vectors of group names. Example:
    `list(region = c("North", "South", "East"))`

  - If a **data frame**: Use the same format as
    [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md) -
    a list of single-column data frames with optional variable labels.

- mesos_var_subfolder:

  Optional character vector. Subfolder path(s) within each mesos
  variable folder where group folders should be placed. Default is no
  subfolder (empty character vector). A value containing `/` or `\`
  creates nested directories, so `"reports/Q1"` places the group folders
  in `<mesos_var>/reports/Q1/`.

- files_taking_title:

  Character vector of filenames that should receive title metadata.
  Default is `c("index.qmd", "report.qmd")`.

- subtitle_separator:

  String or NULL. If a string, adds title and subtitle fields to
  `_metadata.yml` files in the deepest child folders. The subtitle is a
  concatenation of the output directory basename, mesos variable label,
  and group name. Default is `" - "`. Set to `NULL` to disable.

- include_prefix, include_suffix:

  Strings for the include directive in stub QMD files. Default creates
  Quarto-style includes: `{{< include "..." >}}`

- read_syntax_pattern, read_syntax_replacement:

  Strings, a regex pattern to search for in `files_to_process` and what
  to replace it by. **This changes the source files.** A chapter from
  [`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
  reads its data with a path that is right from its own folder, but the
  pages are rendered from the folders of the groups. The default puts
  one `../` in front of such a path for each folder between
  `main_directory` and the pages: two, and one more for each folder in
  `mesos_var_subfolder`. It leaves absolute paths alone, as well as
  paths that start with `../` or `./`, so the function can be run again
  on the same files. It also leaves all paths alone in a project with
  `execute-dir: project`, where they are right as they are. Set
  `read_syntax_pattern = NULL` to leave the source files unchanged.

## Value

Invisibly returns a list with information about created files.

## Examples

``` r
if (FALSE) { # \dontrun{
# Simple example with a named list
setup_mesos_structure(
  main_directory = "reports/2024",
  files_to_process = c("_report.qmd", "_index.qmd"),
  mesos_groups = list(
    region = c("North", "South", "East", "West"),
    department = c("Sales", "Marketing", "IT")
  )
)

# With subfolder and custom labels
setup_mesos_structure(
  main_directory = "./output",
  files_to_process = "_analysis.qmd",
  mesos_groups = list(
    country = c("Norway", "Sweden", "Denmark")
  ),
  mesos_var_subfolder = "reports/Q1"
)
} # }
```
