# Mesos groups from the data, by the number of respondents and the response rate

Makes the `mesos_df` that
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
takes, from the data of the survey: one data frame for each mesos
variable, with the groups that get a report. A group gets one when it
has at least `min_n` respondents and, with `min_rate`, a response rate
of at least the one that its number of respondents calls for. The
function says which groups it leaves out, and why, in a message for each
mesos variable and in the tables `left_out` and `groups`.

## Usage

``` r
mesos_df_from_data(
  data,
  mesos_vars,
  abbreviation_vars = NULL,
  min_n = 1,
  min_rate = NULL,
  population = NULL,
  versions = NULL,
  title_vars = NULL,
  parent_vars = NULL
)
```

## Arguments

- data:

  A data frame with one row for each respondent.

- mesos_vars:

  Character vector. The columns of `data` that are mesos variables. Each
  is a character or factor column, and its variable label, if any, is
  kept for
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md),
  which shows it as the name of the mesos variable. A name, such as
  `c(programme = "programme_code")`, names the element of `mesos_df` and
  the folder of the mesos variable, so a column can be in it more than
  once, under names of its own (see the section Parents). Without a
  name, both are the column.

- abbreviation_vars:

  Named character vector, or `NULL` (default). For a mesos variable
  whose groups have an abbreviation in `data`, which names the folder of
  the group, the name is the mesos variable, as named in `mesos_vars`,
  and the value the column of the abbreviation, such as
  `c(school = "school_abbr")`. Each group must have one abbreviation.
  Mesos variables that are not named here get abbreviations made from
  the group names, or their titles, by
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md).

- min_n:

  Whole number, at least 1. The fewest respondents a group can have and
  still get its pages. Defaults to 1, which leaves out only groups that
  no one has, and rows that have no group.

- min_rate:

  The lowest response rate a group can have and still get its pages, or
  `NULL` (default) for no rule by response rate. Either a data frame
  with the columns `n` and `rate`, a row for each number of respondents
  from which a rate applies (see the section Response rate), or a single
  rate for every group. A rate is a number from 0 to 1. `n` holds whole
  numbers, each once, and the smallest must be at most `min_n`, so that
  every group with enough respondents has a rate to meet. Needs
  `population`.

- population:

  The size of each group, for the response rate, or `NULL` (default). A
  list named by the column of the mesos variable, whatever its name in
  `mesos_vars`, of data frames, each with a column named like the mesos
  variable for the groups and a numeric column `size`, such as
  `list(school = data.frame(school = c("Ashby", "Brook"), size = c(40, 12)))`.
  This is the table that `saros::makeme(hide_prop_denominator = )`
  takes. Every group with respondents in `data` must have a size, and a
  group with more respondents than its size stops the function. With
  `min_rate`, every mesos variable needs a table.

- versions:

  Rules for each version of the report, or `NULL` (default) for one set
  of rules. A list named by version, each element a list with `min_n`
  and `min_rate`, as the arguments of the same names, such as
  `list(public = list(min_n = 10, min_rate = 0.5), internal = list(min_n = 3))`.
  The names are the versions of
  [`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md).
  A version without `min_n` takes 1, and one without `min_rate` has no
  rule by response rate. With `versions`, give `min_n` and `min_rate` in
  it, not as arguments.

- title_vars:

  Named character vector, or `NULL` (default). For a mesos variable
  whose groups have a title in another column of `data`, such as codes
  with a name each, the name is the mesos variable, as named in
  `mesos_vars`, and the value the column of the title, such as
  `c(programme = "programme_name")`. Each group must have one title.

- parent_vars:

  Named list, or `NULL` (default). For a mesos variable whose groups
  belong to other units, the name is the mesos variable, as named in
  `mesos_vars`, and the value the columns of `data` with the parents of
  each group, the top level first, such as
  `list(programme = c("institution", "campus"))`. Each group must have
  one value in each of these columns.

## Value

A list with

- `mesos_df`:

  The list of data frames to pass to
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  as `mesos_df`, named as in `mesos_vars`. With `versions`, it has the
  groups that get at least one version. A mesos variable with a title,
  parents or a name of its own has the columns `.title` and `.level_1`,
  `.level_2` and so on.

- `left_out`:

  A data frame of the groups that get no report, with the columns
  `mesos_var`, `group`, `n` (its respondents) and `reason`. With
  `versions`, the groups that get none of them, with the reason of each
  version, such as
  `"public: fewer than 10 respondents; internal: fewer than 3 respondents"`.

- `groups`:

  A data frame with a row for each group, and with `versions` for each
  group and version, with the columns `mesos_var`, `group`, `version`
  (`NA` without `versions`), `n`, `size` and `rate` (`NA` without a
  size), `report` (`TRUE` for a group that gets the report) and `reason`
  (`NA` for a group that gets it).

## Details

A group is a value of the mesos variable. Its respondents are the rows
of `data` with that value. For a factor, every level is a group, so a
level that no one has is left out with `n = 0`, and so is a group of
`population` that no one has. Rows where the mesos variable is missing,
empty or spaces alone belong to no group, and are counted in `left_out`
as one row with `group = NA`.

## Response rate

The response rate of a group is its number of respondents divided by its
size in `population`, and it is compared as it is, without rounding.
`min_rate` gives the lowest rate for each number of respondents: a group
uses the row with the largest `n` that it reaches. With

    min_rate = data.frame(n = c(1, 20, 50), rate = c(0.8, 0.5, 0.3))

a group of 1 to 19 respondents needs a rate of at least 80%, a group of
20 to 49 respondents at least 50%, and a group of 50 or more at least
30%. A group is judged by its own numbers alone, so what happens to one
group, of the same mesos variable or of another, does not change what
happens to the others.

## Parents

The groups of a mesos variable can belong to other units, such as
programmes to an institution and a campus. With `parent_vars`, the
element of `mesos_df` has a column for the parent at each level, and
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
puts the folder of each group in the folders of its parents. A group is
still one value of its column, by which its pages are filtered, so it
must have one parent at each level. Where two institutions have a
programme of the same name, the column needs a value that tells them
apart, such as a code, and `title_vars` the name to show:

    mesos_df_from_data(
      data,
      mesos_vars = c(
        "institution",
        programme = "programme_code",
        programme_by_subject = "programme_code"
      ),
      title_vars = c(programme = "programme_name", programme_by_subject = "programme_name"),
      parent_vars = list(programme = c("institution", "campus"), programme_by_subject = "subject")
    )

gives the same programmes under their institution and campus, and under
their subject area. A column is judged once, whatever the number of its
names, so `groups` and `left_out` have its groups once.

## Versions

`versions` gives each version of the report rules of its own, such as a
public version that leaves out more groups than an internal one.
`mesos_df` then has every group that gets at least one version, and
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
makes pages for all of them.
[`mesos_leave_out()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_leave_out.md)
turns `groups` and the folders that
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
returns into the `leave_out` of
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md),
which leaves the pages of the other groups out of each version.

