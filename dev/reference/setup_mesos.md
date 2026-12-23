# Simply create qmd-files and yml-files for mesos reports

Simply create qmd-files and yml-files for mesos reports

## Usage

``` r
setup_mesos(
  main_directory = character(),
  mesos_var_subfolder = character(),
  files_to_process,
  mesos_df,
  files_taking_title = c("index.qmd", "report.qmd"),
  read_syntax_pattern = "readRDS\\('",
  read_syntax_replacement = default_read_syntax_replacement(files_to_process,
    main_directory, mesos_df, mesos_var_subfolder),
  qmd_regex = "\\.qmd",
  subtitle_separator = " - ",
  prefix = "{{< include \"",
  suffix = "\" >}}",
  search = FALSE
)
```

## Arguments

- main_directory:

  String, path to where the \_metadata.yml, stub QMD-files and their
  subfolders are created.

- mesos_var_subfolder:

  String, optional name of a subfolder of the mesos_var folder in where
  to place all mesos_group folders. A value containing `/` or `\`
  creates nested directories, so `"Rapport/Del1"` places the group
  folders in `<mesos_var>/Rapport/Del1/`.

- files_to_process:

  Character vector of files used as templates for the mesos stubs. They
  can be in `main_directory` or anywhere else on the same drive, except
  in the folders of the mesos variables. Where they are not in
  `main_directory`, it gets a stub that leads on to them. If it has a
  file of the same name already, the pages use that file instead. The
  pages are named after the files, so each file needs a name of its own.

- mesos_df:

  List of data frames where each is a mesos variable, optionally with a
  variable label indicating its pretty name. The values in the first
  column are the mesos groups. A row where it is NA, empty or spaces
  alone is left out, and the function says how many it left out, and
  returns them in `left_out`.
  [`mesos_df_from_data()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_df_from_data.md)
  makes this list from the data of the survey, leaving out groups with
  too few respondents. An optional second column gives each group's
  abbreviation, which names its folder; supply one for every group, as
  an abbreviation that is NA or empty is an error naming the group it
  belongs to. Omit the column entirely to have abbreviations generated
  from the group names.

- files_taking_title:

  Character vector of files for which titles should be set. Optional but
  recommended.

- read_syntax_pattern, read_syntax_replacement:

  Optional strings, any regex pattern to search and replace in the
  qmd-files. If NULL, will ignore it. A replacement that adds to the end
  of what it replaces, as the default does, is not added a second time,
  so the function can be run again on the same files. Any other
  replacement is made on every run.

       The default makes the data paths lead from the pages to the folder of the
       source file. When that is `main_directory`, it puts `../../` in front of
       them, and one more `../` for each folder in `mesos_var_subfolder`. Set
       `read_syntax_pattern = NULL` in a project with `execute-dir: project`,
       where the paths are right as they are. A replacement of your own is one
       string, or one for each of `files_to_process`.

- qmd_regex:

  String. Experimental feature for allowing Rmarkdown, not yet tested.

- subtitle_separator:

  String or NULL. If a string will add title and subtitle fields to the
  \_metadata.yml-files in the deepest child folders. The title is the
  mesos_group. The subtitle is a concatenation of the folder name of the
  main_directory and the mesos_var label.

- prefix, suffix:

  String for the include section of the stub qmd files.

- search:

  Flag. Whether the pages of the mesos groups are in the search of a
  Quarto website. The default, `FALSE`, writes `search: false` to the
  `_metadata.yml` of the folder of each mesos variable and of each
  group, so that the pages below them are left out of the search. With
  `TRUE`, the setting is not written, and a run with `TRUE` takes out
  what an earlier run wrote.

## Value

A list with `files_renamed`, which is `files_to_process`, `left_out`, a
data frame of the rows of `mesos_df` that were left out, with the
columns `mesos_var`, `group` (`NA`), `n` (the number of rows) and
`reason`, and no rows when nothing was left out, and `folders`, a data
frame of the folder of each group, with the columns `mesos_var`, `group`
and `folder`, as
[`mesos_leave_out()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_leave_out.md)
takes it.
