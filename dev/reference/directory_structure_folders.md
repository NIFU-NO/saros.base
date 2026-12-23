# The folders of a folder structure

The folders of a folder structure

## Usage

``` r
directory_structure_folders(
  folder_structure,
  path,
  numbering_prefix,
  numbering_inheritance,
  word_separator,
  numbering_parent_child_separator,
  numbering_name_separator,
  case,
  replacement_list
)
```

## Arguments

- folder_structure:

  List. The structure, as read from its YAML file.

- path:

  String, path to where to create the project files

- numbering_prefix:

  String. One of c("none", "max_local", "max_global").

- numbering_inheritance:

  Flag. Whether to inherit numbering from parent folder.

- word_separator:

  String. Replace separators between words in folder names. Defaults to
  NULL.

- numbering_parent_child_separator:

  String. Defaults to word_separator. Put between the number of a
  folder's parent and the number of the folder itself, so it is not used
  with `numbering_prefix = "none"` or `numbering_inheritance = FALSE`.

- numbering_name_separator:

  String. Separator between numbering part and name.

- case:

  String. One of c("asis", "sentence", "lower", "upper", "title",
  "snake"). `"sentence"` puts the first letter of a name in upper case
  and the rest in lower case, as
  [`stringr::str_to_sentence()`](https://stringr.tidyverse.org/reference/case.html)
  does; `"title"` does so for each word.

- replacement_list:

  named character vector. Each name in this vector will be replaced with
  its `"{{value}}"` in the structure_path file

## Value

Data frame with a row for each folder, a folder before those in it:
`name`, as written in the structure, and `path`.
