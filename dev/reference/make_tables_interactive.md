# Make the Tables of the Chunk Templates Interactive

Changes a set of chunk templates so that the tables of an HTML report
can be sorted and filtered by the reader, with `gt::opt_interactive()`.
It is of use for long tables, such as one with a row for each
municipality.

Pass the result to
[`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
as `chunk_templates`.

## Usage

``` r
make_tables_interactive(
  chunk_templates,
  ...,
  use_filters = TRUE,
  use_highlight = TRUE,
  locale = NULL
)
```

## Arguments

- chunk_templates:

  *The templates to change*

  `obj:<data.frame>` // Required

  A set of chunk templates, from
  [`get_chunk_template_defaults()`](https://nifu-no.github.io/saros.base/dev/reference/get_chunk_template_defaults.md)
  or of your own. See
  [`get_chunk_template_defaults()`](https://nifu-no.github.io/saros.base/dev/reference/get_chunk_template_defaults.md)
  for its columns.

- ...:

  *More options of the tables*

  Named arguments of `gt::opt_interactive()`, such as
  `use_search = TRUE`, `use_pagination = FALSE` or
  `page_size_default = 25`. Their values are written into the chapter
  files, so they have to be numbers, strings or `TRUE` and `FALSE`. The
  report uses the gt that is installed when it is rendered, and stops at
  an argument that this gt does not have.

- use_filters, use_highlight:

  *Filters, and the row under the pointer*

  `scalar<logical>` // *default:* `TRUE` (`optional`)

  Whether each column has a filter below its heading, and whether the
  row under the pointer is highlighted.

- locale:

  *Language of the buttons*

  `scalar<character>` // *default:* `NULL` (`optional`)

  Passed on to `gt::gt()`, such as `"nb"` for Norwegian. With `NULL`,
  the texts are in English.

## Value

`chunk_templates` with the column `.template` changed.

## Details

`gt::opt_interactive()` is added after each `gt::gt()` in the templates.
A template that already calls `opt_interactive()` is not changed, nor is
one without a table.

Reports in Word, PDF and PowerPoint get the ordinary tables, from the
same chapter files.

gt shows ten rows of an interactive table at a time, with buttons to the
next ones. `use_pagination = FALSE` shows all rows.

## See also

[`get_chunk_template_defaults()`](https://nifu-no.github.io/saros.base/dev/reference/get_chunk_template_defaults.md)
for the templates, and
[`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md),
which takes them.

## Examples

``` r
templates <- make_tables_interactive(
  get_chunk_template_defaults(variant = 1),
  use_pagination = FALSE
)

chapter_structure <- refine_chapter_overview(
  chapter_overview = ex_survey_ch_overview,
  data = ex_survey,
  chunk_templates = templates
)
#> Refining chapter_overview into a chapter_structure ...
#> Hiding 8 entries that no chunk template matches by type: `e_1 (fct) × f_uni
#> (chr), e_2 (fct) × f_uni (chr), e_3 (fct) × f_uni (chr), e_4 (fct) × f_uni
#> (chr), d_1 (fct) × f_uni (chr), d_2 (fct) × f_uni (chr), d_3 (fct) × f_uni
#> (chr), and d_4 (fct) × f_uni (chr)`.
#> Skipping 210 pairs of an entry and a chunk template whose types do not match.
#> Each entry is drafted with the templates that match it.
#> Not using the following variables in `data`: `x2_human, a_7, a_8, f_uni, and
#> resp_status`.
```
