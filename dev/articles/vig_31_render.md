# Render

The idea behind the Saros concept is that you can create temporary
documents for internal quality assurance, but that the main point is to
compile the interactive website at the same time as creating the reports
in PDF and Word (where all the chapters are merged and automatically
added to the cover page, colophon, etc). In principle, several ways to
start this process, but for now this is what works best:

- In `000_initialize_project.R` under `paths$site`, you use a folder on
  your machine, outside of OneDrive/Sharepoint/Teams. An example is
  “C:/Users/%HOMEPATH%/AppData/Local/Saros”.
- Why not in a folder for cloud storage? Well, Sharepoint/Microsoft has
  a silly limitation on the number of characters in file paths of
  approx. 260 characters, and spaces count for 3 characters (%20). If
  you use caching in Quarto, you run the risk of Windows not finding the
  files…
- The website files can add up to many MB and it is good not to store
  this in the common area’s storage space.
- This obviously entails disadvantages, such as navigating to these
  files and sharing across project members…

## Reports in Word

Quarto takes the styles of a Word file from a reference document.
[`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md)
puts one into the folder `Resources` of a new project,
`word_reference.docx`, and
[`write_word_reference_doc()`](https://nifu-no.github.io/saros.base/dev/reference/write_word_reference_doc.md)
writes one for a project that you have. With it, the tables of the
default chunk templates are centred and have a bold header row with a
line under it and text of 10.5 points. Name it in `_quarto.yml`, with
its path from the folder of that file:

``` yaml
project:
  post-render:
    - Rscript -e "saros::quarto_docx_post_render()"
format:
  docx:
    reference-doc: ../Resources/word_reference.docx
```

The line under `post-render` lets the columns of the tables fit their
contents, and gives them back their alignment. It needs saros 2.x. The
quotes around the code must be double quotes: with single quotes it does
nothing on Windows. Put the line before a step that makes PDF files of
the Word files.

Open `word_reference.docx` in Word to change the styles.
[`?write_word_reference_doc`](https://nifu-no.github.io/saros.base/dev/reference/write_word_reference_doc.md)
says which of them to change for the size of the text.

If your organization has a Word template of its own, give its style
“Table” a bold header row and centred alignment instead, and use that
template as `reference-doc`.

## Presentations in PowerPoint

[`write_pptx_format()`](https://nifu-no.github.io/saros.base/dev/reference/write_pptx_format.md)
adds the format `saros-pptx` to a Quarto project. Give it the folder
with `_quarto.yml`, once for each project:

``` r

saros.base::write_pptx_format("Reports/2025")
```

Then render a chapter with it in the terminal:

    quarto render Reports/2025/1_Chapter.qmd --to saros-pptx

The chapter needs no change, and the website and the other reports are
rendered as before. Each figure gets a slide, with the headings above it
as title. The tabs of the target group and the others become a slide
each, and a chart with many questions is divided over several slides.
That needs saros 2.x.

The tables of the chunk templates are left out, as they mostly repeat
the figures, and a message says how many. Add `-M saros-tables:true` to
the command to include them. For a PowerPoint template of your own, add
`-M reference-doc:template.pptx`, with its path from the folder of the
chapter.

Look through the presentation before you use it. A long table, or a long
text between the figures, can be longer than its slide. See
[`?write_pptx_format`](https://nifu-no.github.io/saros.base/dev/reference/write_pptx_format.md)
for the details.

Do not use the format `pptx` of Quarto for these chapters. It leaves out
tables, and all figures in tabs, without an error.

## Versions of a report

A report can have versions, such as a public one with strict thresholds
and an internal one for the institution itself, with lower ones. A
version is a Quarto profile.
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
renders each version from the same chapter files into a folder of its
own:

``` r

saros.base::render_versions(
  path = "Reports/2025",
  output_dirs = c(
    public = "C:/Users/me/AppData/Local/Saros/2025/public",
    internal = "C:/Users/me/AppData/Local/Saros/2025/internal"
  ),
  leave_out = list(public = "f_uni/Uni_of_C")
)
```

The thresholds of each version come from the profiles of the display
rules file. See the section “Versions of a report” in
[`vignette("vig_03_configure_report_cycle")`](https://nifu-no.github.io/saros.base/dev/articles/vig_03_configure_report_cycle.md).

### Why not render each version in the project

Quarto keeps the results of a render in `_freeze`, and shares them
between profiles. With `freeze: auto`, a version rendered after another
shows the results of the other. The chapters also write files next to
themselves, such as the data files behind the figures.
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
therefore renders each version in a fresh copy of the project, in a
temporary folder, and copies only its output to the folder of the
version. The copy leaves out `_freeze`, `.quarto`, `.git`, `.Rproj.user`
and the output folders. Each version thus computes all of its results.

The folder of a version is replaced as a whole, so that no page left out
since an earlier render stays in it. A folder that holds something else,
or another version, stops the call before anything is rendered. When one
version cannot be rendered, the call stops, and no folder of a version
is changed.

Keep the data and the display rules file inside the project. A path in a
chapter that leads out of the project leads somewhere else from the
copy.

### A group with an internal report and no public one

`leave_out` names, for each version, the folders of the project to leave
out of it, such as the folder that
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
made for a group. The group then has pages in the internal version and
none in the public one. A sidebar that lists the pages by name, rather
than with `auto`, must leave them out too.

### Which groups get each version

[`mesos_df_from_data()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_df_from_data.md)
decides which mesos groups get a report, from their number of
respondents and, given the size of each group, their response rate. With
`versions`, each version has rules of its own:

