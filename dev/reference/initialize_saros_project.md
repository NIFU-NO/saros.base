# Initialize Folder Structure

Can be used programatically from the console, or simply use the New
Project Wizard.

## Usage

``` r
initialize_saros_project(
  path,
  structure_path = NULL,
  numbering_prefix = c("none", "max_local", "max_global"),
  numbering_inheritance = TRUE,
  word_separator = NULL,
  numbering_name_separator = " ",
  replacement_list = NULL,
  numbering_parent_child_separator = word_separator,
  case = c("asis", "sentence", "title", "lower", "upper", "snake"),
  count_existing_folders = NULL,
  r_files_out_path = NULL,
  r_files_source_path = system.file("templates", "r_files.csv", package = "saros.base"),
  r_optionals = TRUE,
  r_add_file_scope = TRUE,
  r_prefix_file_scope = "### ",
  r_add_folder_scope_as_README = FALSE,
  create = TRUE,
  word_reference_folder = "Resources"
)
```

## Arguments

- path:

  String, path to where to create the project files

- structure_path:

  String. Path to the YAML file that defines the folder structure.
  Defaults to system.file("templates", "\_project_structure_en.yaml").

- numbering_prefix:

  String. One of c("none", "max_local", "max_global").

- numbering_inheritance:

  Flag. Whether to inherit numbering from parent folder.

- word_separator:

  String. Replace separators between words in folder names. Defaults to
  NULL.

- numbering_name_separator:

  String. Separator between numbering part and name.

- replacement_list:

  named character vector. Each name in this vector will be replaced with
  its `"{{value}}"` in the structure_path file

- numbering_parent_child_separator:

  String. Defaults to word_separator. Put between the number of a
  folder's parent and the number of the folder itself, so it is not used
  with `numbering_prefix = "none"` or `numbering_inheritance = FALSE`.

- case:

  String. One of c("asis", "sentence", "lower", "upper", "title",
  "snake"). `"sentence"` puts the first letter of a name in upper case
  and the rest in lower case, as
  [`stringr::str_to_sentence()`](https://stringr.tidyverse.org/reference/case.html)
  does; `"title"` does so for each word.

- count_existing_folders:

  Removed in saros.base 2.x. It never had an effect: the numbering of
  the folders starts at 1, whatever is in `path`. A call that gives it
  stops, and says so.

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

- create:

  Flag. Whether to make the folders, and in `initialize_saros_project()`
  the R files of `r_files_out_path`. With `FALSE` nothing is written,
  and the path of each folder is listed instead.

- word_reference_folder:

  String. Name of the folder, as written in `structure_path`, that gets
  `word_reference.docx`, a reference document for reports rendered to
  Word (see
  [`write_word_reference_doc()`](https://nifu-no.github.io/saros.base/dev/reference/write_word_reference_doc.md)).
  If several folders have the name, the first gets it. A file that
  exists is left as it is. Without the Quarto command-line tool the file
  is not made, and a message says so. If NULL, will not create any.

## Value

Returns invisibly `path`

## Details

The naming and numbering arguments apply to the folders of
`structure_path`. The R files of `r_files_out_path`, and their folders,
are named as written in `r_files_source_path` (see
[`create_r_files()`](https://nifu-no.github.io/saros.base/dev/reference/create_r_files.md)).

## Examples

``` r
initialize_saros_project(path = tempdir())
#> RtmpTAxT46
```
