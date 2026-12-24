# Make Zip Files of Finished Reports

Puts the finished reports of a rendered site into zip files, so that
they can be fetched together: all reports, and all reports at one level,
such as all institutions or all study programmes. Each format, HTML, PDF
and Word, gets zip files of its own, and so does each version of the
reports, such as public and internal. Run it after
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
or `quarto render`.

## Usage

``` r
zip_reports(
  sites,
  output_dir,
  levels = NULL,
  all_reports = TRUE,
  formats = NULL,
  path = "."
)
```

## Arguments

- sites:

  *The folders of the finished reports*

  `vector<character>` // Required

  The folder of each version, named by the version, such as
  `c(public = "C:/sites/public", internal = "C:/sites/internal")`. This
  is what
  [`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
  returns. A single folder, such as `"_site"`, needs no name. Its zip
  files are then put in `output_dir` itself, and their names begin with
  the level.

- output_dir:

  *Where to put the zip files*

  `scalar<character>` // Required

  A folder outside the sites. It is made if it does not exist, with a
  folder for each version.

- levels:

  *The levels that get zip files of their own*

  `vector<character>` // *default:* `NULL` (`optional`)

  With `NULL`, the levels are found in the project: they are the folders
  that
  [`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
  made for the mesos variables. Otherwise, folders of the site, such as
  `"mesos/institution"`. A folder further down, such as
  `"mesos/programme/HVL"`, gives the reports below it. A name is used
  for the level in the names of the files, as in
  `c(universities = "mesos/institution")`.
  [`character()`](https://rdrr.io/r/base/character.html) gives no zip
  files by level.

- all_reports:

  *Whether to make a zip file of all reports*

  `scalar<logical>` // *default:* `TRUE` (`optional`)

- formats:

  *The formats that get zip files*

  `vector<character>` // *default:* `NULL` (`optional`)

  One or more of `"html"`, `"pdf"` and `"docx"`. With `NULL`, those that
  the site has.

- path:

  *The Quarto project*

  `scalar<character>` // *default:* `"."` (`optional`)

  The folder with `_quarto.yml` that the reports were rendered from. It
  is read to find the levels.

## Value

A data frame with a row for each zip file, invisibly: `version`, `level`
(its folder in the site, `NA` for all reports), `format`, `n_reports`
(the number of HTML pages, PDF files or Word files) and `file`.

## The zip files

With the versions `public` and `internal`, and the levels `institution`
and `programme`, the folder `output_dir` gets

    public/public_all_html.zip
    public/public_all_pdf.zip
    public/public_institution_html.zip
    public/public_institution_pdf.zip
    public/public_programme_html.zip
    public/public_programme_pdf.zip
    internal/internal_all_html.zip
    ...

A level or a format that a version does not have gets no file. The
folder of a version holds the zip files of the last call: those of an
earlier call are replaced or deleted, so that none of them holds a
report that has since been left out. Other files in the folder are not
touched. A file `.saros-zips` lists the zip files that belong to the
function.

## HTML reports

The pages keep their folders and names, since they link to each other.
Unpack the whole zip file before opening a page: figures, styles, tabs
and data files are files of their own, which the page finds by their
place. The folder says which level and group a page is for, such as
`mesos/institution/HVL/1_Results.html`.

A zip file of one level holds the folder of the level, and the files
outside it that its pages use, such as styles and a logo. The pages of
the other levels and the front page of the site are not in it. Entries
in the menus that lead to them are removed from the pages in the zip
file, and other links to them become plain text. The site itself is not
changed.

PDF and Word files that the pages link to are in the HTML zip file too.
The search of the site needs a web server, and does not work in unpacked
pages.

## PDF and Word reports

The files lie in one folder, and are named by level, group and chapter,
such as `institution_HVL_1_Results.pdf`, so that a file still tells what
it is when it is sent on. All PDF and Word files of the site count as
reports, except those that `saros::make_link()` writes, which are named
by a code of 32 characters.

## Who can have the files

A zip file has no access restrictions of its own. Whoever can reach it
can read all the reports in it. The function therefore stops when
`output_dir` lies in a site, and leaves out the files that
[`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
writes. Give a zip file only to those who have access to all of its
reports.

## See also

[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md),
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)

## Examples

``` r
if (FALSE) { # \dontrun{
sites <- render_versions(
  path = "Reports/2025",
  output_dirs = c(public = "C:/sites/2025/public", internal = "C:/sites/2025/internal")
)
zip_reports(sites, output_dir = "C:/zip/2025", path = "Reports/2025")

# The PDF files of all institutions only
zip_reports(
  sites,
  output_dir = "C:/zip/2025",
  levels = "mesos/institution",
  all_reports = FALSE,
  formats = "pdf",
  path = "Reports/2025"
)
} # }
```