``` r

groups <- saros.base::mesos_df_from_data(
  data,
  mesos_vars = "f_uni",
  population = list(f_uni = sizes),
  versions = list(
    public = list(
      min_n = 10,
      min_rate = data.frame(n = c(1, 20, 50), rate = c(0.8, 0.5, 0.3))
    ),
    internal = list(min_n = 3)
  )
)
groups$groups

setup <- saros.base::setup_mesos(
  main_directory = "Reports/2025",
  files_to_process = files,
  mesos_df = groups$mesos_df
)

saros.base::render_versions(
  path = "Reports/2025",
  output_dirs = c(
    public = "C:/Users/me/AppData/Local/Saros/2025/public",
    internal = "C:/Users/me/AppData/Local/Saros/2025/internal"
  ),
  leave_out = saros.base::mesos_leave_out(groups, setup, path = "Reports/2025")
)
```

`sizes` is a data frame with the groups in a column `f_uni` and their
sizes in a column `size`, the table that
`saros::makeme(hide_prop_denominator = )` takes. With these rules a
group gets the public version with at least 10 respondents and a
response rate of at least 80% when it has fewer than 20 respondents, 50%
when it has 20 to 49, and 30% when it has 50 or more. It gets the
internal version with at least 3 respondents. A group with respondents
and no size, or with more respondents than its size, stops the call,
which names it.

`groups$groups` has a row for each group and version, with the number of
respondents, the size and the rate, whether the group gets the version
and, if not, why.
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
makes pages for every group that gets at least one version, and
[`mesos_leave_out()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_leave_out.md)
gives
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
the folders of the groups to leave out of each.

### Groups under the units they belong to

A study programme belongs to a campus and an institution, and two
institutions can each have a programme called Nursing.
[`mesos_df_from_data()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_df_from_data.md)
gives each group its parents with `parent_vars` and its title with
`title_vars`, while the mesos variable holds a value that tells the
groups apart, such as a code. The name of a mesos variable in
`mesos_vars` names its folder, so one column can be set up twice, under
two names:

``` r

groups <- saros.base::mesos_df_from_data(
  data,
  mesos_vars = c(
    "institution",
    programme = "programme_code",
    programme_by_subject = "programme_code"
  ),
  title_vars = c(programme = "programme_name", programme_by_subject = "programme_name"),
  parent_vars = list(programme = c("institution", "campus"), programme_by_subject = "subject")
)

setup <- saros.base::setup_mesos(
  main_directory = "Reports/2025",
  files_to_process = files,
  mesos_df = groups$mesos_df
)
```

The pages of a programme are then in
`programme/<institution>/<campus>/<programme>/` and in
`programme_by_subject/<subject>/<programme>/`. The folder of each parent
has an index page that lists what is below it, and the `auto` sidebar of
a website shows the tree. A folder name needs to be unique only among
those of one parent, so Nursing gets the folder `Nursing` at each
institution. Each group must have one title and one parent at each
level, and the call stops on a group with none or more than one, and
names it.

The pages of the institutions, the programmes by subject and the
programmes by institution now lie at different depths, and they share
the source files of the chapters.
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
therefore writes the data paths from the folder of the Quarto project,
which Quarto gives the pages while it renders, and stops when
`main_directory` is in no Quarto project.

