# Preparing the chapter overview

## Chapter overview

The chapter overview can be made when variable names have been
determined.

Each report must have a table, where each line is a chapter. This is
typically an Excel file that is easy to edit manually, or create a data
frame in R.

![](screenshot_chapter_overview.png)

The first row contains column headings. It must contain the following
columns (as a minimum, may contain others as well):

- `"chapter"`: chapter heading, without numbering. Preferably not very
  long.

- `"dep"`: dependent variables. You will be able to get univariates for
  variables you list here. If you want univariates for what you would
  consider to be independent variables, you must also list these here
  (experimental, not tested yet).

- This (and indep below) follows the so-called tidyselect syntax. That
  is, you write in a cell like this: `matches('^s_3'), s_405, s_406`.
  Note that variables (or sets of variables) are separated with commas.
  Note that the way you would write matches() in Stata would not work
  (`s_3*`).

May also contain:

- `"indep"`: independent variables to break down the dependent variables
  on.

- `"author"`: Author, full name. If more, then separate with a
  semicolon.

- Or other variables you may have - can be fine if you need to use the
  same chapter overview to keep track of who at the client is
  responsible for the topic, where in the questionnaire the questions
  are, etc. These are ignored by saros.

`saros::draft_report()` will produce a log of which variables exist in
the dataset but are not used in chapter overview, auxiliary_variables or
mesos_var.

### An index for each instrument

Some readers want one number for each instrument, not a figure of every
item. The items of an instrument share the first part of their labels,
such as “How confident are you in - Planning”, and the chunk templates
of variant 6 turn each such set into an index: the average of the items
for each respondent. Variant 7 does the same for mesos reports.

``` r

structure <- saros.base::refine_chapter_overview(
  chapter_overview = chapter_overview,
  data = data,
  chunk_templates = saros.base::get_chunk_template_defaults(variant = 6)
)
```

Each section then has one figure of its index, and one for each `indep`.
The figure is labelled with the mean, and the caption says what the ends
of the scale stand for.

The averages are automatic, but three things need your judgement.
[`propose_indices()`](https://nifu-no.github.io/saros.base/dev/reference/propose_indices.md)
gives the proposal as a table to go through:

``` r

indices <- saros.base::propose_indices(data)

# A name for the reader, in place of the question
indices$index[startsWith(indices$variable, "se_")] <- "Self-efficacy"
# An item worded in the opposite direction
indices$reverse[indices$variable == "se_3"] <- TRUE
# A set that does not measure one thing
indices$use[startsWith(indices$variable, "misc_")] <- FALSE

structure <- saros.base::refine_chapter_overview(
  chapter_overview = chapter_overview,
  data = data,
  chunk_templates = saros.base::get_chunk_template_defaults(variant = 6),
  indices = indices
)
```

- **Direction.** An item such as “I lose control of the class” must be
  reversed when the others are positive. The column `item_rest` is
  clearly negative for such an item, and
  [`refine_chapter_overview()`](https://nifu-no.github.io/saros.base/dev/reference/refine_chapter_overview.md)
  warns about it when it has no table.
- **Meaning.** Items with the same question do not always measure the
  same thing, and a low `alpha` is a sign of it. Categories without an
  order, such as regions, cannot be averaged, and the function cannot
  see that.
- **Name.** The index is named by the question unless you give it a
  name.

Single questions, sets with different scales and sets with fewer than
three categories are not proposed; `reason` says why. Categories such as
“Don’t know” must be in the setting `categories_treated_as_na` of
`saros::makeme()`, or they count as the highest answer.
