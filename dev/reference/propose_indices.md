# Propose Indices of Related Questions

The items of an instrument share the first part of their labels, such as
"How confident are you in - Planning". `propose_indices()` finds these
sets in the data, says which of them can be averaged into an index, and
which items seem to be worded in the opposite direction of the others.

The chunk templates of variant 6 and 7 of
[`get_chunk_template_defaults()`](https://nifu-no.github.io/saros.base/dev/reference/get_chunk_template_defaults.md)
make the same indices without this function. Use it to look at the
proposal and change it: rename an index, reverse an item or leave out a
set. Then give the table to
[`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
as `indices`. It can be stored as a spreadsheet in between.

## Usage

``` r
propose_indices(data, label_separator = " - ", categories_treated_as_na = NULL)
```

## Arguments

- data:

  *Survey data*

  `obj:<data.frame>|obj:<tbl_df>` // Required

- label_separator:

  *Variable label separator*

  `scalar<character>` // *default:* `" - "` (`optional`)

- categories_treated_as_na:

  *Categories that are not answers*

  `vector<character>` // *default:* `NULL` (`optional`)

  Such as "Don't know". With `NULL`, the setting of `saros::makeme()`,
  if it is set in this session. The report itself uses the setting in
  effect when it is rendered.

## Value

A data frame with a row for each question:

- `index`:

  The name of the index, for the reader: the shared part of the labels.

- `variable`:

  The column name of the question.

- `item`:

  The rest of the label.

- `use`:

  Whether the question goes into the index.

- `reverse`:

  Whether to turn the question around. Always `FALSE` in the proposal,
  as only you can tell.

- `item_rest`:

  The correlation between the question and the average of the others. A
  clearly negative one, below -0.2, is a sign that the question must be
  reversed.

- `alpha`:

  Cronbach's alpha of the set, as its questions are in the data.

- `reason`:

  Why the set is not proposed, or `NA`.

[`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
reads `index`, `variable`, `use` and `reverse`. The last two can be left
out.

## Details

A set gets `use = FALSE`, with the reason, when

- it has a single question,

- its questions have different scales, or are neither factors nor
  numbers,

- its questions have fewer than three categories, such as "Yes" and
  "No".

These rules cannot see what the questions mean. Read through the
proposal, and set `use` to `FALSE` for

- categories without an order, such as regions,

- items that do not measure the same thing. A low `alpha` is a sign of
  it.

## See also

[`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md),
[`get_chunk_template_defaults()`](https://nifu-no.github.io/saros.base/dev/reference/get_chunk_template_defaults.md)

## Examples

``` r
indices <- propose_indices(ex_survey)
indices[, c("index", "variable", "use", "reason")]
#>                                                                                                    index
#> 1                                                                                                 Gender
#> 2                                                                                   Is respondent human?
#> 3                                                                        In which country were you born?
#> 4                                                                       Do you consent to the following?
#> 5                                                                       Do you consent to the following?
#> 6                                                                       Do you consent to the following?
#> 7                                                                       Do you consent to the following?
#> 8                                                                       Do you consent to the following?
#> 9                                                                       Do you consent to the following?
#> 10                                                                      Do you consent to the following?
#> 11                                                                      Do you consent to the following?
#> 12                                                                      Do you consent to the following?
#> 13                                                                        How much do you like living in
#> 14                                                                        How much do you like living in
#> 15                                                                        How much do you like living in
#> 16                                                           How many years of experience do you have in
#> 17                                                           How many years of experience do you have in
#> 18                                                    Rate your degree of confidence doing the following
#> 19                                                    Rate your degree of confidence doing the following
#> 20                                                    Rate your degree of confidence doing the following
#> 21                                                    Rate your degree of confidence doing the following
#> 22                                                                    How often do you do the following?
#> 23                                                                    How often do you do the following?
#> 24                                                                    How often do you do the following?
#> 25                                                                    How often do you do the following?
#> 26                                     To what extent do you agree or disagree to the following policies
#> 27                                     To what extent do you agree or disagree to the following policies
#> 28                                     To what extent do you agree or disagree to the following policies
#> 29                                     To what extent do you agree or disagree to the following policies
#> 30                                     Which of the following universities would you prefer to study at?
#> 31                                                               Do you have any comments to the survey?
#> 32 Response status (1=Not sent out, 2=Unopened, 3=Some responses, 4=Completed, 5=Excused, 6=Not serious)
#>          variable   use                      reason
#> 1          x1_sex FALSE           a single question
#> 2        x2_human FALSE           a single question
#> 3  x3_nationality FALSE           a single question
#> 4             a_1 FALSE fewer than three categories
#> 5             a_2 FALSE fewer than three categories
#> 6             a_3 FALSE fewer than three categories
#> 7             a_4 FALSE fewer than three categories
#> 8             a_5 FALSE fewer than three categories
#> 9             a_6 FALSE fewer than three categories
#> 10            a_7 FALSE fewer than three categories
#> 11            a_8 FALSE fewer than three categories
#> 12            a_9 FALSE fewer than three categories
#> 13            b_1  TRUE                        <NA>
#> 14            b_2  TRUE                        <NA>
#> 15            b_3  TRUE                        <NA>
#> 16            c_1  TRUE                        <NA>
#> 17            c_2  TRUE                        <NA>
#> 18            d_1  TRUE                        <NA>
#> 19            d_2  TRUE                        <NA>
#> 20            d_3  TRUE                        <NA>
#> 21            d_4  TRUE                        <NA>
#> 22            e_1  TRUE                        <NA>
#> 23            e_2  TRUE                        <NA>
#> 24            e_3  TRUE                        <NA>
#> 25            e_4  TRUE                        <NA>
#> 26            p_1  TRUE                        <NA>
#> 27            p_2  TRUE                        <NA>
#> 28            p_3  TRUE                        <NA>
#> 29            p_4  TRUE                        <NA>
#> 30          f_uni FALSE neither factors nor numbers
#> 31  open_comments FALSE neither factors nor numbers
#> 32    resp_status FALSE           a single question

# Another name, and a question that is worded the other way around
policies <- startsWith(indices$variable, "p_")
indices$index[policies] <- "Support of the parties"
indices$reverse[indices$variable == "p_2"] <- TRUE
structure <- refine_chapter_overview(
  chapter_overview = data.frame(chapter = "Politics", dep = "p_1:p_4"),
  data = ex_survey,
  chunk_templates = get_chunk_template_defaults(variant = 6),
  indices = indices
)
#> Refining chapter_overview into a chapter_structure ...
#> Skipping 4 pairs of an entry and a chunk template whose types do not match.
#> Each entry is drafted with the templates that match it.
#> Making 1 index, the average of related questions: "Support of the parties".
#> Not using the following variables in `data`: `x1_sex, x2_human, x3_nationality,
#> a_1, a_2, a_3, a_4, a_5, a_6, a_7, a_8, a_9, b_1, b_2, b_3, c_1, c_2, d_1, d_2,
#> d_3, d_4, e_1, e_2, e_3, e_4, f_uni, open_comments, and resp_status`.
structure[, c(".variable_name_dep", ".index_label", ".index_reverse")]
#> # A tibble: 4 × 3
#>   .variable_name_dep .index_label           .index_reverse
#>   <fct>              <chr>                  <chr>         
#> 1 p_1                Support of the parties NA            
#> 2 p_2                Support of the parties p_2           
#> 3 p_3                Support of the parties NA            
#> 4 p_4                Support of the parties NA            
```
