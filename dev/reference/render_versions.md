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
render_versions(path = ".", output_dirs, leave_out = NULL, quiet = TRUE)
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

## Value

The folders of the versions, named by version, invisibly. When a version
cannot be rendered, the call stops, and no folder of a version is
changed.

## What is copied

The whole project, except `.git`, `.Rproj.user`, `.quarto`, `_freeze`,
the output folders that Quarto renders to, and the folders of
`output_dirs` that lie inside the project. A version therefore starts
from the source alone, and computes all of its results.

Files outside the project are read where they are. A path in a chapter
that leads out of the project, such as `../data.rds`, leads somewhere
else from the copy. Keep the data and the display rules file inside the
project.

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
} # }
```
