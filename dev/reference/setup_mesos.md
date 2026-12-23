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
  from the group names. The columns `.title` and `.level_1`, `.level_2`
  and so on give each group a title and the units it belongs to (see the
  section Parents). A second column whose name starts with a dot is one
  of those, and no abbreviation.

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
       them, and one more `../` for each folder in `mesos_var_subfolder` and
       for each level of parents. Where the pages of the mesos variables lie
       at different depths, it takes the paths from the folder of the Quarto
       project instead (see the section Pages at different depths). Set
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
frame of the folder of each group, with the columns `mesos_var`,
`group`, `folder` and `parent_levels` (the levels of parents above it, 0
without parents), as
[`mesos_leave_out()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_leave_out.md)
takes it.

## Parents

An element of `mesos_df` can put its groups under the units they belong
to, such as programmes under their institution and campus. Its columns
`.level_1`, `.level_2` and so on give the parent of each group at each
level, the top level first, and `.title` the title of each group. The
first column is then the value of the group in the data, by which its
pages are filtered: a group has one row, one title, and one parent at
each level.
[`mesos_df_from_data()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_df_from_data.md)
makes such elements with `title_vars` and `parent_vars`.

The pages of a group are then in `<name>/<parent>/.../<group>/`, below
the folders of `mesos_var_subfolder` if any, where `<name>` is the name
of the element in `mesos_df`, or its column where it has none. So two
elements can have the groups of one column, each with parents of its
own, such as programmes by institution and by subject area. Their pages
are made, and rendered, for each. Without a variable label, the title of
the mesos variable is `<name>`. An element without these columns is in
the folder of its column, whatever its name.

A parent is named by its value, and its folder by the value cut to 12
characters. A folder of a parent or a group needs a name of its own
among those of the same parent only, and a number is added where two
would have the same. A generated abbreviation of a group is made from
its title.

Each parent gets an index page with its value as the title. It lists the
parents below it, or its groups, as Quarto renders the project, so a
group that a version of
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
leaves out is not listed. The index page of the mesos variable lists the
parents of the top level. A group is listed by its first page in
`files_taking_title`, or else by its first page. Quarto warns about a
listed page that has no YAML header of its own, which a page in
`files_taking_title` has.

With
[`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md),
the parents of the top level can be the restricted folders: with
`rel_path_base_to_parent_of_user_restricted_folder` set to the folder of
the mesos variable, such as `"mesos/programme"`, a row with
`folder = "HVL"` in `username_folder_matching_df` gives a user every
group of that parent. A user for one group alone is then not possible.

## Pages at different depths

With parents, or with a `mesos_var_subfolder` that differs between the
mesos variables, their pages can lie at different depths. They share the
source files, which hold one data path, so the default of
`read_syntax_replacement` then takes the path from the folder of the
Quarto project, which Quarto gives as `QUARTO_PROJECT_DIR`, such as
`readRDS(fs::path(Sys.getenv("QUARTO_PROJECT_DIR", "."), "mesos") / 'data.rds')`.
Outside of Quarto, the path is taken from the working directory. The
stubs in `main_directory` that lead on to source files kept elsewhere
include them from the folder of the project, by a path that starts with
`/`.

`main_directory` must then be in the folder of a Quarto project, with
its `_quarto.yml`, and so must source files kept elsewhere. A data path
that starts with `../`, as a run for pages at one depth writes, stops
the function: draft the chapters again. A run for pages at one depth
leaves a path from the folder of the project as it is, which is right
for the pages at any depth.
