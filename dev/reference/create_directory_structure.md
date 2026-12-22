# Create a Pre-defined Directory Hierarchy on Disk

Create a Pre-defined Directory Hierarchy on Disk

## Usage

``` r
create_directory_structure(
  path,
  structure_path = system.file("templates", "_project_structure_en.yaml", package =
    "saros.base"),
  numbering_prefix = c("none", "max_local", "max_global"),
  numbering_inheritance = TRUE,
  word_separator = NULL,
  numbering_parent_child_separator = word_separator,
  numbering_name_separator = " ",
  case = c("asis", "sentence", "title", "lower", "upper", "snake"),
  replacement_list = c(project_initials = "SSN"),
  create = FALSE,
  count_existing_folders = NULL
)
```

## Arguments

- path:

  String, path to where to create the project files

- structure_path:

  String. Path to the YAML file that defines the folder structure.
  Defaults to system.file("templates", "\_project_structure_en.yaml").

- numbering_prefix:

  String. One of c("none", "max_local", "max_global").

- numbering_inheritance:

  Flag. Whether to inherit numbering from parent folder.

- word_separator:

  String. Replace separators between words in folder names. Defaults to
  NULL.

- numbering_parent_child_separator:

  String. Defaults to word_separator. Put between the number of a
  folder's parent and the number of the folder itself, so it is not used
  with `numbering_prefix = "none"` or `numbering_inheritance = FALSE`.

- numbering_name_separator:

  String. Separator between numbering part and name.

