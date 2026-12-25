# Configure Saros settings for a project

## See the respective template R script files, YAML-files and QMD-files.

``` r

saros.base::get_chunk_template_defaults()
```

``` markdown
  .template_name .template_variable_type_dep .template_variable_type_indep
1  cat_plot_html                     fct;ord                       fct;ord
2  cat_plot_html                     fct;ord                          <NA>
3  int_plot_html                     int;dbl                       fct;ord
4 int_table_html                     int;dbl                          <NA>
5 cat_table_html                     fct;ord                       fct;ord
6 cat_table_html                     fct;ord                          <NA>
7      chr_table                         chr                          <NA>
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      .template
1 \n::: {{#fig-{.chunk_name}}}\n\n```{{r, fig.height=saros::fig_height_h_barchart(n_y={.n_dep}, n_cats_y={.n_cats_dep}, max_chars_cats_y={.max_chars_cats_dep}, max_chars_labels_y={.max_chars_labels_dep}, n_x={.n_indep}, n_cats_x={.n_cats_indep}, max_chars_cats_x={.max_chars_cats_indep}, max_chars_labels_x={.max_chars_labels_indep})}}\n{.obj_name} <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype = 'cat_plot_html')\nnrange <- stringi::stri_c('N = ', saros::n_range2({.obj_name}))\nlink <- saros::make_link(data = {.obj_name}$data)\nlink_plot <- saros::make_link(data = {.obj_name}, \n\t\tfile_suffix = '.png', link_prefix='[PNG](', \n\t\tsave_fn = saros::ggsaver)\nx <- I(paste0(c(nrange, link, link_plot), collapse=', '))\nsaros::girafe(ggobj = {.obj_name})\n```\n\n_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_. `{r} x`.\n\n:::\n\n\n
2                                                                                                                                                                                                                           \n::: {{#fig-{.chunk_name}}}\n\n```{{r, fig.height=saros::fig_height_h_barchart(n_y={.n_dep}, n_cats_y={.n_cats_dep}, max_chars_labels_y={.max_chars_labels_dep}, max_chars_cats_y={.max_chars_cats_dep})}}\n{.obj_name} <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\ttype = 'cat_plot_html')\nnrange <- stringi::stri_c('N = ', saros::n_range2({.obj_name}))\nlink <- saros::make_link(data = {.obj_name}$data)\nlink_plot <- saros::make_link(data = {.obj_name}, \n\t\tfile_suffix = '.png', link_prefix='[PNG](', \n\t\tsave_fn = saros::ggsaver)\nx <- I(paste0(c(nrange, link, link_plot), collapse=', '))\nsaros::girafe(ggobj = {.obj_name})\n```\n\n_{.variable_label_prefix_dep}_. `{r} x`.\n\n:::\n\n
3                                                                                                                                                                                                                                                                                                                                                                                 \n::: {{#fig-{.chunk_name}}}\n\n```{r}\n{.obj_name} <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\tindep = c({.variable_name_indep}), \n\t\ttype = 'int_plot_html')\nlink <- saros::make_link(data = {.obj_name}$data)\nlink_plot <- saros::make_link(data = {.obj_name}, \n\t\tfile_suffix = '.png', link_prefix='[PNG](', \n\t\tsave_fn = saros::ggsaver)\nx <- I(paste0(c(link, link_plot), collapse=', '))\nsaros::girafe(ggobj = {.obj_name})\n```\n\n_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_. `{r} x`.\n\n:::\n\n
4                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     \n::: {{#tbl-{.chunk_name}}}\n\n```{r}\n{.obj_name} <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\ttype = 'int_table_html')\nlink <- saros::make_link(data = {.obj_name})\nx <- I(link)\nif (knitr::pandoc_to('docx')) knitr::kable({.obj_name}) else gt::gt({.obj_name})\n```\n\n_{.variable_label_prefix_dep}_. `{r} x`.\n\n:::\n\n\n
5                                                                                                                                                                                                                                                                                                              \n::: {{#tbl-{.chunk_name}}}\n\n```{r}\n{.obj_name} <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}),  \n\t\tindep = c({.variable_name_indep}), \n\t\ttype = 'cat_table_html')\nnrange <- stringi::stri_c('N = ', saros::n_range(data = data_{.chapter_foldername}, \n\tdep = c({.variable_name_dep}), \n\tindep = c({.variable_name_indep})))\nlink <- saros::make_link(data={.obj_name})\nx <- I(paste0(c(nrange, link), collapse=', '))\nif (knitr::pandoc_to('docx')) knitr::kable({.obj_name}) else gt::gt({.obj_name})\n```\n\n_{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_. `{r} x`.\n\n:::\n\n\n
6                                                                                                                                                                                                                                                                                                                                                                                                                                          \n::: {{#tbl-{.chunk_name}}}\n\n```{r}\n{.obj_name} <- \n\tdata_{.chapter_foldername} |>\n\t\tsaros::makeme(dep = c({.variable_name_dep}), \n\t\ttype = 'cat_table_html')\nnrange <- stringi::stri_c('N = ', saros::n_range(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep})))\nlink <- saros::make_link(data={.obj_name})\nx <- I(paste0(c(nrange, link), collapse=', '))\nif (knitr::pandoc_to('docx')) knitr::kable({.obj_name}) else gt::gt({.obj_name})\n```\n\n_{.variable_label_prefix_dep}_. `{r} x`.\n\n:::\n\n\n
7                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      \n::: {{#tbl-{.chunk_name}}}\n\n```{r}\n{.obj_name} <- \n\tsaros::makeme(data = data_{.chapter_foldername}, \n\t\tdep = c({.variable_name_dep}), \n\t\ttype = 'chr_table_html')\nif (knitr::pandoc_to('docx')) knitr::kable({.obj_name}) else gt::gt({.obj_name})\n```\n\n_{.variable_label_prefix_dep}_.\n\n:::\n\n\n
```

