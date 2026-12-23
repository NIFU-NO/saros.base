# Folders to leave out of each version of a report

Turns the groups of
[`mesos_df_from_data()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_df_from_data.md),
made with `versions`, and the folders that
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
made for them, into the `leave_out` of
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md):
for each version, the folders of the groups that do not get it.

## Usage

``` r
mesos_leave_out(groups, setup, path = ".")
```

## Arguments

- groups:

  The list that
  [`mesos_df_from_data()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_df_from_data.md)
  returns when it is given `versions`, or its table `groups`.

- setup:

  The list that
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  or
  [`setup_mesos_structure()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos_structure.md)
  returns, or its table `folders`. A table without the column
  `parent_levels` has no parents.

- path:

  String. The folder of the Quarto project, as given to
  [`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md).
  The folders are given from it. Defaults to the working directory,
  which is also where the folders of `setup` are read from when they are
  not absolute.

## Value

A list named by version, with the folders to leave out of each, as
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
takes it in `leave_out`. A version that leaves out no folder has an
empty character vector.

## Details

A folder of a group that gets no version, which
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
makes when it is given more groups than
[`mesos_df_from_data()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_df_from_data.md)
kept, is left out of every version. The function stops when the two do
not belong together: when a folder is of a group that `groups` does not
have, or a group that gets a version has no folder.

Where none of the groups of a parent gets a version (see the section
Parents of
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)),
the folder of the parent is left out in their place, so that its index
page is not left with nothing to list. A group in two mesos variables of
one column, such as programmes by institution and by subject area, is
left out of both.

## See also

[`mesos_df_from_data()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_df_from_data.md),
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md),
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)

## Examples

``` r
data <- data.frame(school = rep(c("Ashby", "Brook", "Cole"), c(12, 4, 2)))
groups <- mesos_df_from_data(
  data, "school",
  versions = list(public = list(min_n = 10), internal = list(min_n = 3))
)
#> Version "public" leaves out 2 groups of `school` with fewer than 10
#> respondents: Brook (4) and Cole (2).
#> Version "internal" leaves out 1 group of `school` with fewer than 3
#> respondents: Cole (2).
project <- tempfile("report")
dir.create(project)
chapter <- file.path(project, "_chapter.qmd")
writeLines(c("---", "title: Chapter", "---"), chapter)
setup <- setup_mesos(
  main_directory = project,
  files_to_process = chapter,
  mesos_df = groups$mesos_df,
  read_syntax_pattern = NULL,
  read_syntax_replacement = NULL
)
mesos_leave_out(groups, setup, path = project)
#> $public
#> [1] "school/Brook"
#> 
#> $internal
#> character(0)
#> 
```
