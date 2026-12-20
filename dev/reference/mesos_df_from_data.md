# Mesos groups from the data, leaving out groups with too few respondents

Makes the `mesos_df` that
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
takes, from the data of the survey: one data frame for each mesos
variable, with the groups that have at least `min_n` respondents. It
says which groups it leaves out, and why, both in a message for each
mesos variable and in the table `left_out`.

## Usage

``` r
mesos_df_from_data(data, mesos_vars, abbreviation_vars = NULL, min_n = 1)
```

## Arguments

- data:

  A data frame with one row for each respondent.

- mesos_vars:

  Character vector. The columns of `data` that are mesos variables. Each
  is a character or factor column, and its variable label, if any, is
  kept for
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md),
  which shows it as the name of the mesos variable.

- abbreviation_vars:

  Named character vector, or `NULL` (default). For a mesos variable
  whose groups have an abbreviation in `data`, which names the folder of
  the group, the name is the mesos variable and the value the column of
  the abbreviation, such as `c(school = "school_abbr")`. Each group must
  have one abbreviation. Mesos variables that are not named here get
  abbreviations made from the group names by
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md).

- min_n:

  Whole number, at least 1. The fewest respondents a group can have and
  still get its pages. Defaults to 1, which leaves out only groups that
  no one has, and rows that have no group.

## Value

A list with

- `mesos_df`:

  The list of data frames to pass to
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  as `mesos_df`, named by mesos variable.

- `left_out`:

  A data frame of the groups left out, with the columns `mesos_var`,
  `group`, `n` (its respondents) and `reason`.

## Details

A group is a value of the mesos variable. Its respondents are the rows
of `data` with that value. For a factor, every level is a group, so a
level that no one has is left out with `n = 0`. Rows where the mesos
variable is missing, empty or spaces alone belong to no group, and are
counted in `left_out` as one row with `group = NA`.

## See also

[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md),
which also returns `left_out`, for the rows of `mesos_df` without a
group name.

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
```