## Display rules

The display rules of a report say what it does not show: a question that
too few have answered, or whose answers vary too little, and the answer
categories that do not count as answers. They are settings of
`saros::makeme()`. Keep them in one YAML file for each report cycle, and
give its path to
[`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md):

``` r

saros.base::draft_report(
  data = data,
  chapter_structure = chapter_structure,
  path = "Reports/2025/drafts",
  display_rules = "Settings/2025/display_rules.yaml"
)
```

[`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
checks the file against the data before it writes anything. Each chapter
then gets a chunk, after the one that loads its data, that reads the
file when the chapter is rendered. To change a rule, change its value in
the file and render again. The chapters need not be drafted again.

### The file

``` yaml
makeme:
  hide_for_crowd_if_valid_n_below:
    default: 10
    variables:
      follow_up_1: 20
      follow_up_2: 20
  hide_for_crowd_if_category_k_below: 2
  categories_treated_as_na: ["Don't know", "Not relevant"]
profiles:
  internal:
    makeme:
      hide_for_crowd_if_valid_n_below: 0
```

Every key under `makeme:` is an argument of `saros::makeme()`, and takes
what the argument takes. A key that is not one, such as a misspelled
one, stops
[`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
and the render, with a message that names it and the argument closest to
it. `data`, `dep` and `indep` belong to each figure and table, and
cannot be set here.

A threshold can differ between questions. `default:` holds the value for
the questions not named, and `variables:` a value for each question
named, by its column name in the data. The file above sets
`hide_for_crowd_if_valid_n_below = c(follow_up_1 = 20, follow_up_2 = 20, 10)`.
Without `default:`, the questions not named keep the default of
`saros::makeme()`.

A setting that takes a data frame, such as `hide_prop_denominator` with
the size of each group, takes a list of rows, each with the same keys:

``` yaml
makeme:
  hide_for_crowd_if_valid_prop_below: 0.5
  hide_prop_denominator:
    - f_uni: Uni of A
      size: 120
    - f_uni: Uni of B
      size: 80
```

### The settings that hide a question

A question is hidden for a crowd, such as all respondents or the target
group of a mesos report, when one of these rules applies.
`?saros::makeme` describes each of them, and the other settings the file
can hold.

| Setting | The question is hidden for a crowd when | Default |
|----|----|----|
| `hide_for_crowd_if_valid_n_below` | fewer than this many have answered it | 0 |
| `hide_for_crowd_if_category_k_below` | fewer than this many of its categories are used | 2 |
| `hide_for_crowd_if_category_n_below` | one of its categories has fewer answers than this, but some | 0 |
| `hide_for_crowd_if_cell_n_below` | a category, within a group of the independent variable, has fewer answers than this, but some | 0 |
| `hide_for_crowd_if_valid_prop_below` | the share who answered it, of those who could have, is below this | 0 |
| `hide_for_crowd_if_units_below` | its answers come from fewer units than this, such as study programmes | 0 |
| `hide_for_crowd_if_unit_coverage_below` | the units that answered it, as a share of the units of the crowd, are below this | 0 |

A value of 0 turns the rule off. Each of them can differ between
questions, with `default:` and `variables:`.

Some settings go with these rules:

- `categories_treated_as_na` lists the answer categories that do not
  count as answers, such as “Don’t know”. The rules do not count them,
  and the mean and median leave them out.
- `hide_prop_numerator` says what `hide_for_crowd_if_valid_prop_below`
  counts as an answer: `"valid"`, the default, or `"all"`, which counts
  the categories of `categories_treated_as_na` too.
  `hide_prop_denominator` says who could have answered: `"asked"`, the
  default, those who answered at least one question of the figure or
  table; `"respondents"`, all of the crowd; or a table with the size of
  each group, such as the number of registered students.
- `hide_coverage_unit_var` names the column of the units, for the two
  rules on units. `hide_coverage_units` is a table with the number of
  units in each group, units without respondents included, and
  `hide_coverage_unit_min_n` the number of answers a unit needs to
  count.
- `hide_for_all_crowds_if_hidden_for_crowd` names a crowd, such as
  `target`. A question hidden for that crowd is then hidden for every
  crowd.

### Versions of a report

Under `profiles:`, the file can hold other values for a version of the
report, such as an internal one. When Quarto renders with a profile, as
with `quarto render --profile internal` or with the environment variable
`QUARTO_PROFILE=internal`, each setting of that profile replaces the
setting of the same name under `makeme:` as a whole. In the file above,
the internal version sets `hide_for_crowd_if_valid_n_below` to 0 for
every question, `follow_up_1` and `follow_up_2` included. The settings
the profile does not name stay as they are under `makeme:`.

Put the strictest values under `makeme:`. A profile that is not in the
file is passed over without a word, since the file need not have one for
every Quarto profile. A version rendered without its profile, or with a
misspelled one, then keeps the strictest values.

[`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
checks every profile in the file, also those that it is not rendered
with.

Render the versions with
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md),
which renders each into a folder of its own; see
[`vignette("vig_31_render")`](https://nifu-no.github.io/saros.base/dev/articles/vig_31_render.md).
Rendering them one after the other in the project is not safe: Quarto
shares its cache of results, `_freeze`, between profiles, so with
`freeze: auto` a version can show the results of the version rendered
before it. Quarto also reads `_quarto-internal.yml`, next to
`_quarto.yml`, when it renders with the profile `internal`, which is
where a version can be made to show which it is.

### Adding a question

Put its column name under `variables:` of the setting, with its value,
and render again. If the question is new in the report, also add it to
the chapter overview and draft the report again, with the same
`display_rules`. A column name that is not in the data stops
[`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
and the render, with a message that names it.

### Changing the division into chapters

By default, each chapter reads the whole dataset
(`chapter_dataset = "whole"`), so every question that the file names is
there, whatever chapter it is in. Change the chapter overview and draft
the report again. The file stays as it is.

With `chapter_dataset = "chapter"`, each chapter has only the columns of
its own questions. Its chunk then leaves out the questions of the other
chapters, rather than stop on them.

### Where the file is found

The chunk gives the path of the file from the folder of the Quarto
project around the chapters, and while Quarto renders a project,
[`read_display_rules()`](https://nifu-no.github.io/saros.base/dev/reference/read_display_rules.md)
takes a relative path from there. Every page finds the file that way,
the pages of a mesos report that
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
puts in folders below the chapters included. Without a Quarto project,
the path is from the folder of the chapters.

### In a script

The same rules can be set in an R session, for figures and tables made
outside a report:

``` r

saros::global_settings_set(
  new = saros.base::read_display_rules("Settings/2025/display_rules.yaml", data = data),
  fn_name = "makeme"
)
```

## Tabs, and sections to open and close

A chapter has a section for each question, and in it one for each
independent variable, with a figure and a table. Shown one below the
other, these make a long page.
[`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
can show them as tabs, or let the reader open and close them:

``` r

saros.base::draft_report(
  data = data,
  chapter_structure = chapter_structure,
  path = "Reports/2025/drafts",
  tabset_heading_for_group = ".variable_name_indep",
  collapsible_heading_for_group = ".template_name"
)
```

Each question now has a tab for the results of everyone and one for each
independent variable. In each tab, the figure and the table are closed
until the reader clicks on `Figure` or `Table`.

The names are the grouping columns of the chapters, set with
`organize_by` in
[`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md).
By default, these can be used:

| Column | The sections |
|----|----|
| `.variable_label_prefix_dep` | One for each question |
| `.variable_name_indep` | One for each independent variable, and one for the results without any |
| `.template_name` | One for the figure and one for the table |

`all_collapsed = FALSE` shows the sections open at first.
`section_labels` changes the texts, such as
`c(cat_plot_html = "Figur", cat_table_html = "Tabell", .no_indep = "Alle", .collapsible = "Vis eller skjul")`
for a report in Norwegian.

Tabs and the content of collapsible sections are not in the table of
contents of the page. Reports in Word, PDF and PowerPoint show all
sections, one below the other.

## The look of the figures

`saros::makeme()` makes plain figures and leaves their look to the
project. Until the project sets a ggplot2 theme, the figures of a
drafted chapter look the way ggplot2 makes them by default. In a bar
chart the legend stands to the right of the bars and takes its width
from them, the more the longer the answer categories are. The axes have
the names of columns that `makeme()` uses inside as titles, such as
`.variable_label` and `.proportion`.

This theme is a place to start. It puts the legend below the bars and
leaves out the titles of the axes:

``` r

ggplot2::theme_set(
  ggplot2::theme_classic() +
    ggplot2::theme(
      legend.position = "bottom",
      axis.title = ggplot2::element_blank()
    )
)
```

Quarto renders each chapter in an R session of its own, so the theme has
to be set in each chapter. Put it in a chunk in a file of its own, such
as `Settings/chapter_start.qmd`:

```` markdown
```{{r}}
#| include: false
ggplot2::theme_set(
  ggplot2::theme_classic() +
    ggplot2::theme(
      legend.position = "bottom",
      axis.title = ggplot2::element_blank()
    )
)
```
````

Then give its path to
[`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md):

``` r

saros.base::draft_report(
  data = data,
  chapter_structure = chapter_structure,
  path = "Reports/2025/drafts",
  chapter_qmd_start_section_filepath = "Settings/chapter_start.qmd"
)
```

[`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
puts the content of the file in each chapter, after the chunks that set
up the chapter and before its first figure. It reads the file as a
`glue` template, which is why the chunk opens with ```` ```{{r}} ````: a
brace that is to be in the chapter is written twice. The content is
copied when the chapters are drafted, so draft them again after changing
the file.

`?ggplot2::theme` lists what else a theme can change, such as the font
and its size.