- case:

  String. One of c("asis", "sentence", "lower", "upper", "title",
  "snake"). `"sentence"` puts the first letter of a name in upper case
  and the rest in lower case, as
  [`stringr::str_to_sentence()`](https://stringr.tidyverse.org/reference/case.html)
  does; `"title"` does so for each word.

- replacement_list:

  named character vector. Each name in this vector will be replaced with
  its `"{{value}}"` in the structure_path file

- create:

  Flag. Whether to make the folders, and in
  [`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md)
  the R files of `r_files_out_path`. With `FALSE` nothing is written,
  and the path of each folder is listed instead.

- count_existing_folders:

  Removed in saros.base 2.x. It never had an effect: the numbering of
  the folders starts at 1, whatever is in `path`. A call that gives it
  stops, and says so.

## Value

No return value, called for side effects

## Examples

``` r
struct <- create_directory_structure(path = tempdir(), create = FALSE)
#> /tmp/Rtmpdc5q3c/Administration
#> /tmp/Rtmpdc5q3c/Administration/Application
#> /tmp/Rtmpdc5q3c/Administration/Application/Call
#> /tmp/Rtmpdc5q3c/Administration/Application/Formalities
#> /tmp/Rtmpdc5q3c/Administration/Application/CVs
#> /tmp/Rtmpdc5q3c/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmpdc5q3c/Administration/Application/Application
#> /tmp/Rtmpdc5q3c/Administration/Application/Pre-analysis
#> /tmp/Rtmpdc5q3c/Administration/Application/For submission
#> /tmp/Rtmpdc5q3c/Administration/Budget
#> /tmp/Rtmpdc5q3c/Administration/Contracts and agreements
#> /tmp/Rtmpdc5q3c/Administration/Invoices, accounting and receipts
#> /tmp/Rtmpdc5q3c/Administration/Status reports
#> /tmp/Rtmpdc5q3c/Administration/Logo and graphical materials
#> /tmp/Rtmpdc5q3c/Administration/Internal meetings
#> /tmp/Rtmpdc5q3c/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmpdc5q3c/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmpdc5q3c/Administration/Internal meetings/Minutes
#> /tmp/Rtmpdc5q3c/Materials
#> /tmp/Rtmpdc5q3c/Materials/Overall planning
#> /tmp/Rtmpdc5q3c/Materials/Consent form
#> /tmp/Rtmpdc5q3c/Materials/Ethical-GDPR approval
#> /tmp/Rtmpdc5q3c/Materials/Survey questionnaires
#> /tmp/Rtmpdc5q3c/Materials/Interview guides
#> /tmp/Rtmpdc5q3c/Materials/Interview guides/Staff
#> /tmp/Rtmpdc5q3c/Materials/Interview guides/Pupils
#> /tmp/Rtmpdc5q3c/Materials/Interview guides/Parents
#> /tmp/Rtmpdc5q3c/Materials/Interview guides/Researchers
#> /tmp/Rtmpdc5q3c/Materials/Interview guides/Leaders
#> /tmp/Rtmpdc5q3c/Materials/Interview guides/Teachers
#> /tmp/Rtmpdc5q3c/Materials/Interview guides/Principals
#> /tmp/Rtmpdc5q3c/Materials/Interview guides/Students
#> /tmp/Rtmpdc5q3c/Materials/Interview guides/Population
#> /tmp/Rtmpdc5q3c/Materials/Request of data from
#> /tmp/Rtmpdc5q3c/Materials/Literature review-design
#> /tmp/Rtmpdc5q3c/Materials/Intervention materials
#> /tmp/Rtmpdc5q3c/Materials/Randomizing participants
#> /tmp/Rtmpdc5q3c/Materials/Chapter overviews
#> /tmp/Rtmpdc5q3c/Literature
#> /tmp/Rtmpdc5q3c/Literature/Topic has policy relevance
#> /tmp/Rtmpdc5q3c/Literature/Pure theory and framework
#> /tmp/Rtmpdc5q3c/Literature/Similar empirical studies
#> /tmp/Rtmpdc5q3c/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmpdc5q3c/Literature/Relevant analytic methodology
#> /tmp/Rtmpdc5q3c/Literature/Unprocessed (remove from here)
#> /tmp/Rtmpdc5q3c/Data
#> /tmp/Rtmpdc5q3c/Data/Population data
#> /tmp/Rtmpdc5q3c/Data/Population data/Codebook
#> /tmp/Rtmpdc5q3c/Data/Sampling frame
#> /tmp/Rtmpdc5q3c/Data/Registry data
#> /tmp/Rtmpdc5q3c/Data/Collected respondent lists
#> /tmp/Rtmpdc5q3c/Data/Respondent list for survey system
#> /tmp/Rtmpdc5q3c/Data/Downloaded response data
#> /tmp/Rtmpdc5q3c/Data/Downloaded response data/Codebook
#> /tmp/Rtmpdc5q3c/Data/Qualitative data
#> /tmp/Rtmpdc5q3c/Data/Qualitative data/Interview recordings
#> /tmp/Rtmpdc5q3c/Data/Qualitative data/Observational notes
#> /tmp/Rtmpdc5q3c/Data/Text corpus
#> /tmp/Rtmpdc5q3c/Data/PDF-reports
#> /tmp/Rtmpdc5q3c/Data/Prepared data
#> /tmp/Rtmpdc5q3c/Data/Prepared data/Codebooks
#> /tmp/Rtmpdc5q3c/Saros_SSN
#> /tmp/Rtmpdc5q3c/Saros_SSN/Scripts
#> /tmp/Rtmpdc5q3c/Saros_SSN/Resources
#> /tmp/Rtmpdc5q3c/Saros_SSN/Draft generations
#> /tmp/Rtmpdc5q3c/Saros_SSN/Draft generations/main
#> /tmp/Rtmpdc5q3c/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmpdc5q3c/Saros_SSN/Drafts in editing
#> /tmp/Rtmpdc5q3c/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmpdc5q3c/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmpdc5q3c/Saros_SSN/Completed drafts
#> /tmp/Rtmpdc5q3c/Saros_SSN/Completed drafts/main
#> /tmp/Rtmpdc5q3c/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmpdc5q3c/Publications
#> /tmp/Rtmpdc5q3c/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmpdc5q3c/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmpdc5q3c/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmpdc5q3c/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmpdc5q3c/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmpdc5q3c/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmpdc5q3c/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmpdc5q3c/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmpdc5q3c/Outreach
#> /tmp/Rtmpdc5q3c/Outreach/Research conference presentation
#> /tmp/Rtmpdc5q3c/Outreach/Research conference poster
#> /tmp/Rtmpdc5q3c/Outreach/Stakeholders and reference group
#> /tmp/Rtmpdc5q3c/Outreach/Stakeholders' communication channels
#> /tmp/Rtmpdc5q3c/Outreach/Practitioners and special interest channels
#> /tmp/Rtmpdc5q3c/Outreach/Public through mass media channels
#> /tmp/Rtmpdc5q3c/Other
```
