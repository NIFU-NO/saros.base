# Render the Versions of a Report

Renders a Quarto project once for each version of a report, such as a
public and an internal one, each into a folder of its own. A version is
a Quarto profile: the thresholds of the version come from the profiles
of the display rules file (see
[`read_display_rules()`](https://nifu-no.github.io/saros.base/dev/reference/read_display_rules.md)),
and `_quarto-<version>.yml`, if the project has one, applies to it.

Each version is rendered in a fresh copy of the project, in a temporary
folder, and only its output is copied to its folder. Nothing of one
version can reach another: not the results that Quarto keeps in
`_freeze`, which Quarto shares between profiles, and not the files that
the chapters write next to themselves, such as the data files behind the
figures.

## Usage

``` r
render_versions(
  path = ".",
  output_dirs,
  leave_out = NULL,
  quiet = TRUE,
  workers = NULL,
  sample = NULL
)
```

## Arguments

- path:

  *The Quarto project*

  `scalar<character>` // *default:* `"."` (`optional`)

  The folder with `_quarto.yml`: a website or a book, whose output goes
  to one folder. The folder of each version's output is read from
  `output-dir` under `project` in `_quarto-<version>.yml` and
  `_quarto.yml`, and is `_site` for a website and `_book` for a book
  where neither sets it. A project of another type needs `output-dir`.

- output_dirs:

  *The versions and their folders*

  `vector<character>` // Required

  A folder for each version, named by the version, such as
  `c(public = "C:/sites/public", internal = "C:/sites/internal")`. The
  name is the Quarto profile the version is rendered with. A folder that
  exists is replaced as a whole, so that no page left out since an
  earlier render stays in it. It must then be empty, or hold the same
  version from an earlier call, which marks its folders with a file
  `.saros-version`.

- leave_out:

  *Folders to leave out of a version*

  `named list` // *default:* `NULL` (`optional`)

  For each version named, the folders of the project to leave out of it,
  relative to `path`, such as `list(public = "f_uni/Uni_of_C")`.

- quiet:

  *Hide the output of Quarto*

  `scalar<logical>` // *default:* `TRUE` (`optional`)

  With `workers`, this concerns the last call to Quarto. The output for
  a group that fails is saved to a file, which `render_log.csv` names.

- workers:

  *How many groups to render at the same time*

  `scalar<integer>` // *default:* `NULL` (`optional`)

  With `NULL`, Quarto renders each version in one call, page by page.
  With a number, the groups are rendered one by one or side by side, as
  described in the section "Many groups". Four is a good start.

- sample:

  *Render this many groups only, to estimate the time*

  `scalar<integer>` // *default:* `NULL` (`optional`)

  With a number, only that many groups of each version are rendered, and
  as many of the pages outside the groups. The call then says how long
  all of them can be expected to take with `workers`, and changes no
  folder of a version. The groups are spread over the whole report. Give
  at least as many as `workers`, since a group takes longer when all
  workers are busy. Their results are kept for the full run.

## Value

The folders of the versions, named by version, invisibly. When a version
cannot be rendered, the call stops, and no folder of a version is
changed. With `sample`, the expected time of a full run, as a
[difftime](https://rdrr.io/r/base/difftime.html), invisibly.

## What is copied

The whole project, except `.git`, `.Rproj.user`, `.quarto`, `_freeze`,
the output folders that Quarto renders to, `_saros_render`, the folders
of `output_dirs` that lie inside the project, and the zip files of
[`zip_reports()`](https://nifu-no.github.io/saros.base/dev/reference/zip_reports.md).
A version therefore starts from the source alone, and computes all of
its results.

Files outside the project are read where they are. A path in a chapter
that leads out of the project, such as `../data.rds`, leads somewhere
else from the copy. Keep the data and the display rules file inside the
project.

## Many groups

Quarto renders one page at a time. A mesos report with hundreds of
groups takes many hours that way. With `workers`, that many groups are
rendered at the same time, each worker in a copy of the project of its
own. A group is a folder of pages with no pages further down, such as
the folder that
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
makes for a mesos group. Other pages, such as an index of the groups,
are rendered one by one along with them. A last call to Quarto then
builds the whole site from the results. It runs no code of the pages,
and gives them their common navigation, links and search.

While a group is rendered, its copy of the project lacks the pages of
the other groups, as Quarto reads all pages of a project before it
renders one. Their folders and other files are there. Code in a chapter
that lists the pages of all groups therefore finds its own only: have it
list the folders, or put it in a page outside the groups, which is
rendered in a full copy.

A group that fails does not stop the others. When all are done, the call
stops with the errors, and no folder of a version is changed. The
results of the other groups are kept in the folder `_saros_render` of
the project, so that the same call, after the fault is corrected,
renders only what is missing. The same goes for a call that was
interrupted. Results are used again only when nothing they depend on has
changed: the version, the files of the group, the files of the project
outside the groups, such as the data and the source of the chapters, and
the versions of saros, saros.base, R and Quarto. A change in a file
outside the project, or in another package, is not noticed: delete
`_saros_render` after such a change. The results are deleted when the
site is complete.

`_saros_render/render_log.csv` has a row for each group, with its
version, its number of pages, its status, its time in seconds, and for a
group that failed the error and the file with the output of Quarto. The
status is `rendered`, `kept` for results from an earlier call, or
`failed`. The table is updated as the groups finish, and stays in the
project. git ignores the folder.

Give `sample` first, to see how long the whole will take. Each worker
needs about half a gigabyte of memory. On a laptop with eight cores,
eight workers were hardly faster than four.

Quarto runs the scripts under `pre-render` and `post-render` in
`_quarto.yml` for every call, and so for every group, and at the end for
the whole site. A script that is meant for the whole site can check that
`Sys.getenv("QUARTO_PROJECT_RENDER_ALL")` is `"1"`.

## Showing the version

The chapters can read the version from `Sys.getenv("QUARTO_PROFILE")`.
To show it in the report, so that a file passed on can be recognised,
give the version a profile file next to `_quarto.yml`.
`_quarto-internal.yml` with

    website:
      announcement:
        content: "Internal version: not for publication"
        dismissable: false

puts a banner on every page of the internal version. A version without
such a file looks like the others.

## Access restrictions

[`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
writes its files into the folder of a version, and `render_versions()`
replaces that folder as a whole. Run
[`setup_access_restrictions()`](https://nifu-no.github.io/saros.base/dev/reference/setup_access_restrictions.md)
on the folder again after each render, before it is published.
`render_versions()` warns when the folder it replaced held such files.

## Groups left out

`leave_out` removes folders from the copy of a version before it is
rendered, such as the folder that
[`setup_mesos()`](https://nifu-no.github.io/saros.base/dev/reference/setup_mesos.md)
made for a mesos group that gets an internal report and no public one.
[`mesos_leave_out()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_leave_out.md)
gives these folders for the groups of
[`mesos_df_from_data()`](https://nifu-no.github.io/saros.base/dev/reference/mesos_df_from_data.md).
A sidebar that lists its pages by name, rather than with `auto`, must
leave them out too.

## Examples

``` r
if (FALSE) { # \dontrun{
render_versions(
  path = "Reports/2025",
  output_dirs = c(public = "C:/sites/2025/public", internal = "C:/sites/2025/internal"),
  leave_out = list(public = "f_uni/Uni_of_C")
)

# A report with many groups: first the expected time, then all of it.
render_versions(
  path = "Reports/2025",
  output_dirs = c(public = "C:/sites/2025/public"),
  workers = 4, sample = 4
)
render_versions(
  path = "Reports/2025",
  output_dirs = c(public = "C:/sites/2025/public"),
  workers = 4
)
} # }
```