## See also

[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md),
which also returns `left_out`, for the rows of `mesos_df` without a
group name.
[`mesos_leave_out()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_leave_out.md),
for the versions.

## Examples

``` r
data <- data.frame(
  school = c("Ashby", "Ashby", "Ashby", "Brook", NA),
  region = c("North", "North", "South", "South", "South")
)
groups <- mesos_df_from_data(data, mesos_vars = c("school", "region"), min_n = 2)
#> Left out 1 group of `school` with fewer than 2 respondents: Brook (1).
#> Left out 1 respondent with no group name (NA or empty) in `school`.
groups$left_out
#>   mesos_var group n                      reason
#> 1    school Brook 1    fewer than 2 respondents
#> 2    school  <NA> 1 no group name (NA or empty)
groups$mesos_df
#> $school
#>   school
#> 1  Ashby
#> 
#> $region
#>   region
#> 1  North
#> 2  South
#> 

# By the response rate, with a public and an internal version
sizes <- list(
  school = data.frame(school = c("Ashby", "Brook"), size = c(4, 5)),
  region = data.frame(region = c("North", "South"), size = c(2, 10))
)
groups <- mesos_df_from_data(
  data, mesos_vars = c("school", "region"), population = sizes,
  versions = list(
    public = list(min_n = 2, min_rate = 0.5),
    internal = list(min_n = 1)
  )
)
#> Version "public" leaves out 1 group of `school` with fewer than 2 respondents:
#> Brook (1).
#> Version "public" leaves out 1 group of `region` with response rate below 50%:
#> South (3).
#> Left out 1 respondent with no group name (NA or empty) in `school`.
groups$groups
#>   mesos_var group  version n size rate report                   reason
#> 1    school Ashby   public 3    4 0.75   TRUE                     <NA>
#> 2    school Ashby internal 3    4 0.75   TRUE                     <NA>
#> 3    school Brook   public 1    5 0.20  FALSE fewer than 2 respondents
#> 4    school Brook internal 1    5 0.20   TRUE                     <NA>
#> 5    region North   public 2    2 1.00   TRUE                     <NA>
#> 6    region North internal 2    2 1.00   TRUE                     <NA>
#> 7    region South   public 3   10 0.30  FALSE  response rate below 50%
#> 8    region South internal 3   10 0.30   TRUE                     <NA>

# Classes under their school: the code tells them apart, the name is the
# title, and each school gets a folder with its classes in it
classes <- data.frame(
  class = c("A-1", "A-1", "B-1", "B-1"),
  name = "Class 1",
  school = c("Ashby", "Ashby", "Brook", "Brook")
)
groups <- mesos_df_from_data(
  classes, mesos_vars = "class", min_n = 2,
  title_vars = c(class = "name"), parent_vars = list(class = "school")
)
groups$mesos_df
#> $class
#>   class  .title .level_1
#> 1   A-1 Class 1    Ashby
#> 2   B-1 Class 1    Brook
#> 
```