With `versions`,
[`mesos_leave_out()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_leave_out.md)
leaves out the folder of a parent whose groups are all left out, in
place of those groups.
[`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
takes the folder of a parent as any other folder: with
`rel_path_base_to_parent_of_user_restricted_folder` set to the folder
`programme` of the site and the folder `HVL` in
`username_folder_matching_df`, the users of `HVL` get all the programmes
of that institution.

### Many groups

Quarto renders one page at a time. A report with several hundred mesos
groups and ten chapters has thousands of pages, and takes many hours
that way.
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
can render several groups at the same time, also for a report with one
version, which can have any name. This is the setup we recommend:

1.  Draft the chapters with this version of saros.base. The resolution
    of `fig-dpi: 800`, which earlier versions wrote for HTML too, made a
    page take more than twice the time. See the help of `format` in
    [`?draft_report`](https://nifu-no.github.io/saros.base/dev/reference/draft_report.md).

2.  Keep the data, the display rules file and all that the chapters read
    inside the project, and write the site to a folder outside OneDrive.

3.  Do not let the sidebar list the pages of all groups, as
    `contents: auto` does. Every page then holds the links to every
    other page, and the last step, which builds the site, takes longer
    for each page the more pages there are. In a report with 2000 pages
    it took 5 seconds for each page in place of 1. List the pages that
    all readers share by name instead.

4.  Estimate the time from a few groups. Nothing is written to the
    folder of the site:

    ``` r

    saros.base::render_versions(
      path = "Reports/2025",
      output_dirs = c(public = "C:/Users/me/AppData/Local/Saros/2025/public"),
      workers = 4,
      sample = 4
    )
    ```

    This also shows faults that all groups share, before hours are spent
    on them. Try another number of `workers`, and compare. Four is a
    good start. Each worker needs about half a gigabyte of memory, and
    on a laptop with eight cores, eight workers were hardly faster than
    four.

5.  Render all of them, with the same call without `sample`. The groups
    of the sample are not rendered again. Set the computer not to go to
    sleep.

6.  When groups have failed, the call stops at the end and names them.
    `_saros_render/render_log.csv` in the project has the time, the
    status and the error of every group. Correct the fault and repeat
    the call: it renders the groups that are missing, and then builds
    the site. A correction in the folder of one group concerns that
    group alone. A change in the data or in the source of a chapter
    concerns all, and all are then rendered again.

At the end, Quarto builds the whole site from the results in one call,
which gives the pages their common navigation, links and search. This
step runs no code of the chapters, and cannot be shared between workers.

An example of the times, on the same laptop, for a chapter with four
figures and two tables, each for the group and for all others:

| Step                                   |              Time |
|:---------------------------------------|------------------:|
| One group with one chapter, on its own |              24 s |
| Four such groups with four workers     |              38 s |
| Building the site at the end           | 3 s for each page |

`_saros_render` holds results from the data of the survey until the site
is complete, when they are deleted. The folder is ignored by git. Delete
it if you give up a run, or after a change that
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
cannot see, such as in a file outside the project or in another R
package.

### Showing the version

The chapters can read the version from `Sys.getenv("QUARTO_PROFILE")`.
To show it in the report, so that a file passed on can be recognised,
give the version a profile file next to `_quarto.yml`. With this
`_quarto-internal.yml`, every page of the internal version has a banner:

``` yaml
website:
  announcement:
    content: "Internal version: not for publication"
    dismissable: false
```

A version without such a file looks like the others.

### Access restrictions

[`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
writes its files into the folder of a version, which
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
replaces. Run
[`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
on the folder again after each render, before it is published.
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
warns when the folder it replaced held such files.

## Zip files of the reports

A project with hundreds of reports is easier to hand over in one file.
[`zip_reports()`](https://nifu-no.github.io/saros.base/dev/reference/zip_reports.md)
makes zip files of the finished reports. Run it on the folders of the
versions, which
[`render_versions()`](https://nifu-no.github.io/saros.base/dev/reference/render_versions.md)
returns, or on the output folder of `quarto render`:

``` r

sites <- saros.base::render_versions(
  path = "Reports/2025",
  output_dirs = c(public = "C:/sites/2025/public", internal = "C:/sites/2025/internal")
)
saros.base::zip_reports(sites, output_dir = "C:/zip/2025", path = "Reports/2025")
```

Each version gets one zip file with all reports, and one for each level,
in each format that the site has. The levels are the folders that
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
made for the mesos variables. For a project with institutions and
programmes, `C:/zip/2025/public` then holds

| File | Contents |
|:---|:---|
| `public_all_html.zip` | The whole site |
| `public_institution_html.zip` | The pages of all institutions, with the figures, styles and data files they use |
| `public_institution_pdf.zip` | The PDF files of all institutions, such as `institution_HVL_1_Results.pdf` |
| `public_programme_html.zip` | The pages of all programmes |
| … |  |

Use `levels`, `all_reports` and `formats` to make some of them only. A
level can also be a folder further down, such as
`levels = "mesos/programme/HVL"` for the programmes of one institution.

Those who receive a zip file with HTML pages must unpack all of it
before they open a page. The pages then work as on the website, except
for the search, which needs a web server.

A zip file has no access restrictions of its own, so give it only to
those who have access to all the reports in it.
[`zip_reports()`](https://nifu-no.github.io/saros.base/dev/reference/zip_reports.md)
stops when `output_dir` lies in a site. Keep it out of other folders
that are published, too.

When the reports are rendered again, run
[`zip_reports()`](https://nifu-no.github.io/saros.base/dev/reference/zip_reports.md)
again. The zip files of the earlier call are replaced, and those of a
level that a version no longer has are deleted.
