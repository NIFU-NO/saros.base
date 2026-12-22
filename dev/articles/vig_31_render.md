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
