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
#> /tmp/Rtmpf3ahVc/Administration
#> /tmp/Rtmpf3ahVc/Administration/Application
#> /tmp/Rtmpf3ahVc/Administration/Application/Call
#> /tmp/Rtmpf3ahVc/Administration/Application/Formalities
#> /tmp/Rtmpf3ahVc/Administration/Application/CVs
#> /tmp/Rtmpf3ahVc/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmpf3ahVc/Administration/Application/Application
#> /tmp/Rtmpf3ahVc/Administration/Application/Pre-analysis
#> /tmp/Rtmpf3ahVc/Administration/Application/For submission
#> /tmp/Rtmpf3ahVc/Administration/Budget
#> /tmp/Rtmpf3ahVc/Administration/Contracts and agreements
#> /tmp/Rtmpf3ahVc/Administration/Invoices, accounting and receipts
#> /tmp/Rtmpf3ahVc/Administration/Status reports
#> /tmp/Rtmpf3ahVc/Administration/Logo and graphical materials
#> /tmp/Rtmpf3ahVc/Administration/Internal meetings
#> /tmp/Rtmpf3ahVc/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmpf3ahVc/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmpf3ahVc/Administration/Internal meetings/Minutes
#> /tmp/Rtmpf3ahVc/Materials
#> /tmp/Rtmpf3ahVc/Materials/Overall planning
#> /tmp/Rtmpf3ahVc/Materials/Consent form
#> /tmp/Rtmpf3ahVc/Materials/Ethical-GDPR approval
#> /tmp/Rtmpf3ahVc/Materials/Survey questionnaires
#> /tmp/Rtmpf3ahVc/Materials/Interview guides
#> /tmp/Rtmpf3ahVc/Materials/Interview guides/Staff
#> /tmp/Rtmpf3ahVc/Materials/Interview guides/Pupils
#> /tmp/Rtmpf3ahVc/Materials/Interview guides/Parents
#> /tmp/Rtmpf3ahVc/Materials/Interview guides/Researchers
#> /tmp/Rtmpf3ahVc/Materials/Interview guides/Leaders
#> /tmp/Rtmpf3ahVc/Materials/Interview guides/Teachers
#> /tmp/Rtmpf3ahVc/Materials/Interview guides/Principals
#> /tmp/Rtmpf3ahVc/Materials/Interview guides/Students
#> /tmp/Rtmpf3ahVc/Materials/Interview guides/Population
#> /tmp/Rtmpf3ahVc/Materials/Request of data from
#> /tmp/Rtmpf3ahVc/Materials/Literature review-design
#> /tmp/Rtmpf3ahVc/Materials/Intervention materials
#> /tmp/Rtmpf3ahVc/Materials/Randomizing participants
#> /tmp/Rtmpf3ahVc/Materials/Chapter overviews
#> /tmp/Rtmpf3ahVc/Literature
#> /tmp/Rtmpf3ahVc/Literature/Topic has policy relevance
#> /tmp/Rtmpf3ahVc/Literature/Pure theory and framework
#> /tmp/Rtmpf3ahVc/Literature/Similar empirical studies
#> /tmp/Rtmpf3ahVc/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmpf3ahVc/Literature/Relevant analytic methodology
#> /tmp/Rtmpf3ahVc/Literature/Unprocessed (remove from here)
#> /tmp/Rtmpf3ahVc/Data
#> /tmp/Rtmpf3ahVc/Data/Population data
#> /tmp/Rtmpf3ahVc/Data/Population data/Codebook
#> /tmp/Rtmpf3ahVc/Data/Sampling frame
#> /tmp/Rtmpf3ahVc/Data/Registry data
#> /tmp/Rtmpf3ahVc/Data/Collected respondent lists
#> /tmp/Rtmpf3ahVc/Data/Respondent list for survey system
#> /tmp/Rtmpf3ahVc/Data/Downloaded response data
#> /tmp/Rtmpf3ahVc/Data/Downloaded response data/Codebook
#> /tmp/Rtmpf3ahVc/Data/Qualitative data
#> /tmp/Rtmpf3ahVc/Data/Qualitative data/Interview recordings
#> /tmp/Rtmpf3ahVc/Data/Qualitative data/Observational notes
#> /tmp/Rtmpf3ahVc/Data/Text corpus
#> /tmp/Rtmpf3ahVc/Data/PDF-reports
#> /tmp/Rtmpf3ahVc/Data/Prepared data
#> /tmp/Rtmpf3ahVc/Data/Prepared data/Codebooks
#> /tmp/Rtmpf3ahVc/Saros_SSN
#> /tmp/Rtmpf3ahVc/Saros_SSN/Scripts
#> /tmp/Rtmpf3ahVc/Saros_SSN/Resources
#> /tmp/Rtmpf3ahVc/Saros_SSN/Draft generations
#> /tmp/Rtmpf3ahVc/Saros_SSN/Draft generations/main
#> /tmp/Rtmpf3ahVc/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmpf3ahVc/Saros_SSN/Drafts in editing
#> /tmp/Rtmpf3ahVc/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmpf3ahVc/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmpf3ahVc/Saros_SSN/Completed drafts
#> /tmp/Rtmpf3ahVc/Saros_SSN/Completed drafts/main
#> /tmp/Rtmpf3ahVc/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmpf3ahVc/Publications
#> /tmp/Rtmpf3ahVc/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmpf3ahVc/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmpf3ahVc/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmpf3ahVc/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmpf3ahVc/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmpf3ahVc/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmpf3ahVc/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmpf3ahVc/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmpf3ahVc/Outreach
#> /tmp/Rtmpf3ahVc/Outreach/Research conference presentation
#> /tmp/Rtmpf3ahVc/Outreach/Research conference poster
#> /tmp/Rtmpf3ahVc/Outreach/Stakeholders and reference group
#> /tmp/Rtmpf3ahVc/Outreach/Stakeholders' communication channels
#> /tmp/Rtmpf3ahVc/Outreach/Practitioners and special interest channels
#> /tmp/Rtmpf3ahVc/Outreach/Public through mass media channels
#> /tmp/Rtmpf3ahVc/Other
```
