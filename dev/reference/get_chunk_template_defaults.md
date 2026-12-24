# Get a Set of Default Chunk Templates

A chunk template is the text that
[`draft_report()`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md)
writes into a chapter file for one output, such as a figure or a table:
a code chunk that calls `saros::makeme()`, and the caption below it.
saros.base comes with seven sets of templates, called variants. This
function returns one of them, to look at, to change, or to pass to
[`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
as `chunk_templates`.

## Usage

``` r
get_chunk_template_defaults(variant = 1)
```

## Arguments

- variant:

  *Which set to return*

  `scalar<integer>` // *default:* `1` (`optional`)

  A whole number from 1 to 7. See the section Variants.

## Value

A data frame with one row per template and the columns `.template_name`,
`.template_variable_type_dep`, `.template_variable_type_indep` and
`.template`.

## Columns

A set has one row per template and four columns. A set of your own needs
all four.

- `.template_name`:

  A name for the template, such as `cat_plot_html`. It becomes part of
  the chunk labels and object names in the report. Two rows can share a
  name when they differ in the variable types they are for.

- `.template_variable_type_dep`:

  The types of dependent variable the template is for, separated by
  semicolons: `fct;ord` for unordered and ordered factors, `int;dbl` for
  numbers, `chr` for free text.

- `.template_variable_type_indep`:

  The same for the independent variable. `NA` marks a template for
  dependent variables on their own.

- `.template`:

  The text to write, as a
  [`glue::glue()`](https://glue.tidyverse.org/reference/glue.html)
  template. A name in single braces, such as `{.variable_name_dep}`, is
  replaced with that column of the chapter structure. Double braces give
  a literal brace, so `{{r}}` is written as `{r}`.

A variable is used with every template that names its type. A variable
whose type no template names is left out of the report, and
[`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
says so in a message.

## Templates

- `cat_plot_html`:

  A bar chart, for factors.

- `int_plot_html`:

  A violin plot with a box plot inside, for numbers.

- `int_table_html`:

  A table of summary statistics, such as N, mean, median and spread, for
  numbers.

- `cat_table_html`:

  A table of the percentage in each category, and N, for factors.

- `chr_table`:

  A table that lists the answers, for free text.

- `index_plot_html`:

  A violin plot of an index: the average of related questions for each
  respondent, labelled with its mean. For sets of factors or numbers.
  Only in variant 6 and 7.

`cat_plot_html`, `int_plot_html`, `cat_table_html` and `index_plot_html`
exist both with and without an independent variable, which is always a
factor. `int_table_html` and `chr_table` exist only without one. Each
template calls `saros::makeme()` with the `type` of the same name,
except `chr_table`, whose type is `chr_table_html`, and
`index_plot_html`, which makes an `int_plot_html` of the column that
`saros::add_index()` adds.

The table templates print the table with `gt::gt()`, and with
[`knitr::kable()`](https://rdrr.io/pkg/knitr/man/kable.html) when the
report is rendered to Word: Word reports a file as damaged when a gt
table is in a table float.
[`make_tables_interactive()`](https://nifu-no.github.io/saros.base/dev/reference/make_tables_interactive.md)
changes a set so that the reader of an HTML report can sort and filter
the tables.

## Variants

- 1:

  For a report on the whole data set, and the default. Each chunk makes
  one figure or table, and works out its own caption text: the N and the
  download links.

- 2:

  For a mesos report. Each chunk makes the output for the target group
  and for the others, and shows the two as tabs.

- 3:

  For a mesos report. The target group and the others have a chunk each,
  in a tabset, with a page break between them.

- 4:

  For a mesos report. Figures are laid out by
  `saros::crowd_plots_as_tabset()`, and a bar chart is followed by a
  sentence from `saros::txt_from_cat_mesos_plots()`. Tables are as in
  variant 2.

- 5:

  For a report on the whole data set. As variant 1 with shorter chunks:
  the caption text of a figure comes from
  `saros::get_fig_title_suffix_from_ggplot()`.

- 6:

  Indices, for a report on the whole data set. Only `index_plot_html`:
  one figure for each set of related questions, and none for the
  questions themselves.

- 7:

  Indices, for a mesos report, laid out as the figures of variant 4.

A mesos report compares one group, the target, with everyone else.
Variants 2, 3, 4 and 7 take the group from `params$mesos_var` and
`params$mesos_group`, so a chapter drafted with them needs those two
parameters to render. In variants 2, 4 and 7, a crowd that the
`hide_for_crowd_if_*` rules of `saros::makeme()` leave with nothing to
show gets no tab.

Where those rules hide a question, a note from `saros::hidden_note()`
says so in its place, and the figure or table keeps its caption. The
note says that nothing is shown, or which questions are left out. In
variant 3 the tab of a hidden crowd keeps the note, with the label of
the question as its caption. The text comes from the translations
`hidden_note`, `hidden_note_some_prefix` and `hidden_note_some_suffix`
of saros, which a report sets as it sets the crowd labels below.

Their `chr_table` shows the open answers of the target group only. A
report that has set `hide_for_crowd_if_valid_n_below` with
`saros::global_settings_set()` shows them when the group has at least
that many respondents in the data of the chapter. For figures and other
tables `saros::makeme()` compares that number with the answers to the
question. Few respondents write an open answer, so that would leave out
the answers of most groups, large ones included. The other
`hide_for_crowd_if_*_n_below` rules do not apply to open answers. An
answer can still say who wrote it: read the open answers before a report
is published.

The tabs carry the crowd labels of saros, which are `Target` and
`Others` unless the report has set its own earlier in the chapter:
`saros::global_settings_set(new = list(translations = list(crowd_target = "Own group", crowd_others = "Everyone else")), fn_name = "makeme")`.

Under each table of a categorical variable, the three count N for the
group the table shows, with `saros::n_range(crowd = )`, and every
template of the three calls `saros::hidden_note()`. saros 2.0.0.9000 has
both; saros 1.6.2 has neither, and 1.6.3 has only the argument. So a
mesos report drafted with this version needs saros 2.0.0.9000 or later.
Each of its chapters opens with a check: with a saros that lacks either,
it stops there and says what to install.

The variants do not all have the same templates for numbers:

|                                              |     |     |     |     |     |
|----------------------------------------------|-----|-----|-----|-----|-----|
| Template                                     | 1   | 2   | 3   | 4   | 5   |
| `int_plot_html` with an independent variable | yes | yes | no  | yes | yes |
| `int_plot_html` without                      | no  | yes | no  | yes | yes |
| `int_table_html`                             | yes | no  | no  | no  | no  |

Every one of these has `cat_plot_html` and `cat_table_html`, both with
and without an independent variable, and `chr_table`.

## Indices

With variant 6 or 7,
[`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
makes one index for each section of related questions, the items that
share the first part of their labels. It leaves out single questions,
sets with different scales and sets with fewer than three categories,
and says so. It warns about questions that seem to be worded in the
opposite direction of the others.
[`propose_indices()`](https://nifu-no.github.io/saros.base/dev/reference/propose_indices.md)
gives the same proposal as a table, to change names, reverse questions
and choose the sets.

To show the questions as well, put two sets together:
`rbind(get_chunk_template_defaults(6), get_chunk_template_defaults(5))`.

A report drafted with these variants needs a saros that has
`saros::add_index()`, and stops with what to install if it does not.

## See also

[`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md),
which takes a set as `chunk_templates`, and
[`propose_indices()`](https://nifu-no.github.io/saros.base/dev/reference/propose_indices.md).

## Examples

``` r
# The default set, without the long template text
templates <- get_chunk_template_defaults()
templates[, c(
  ".template_name",
  ".template_variable_type_dep",
  ".template_variable_type_indep"
)]
#>   .template_name .template_variable_type_dep .template_variable_type_indep
#> 1  cat_plot_html                     fct;ord                       fct;ord
#> 2  cat_plot_html                     fct;ord                          <NA>
#> 3  int_plot_html                     int;dbl                       fct;ord
#> 4 int_table_html                     int;dbl                          <NA>
#> 5 cat_table_html                     fct;ord                       fct;ord
#> 6 cat_table_html                     fct;ord                          <NA>
#> 7      chr_table                         chr                          <NA>

# The text of one template
cat(templates$.template[1])
#> 
#> ::: {{#fig-{.chunk_name}}}
#> 
#> ```{{r, fig.height=saros::fig_height_h_barchart(n_y={.n_dep}, n_cats_y={.n_cats_dep}, max_chars_cats_y={.max_chars_cats_dep}, max_chars_labels_y={.max_chars_labels_dep}, n_x={.n_indep}, n_cats_x={.n_cats_indep}, max_chars_cats_x={.max_chars_cats_indep}, max_chars_labels_x={.max_chars_labels_indep})}}
#> {.obj_name} <- 
#>  data_{.chapter_foldername} |>
#>      saros::makeme(dep = c({.variable_name_dep}), 
#>      indep = c({.variable_name_indep}), 
#>      type = 'cat_plot_html')
#> nrange <- stringi::stri_c('N = ', saros::n_range2({.obj_name}))
#> link <- saros::make_link(data = {.obj_name}$data)
#> link_plot <- saros::make_link(data = {.obj_name}, 
#>      file_suffix = '.png', link_prefix='[PNG](', 
#>      save_fn = saros::ggsaver)
#> x <- I(paste0(c(nrange, link, link_plot), collapse=', '))
#> saros::girafe(ggobj = {.obj_name})
#> ```
#> 
#> _{.variable_label_prefix_dep}_ by _{tolower(.variable_label_prefix_indep)}_. `{{r}} x`.
#> 
#> :::
#> 
#> 

# A set for mesos reports
get_chunk_template_defaults(variant = 2)$.template_name
#> [1] "cat_plot_html"  "cat_plot_html"  "int_plot_html"  "int_plot_html" 
#> [5] "cat_table_html" "cat_table_html" "chr_table"     

# A set of your own: only the figures of the default set
figures_only <- templates[grepl("plot", templates$.template_name), ]
figures_only$.template_name
#> [1] "cat_plot_html" "cat_plot_html" "int_plot_html"
```
