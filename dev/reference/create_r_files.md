# Create Folder with Placeholder R-files Based on Structure in CSV-file

The folders and files are named as written in the `folder_name` and
`file_name` columns of `r_files_source_path`.

## Usage

``` r
create_r_files(
  r_files_out_path,
  r_files_source_path = system.file("templates", "r_files.csv", package = "saros.base"),
  r_optionals = TRUE,
  r_add_file_scope = TRUE,
  r_prefix_file_scope = "### ",
  r_add_folder_scope_as_README = FALSE,
  word_separator = NULL,
  case = NULL,
  numbering_prefix = NULL,
  numbering_inheritance = NULL,
  numbering_parent_child_separator = NULL,
  numbering_name_separator = NULL
)
```

## Arguments

- r_files_out_path:

  String, path to where to place R placeholder files. If NULL, will not
  create any. Each file is placed in the folder named in its
  `folder_name` column.

- r_files_source_path:

  String, path to where to find CSV-field containing the columns
  folder_name, folder_scope, file_name, file_scope. If NULL, defaults to
  system.file("templates", "r_files.csv")).

- r_optionals:

  Flag. Whether to add files marked as 1 (or TRUE) in the optional
  column (`Optional` in the template). Defaults to TRUE.

- r_add_file_scope:

  Flag. Whether to add value from column 'file_scope' to beginning of
  each file. Default to TRUE.

- r_prefix_file_scope:

  String to add before file_scope. Defaults to "### "

- r_add_folder_scope_as_README:

  Flag. Whether to create README file in each folder with the
  folder_scope column cell in r_files_source_path. Defaults to FALSE.

- word_separator, case, numbering_prefix, numbering_inheritance,
  numbering_parent_child_separator, numbering_name_separator:

  Removed in saros.base 2.x. They never changed the names that
  `create_r_files()` writes. A call that gives one of them stops, and
  says so.
  [`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md)
  takes them for the folders of `structure_path`.

## Value

No return value, called for side effects

## Examples

``` r
create_r_files(r_files_out_path = tempdir())
```
