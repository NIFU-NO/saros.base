# Read the Display Rules of a Report

Reads a YAML file with the settings of `saros::makeme()` for a report
cycle, such as the thresholds of the `hide_for_crowd_if_*` rules, checks
it, and returns the settings as a list for
`saros::global_settings_set()`.

With `display_rules`,
[`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
checks the file when it drafts and writes a chunk into every chapter
that reads the file and sets the settings. Changing a value in the file
and rendering again is then enough.
[`vignette("vig_03_configure_report_cycle")`](https://nifu-no.github.io/saros.base/dev/articles/vig_03_configure_report_cycle.md)
explains the settings that hide a question, and how to add a question or
change the division into chapters.

## Usage

``` r
read_display_rules(
  path,
  data = NULL,
  profile = NULL,
  missing_variables = c("stop", "omit")
)
```

## Arguments

- path:

  *The YAML file*

  `scalar<character>` // Required

  A relative path is taken from the folder of the Quarto project while
  Quarto renders a project (`QUARTO_PROJECT_DIR`), and from the working
  directory otherwise.

- data:

  *Data to check the questions against*

  `data.frame` // *default:* `NULL` (`optional`)

  The questions named under `variables:` are checked against the columns
  of `data`. With `NULL` they are not checked here, and
  `saros::makeme()` checks them against the data of each call.

- profile:

  *Profiles to use*

  `vector<character>` // *default:* `NULL` (`optional`)

  The profiles whose settings replace those under `makeme:`, in this
  order. With `NULL`, the profiles Quarto renders with
  (`QUARTO_PROFILE`), if any. A profile that is not in the file is
  passed over, so the file need not have one for every Quarto profile.
  Use [`character()`](https://rdrr.io/r/base/character.html) for none.

- missing_variables:

  *A question that is not in `data`*

  `scalar<character>` // *default:* `"stop"` (`optional`)

  `"stop"` stops with a message that names it. `"omit"` leaves it out,
  for a chapter with data of its own, as with
  `draft_report(chapter_dataset = "chapter")`: a question of another
  chapter is not in it.

## Value

A named list of settings, for
`saros::global_settings_set(new = , fn_name = "makeme")`.

## The file

The settings are under `makeme:`, by the names of the arguments of
`saros::makeme()`. A setting that can differ between questions, such as
a threshold, takes `default:` for the questions not named and
`variables:` with a value for each question named, by its column name in
the data:

    makeme:
      hide_for_crowd_if_valid_n_below:
        default: 10
        variables:
          follow_up_1: 20
      hide_for_crowd_if_category_k_below: 2
      categories_treated_as_na: ["Don't know"]
    profiles:
      internal:
        makeme:
          hide_for_crowd_if_valid_n_below: 0

This sets `hide_for_crowd_if_valid_n_below = c(follow_up_1 = 20, 10)`.
Without `default:`, the questions not named keep the default of
`saros::makeme()`.

A setting that takes a data frame, such as `hide_prop_denominator` with
the size of each group, takes a list of rows, each with the same keys:

    makeme:
      hide_for_crowd_if_valid_prop_below: 0.5
      hide_prop_denominator:
        - f_uni: Uni of A
          size: 120
        - f_uni: Uni of B
          size: 80

`profiles:` holds the values for versions of a report, such as a public
and an internal one. When Quarto renders with a profile, as with
`quarto render --profile internal`, each setting of that profile
replaces the setting of the same name under `makeme:` as a whole. Put
the strictest values under `makeme:`, so that a version rendered without
its profile, or with a profile that is misspelled, keeps them.
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
renders each version into a folder of its own.

The file stops with a message that names what is wrong:

- a key that is not an argument of `saros::makeme()`, also in a profile
  that is not used;

- `data`, `dep` or `indep`, which belong to each call;

- a list of rows whose rows differ in their keys;

- with `data`, a question under `variables:` that is not a column of it.

## Examples

``` r
rules <- tempfile(fileext = ".yaml")
writeLines(c(
  "makeme:",
  "  hide_for_crowd_if_valid_n_below:",
  "    default: 10",
  "    variables:",
  "      b_1: 20",
  "profiles:",
  "  internal:",
  "    makeme:",
  "      hide_for_crowd_if_valid_n_below: 0"
), rules)
if (rlang::is_installed("saros")) {
  read_display_rules(rules, data = ex_survey)
  read_display_rules(rules, profile = "internal")
}
```
