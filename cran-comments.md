## Release summary

This is a minor release (1.3.0). It is mainly a bug-fix release, with a few
new features. The full list is in `NEWS.md`.

### Bug fixes
- The five default chunk template sets wrote report code that in several cases
  could not be run: unqualified calls to functions from suggested packages,
  variables that were never assigned, and Quarto divs that were closed but
  never opened.
- `setup_mesos()` and `setup_mesos_structure()` no longer overwrite authored
  chapter files, write include paths that do not resolve, or pair a group with
  another group's abbreviation.
- Arguments that were accepted but had no effect now work as documented, among
  them `draft_report(title = , format = , log_file = ,
  require_common_categories = )`.
- `draft_report()` now writes identical files for identical input. Heading
  anchors no longer contain random digits.
- `delete_freeze()` is now exported. It was documented but missing from
  `NAMESPACE`.
- Suggested packages are now used conditionally, and `tibble` moved from
  `Suggests` to `Imports`.

### New features
- `aggregate_metadata_yml()` reads the `_metadata.yml` files the package
  writes.
- `draft_report()` gains the arguments `qmd_engine`, `glue_heading_for_group`
  and `chapter_setup_parameters`.
- A fifth default chunk template set, for reports without a mesos structure.

### Documentation
- The documented defaults of 24 arguments were corrected to match the function
  signatures. No default changed.

## Test environments
* local: Windows 11, R 4.6.1
* GitHub Actions:
  - windows-latest (R-release)
  - macOS-latest (R-release)
  - ubuntu-latest (R-devel, R-release, R-oldrel-1)

## R CMD check results

`R CMD check --as-cran` on the local machine gives one NOTE that concerns the
package:

    * checking CRAN incoming feasibility ... NOTE
    Change to non-FOSS package license.
    New license:
      file LICENSE
    Old license:
      MIT + file LICENSE

The licence terms are in the `LICENSE` file.

The local machine has neither LaTeX nor pandoc, so the PDF manual was not
built there, and `README.md` and `NEWS.md` were not checked.

The GitHub Actions checks pass on all five platforms.

## Reverse dependencies

There are no reverse dependencies on CRAN.
