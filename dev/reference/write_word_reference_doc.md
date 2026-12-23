# Write a Word Reference Document for Reports

Writes a Word file that Quarto takes the styles of a rendered Word
report from. It is the default reference document of Pandoc, with other
table styles: the tables of the default chunk templates, which are made
with [`knitr::kable()`](https://rdrr.io/pkg/knitr/man/kable.html) when
rendered to Word, get a bold header row with a line under it and text of
10.5 points, and are centred on the page.

## Usage

``` r
write_word_reference_doc(path, overwrite = FALSE)
```

## Arguments

- path:

  String. Path of the file to write, which ends in `.docx`. Its folder
  is made if it does not exist.

- overwrite:

  Flag. Whether to replace a file that exists. With `FALSE`, the
  default, such a file stops the function.

## Value

`path`, invisibly.

## Details

The document is made with the Pandoc that comes with Quarto, so the
Quarto command-line tool must be installed.

## Using the document

Name the file as `reference-doc` in `_quarto.yml`, with its path from
the folder of `_quarto.yml`. For a project made with
[`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md),
which has the file in its folder `Resources`, the path may be
`../Resources/word_reference.docx`.

    project:
      post-render:
        - Rscript -e "saros::quarto_docx_post_render()"
    format:
      docx:
        reference-doc: word_reference.docx

The line under `post-render` lets the columns fit their contents and
gives them back their alignment, which Quarto replaces in tables with a
label. It needs saros 2.x. The quotes around the code must be double
quotes, and the line goes before a step that makes PDF files of the Word
files.

## Changing the styles

Open the document in Word, change its styles and save it. Quarto puts
figures, callouts and tables with a label in a table of their own, in
the style "Table", which sets the 10.5 points. The styles "Body Text"
and "Caption" therefore set the size of the body text, so that captions
and callouts keep it. To change the size of the body text, change it in
those two and in the defaults of the document (in Word: Manage Styles,
Set Defaults), but not in "Normal", which the text of the tables is
based on.

Two things follow the tables, as Word cannot tell them apart: callouts
are centred on the page, and a list without space between its items has
the size of a table when it is in a callout.

## Examples

``` r
write_word_reference_doc(file.path(tempdir(), "word_reference.docx"), overwrite = TRUE)
```
