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
#> /tmp/RtmpUntTV0/Administration
#> /tmp/RtmpUntTV0/Administration/Application
#> /tmp/RtmpUntTV0/Administration/Application/Call
#> /tmp/RtmpUntTV0/Administration/Application/Formalities
#> /tmp/RtmpUntTV0/Administration/Application/CVs
#> /tmp/RtmpUntTV0/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpUntTV0/Administration/Application/Application
#> /tmp/RtmpUntTV0/Administration/Application/Pre-analysis
#> /tmp/RtmpUntTV0/Administration/Application/For submission
#> /tmp/RtmpUntTV0/Administration/Budget
#> /tmp/RtmpUntTV0/Administration/Contracts and agreements
#> /tmp/RtmpUntTV0/Administration/Invoices, accounting and receipts
#> /tmp/RtmpUntTV0/Administration/Status reports
#> /tmp/RtmpUntTV0/Administration/Logo and graphical materials
#> /tmp/RtmpUntTV0/Administration/Internal meetings
#> /tmp/RtmpUntTV0/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpUntTV0/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpUntTV0/Administration/Internal meetings/Minutes
#> /tmp/RtmpUntTV0/Materials
#> /tmp/RtmpUntTV0/Materials/Overall planning
#> /tmp/RtmpUntTV0/Materials/Consent form
#> /tmp/RtmpUntTV0/Materials/Ethical-GDPR approval
#> /tmp/RtmpUntTV0/Materials/Survey questionnaires
#> /tmp/RtmpUntTV0/Materials/Interview guides
#> /tmp/RtmpUntTV0/Materials/Interview guides/Staff
#> /tmp/RtmpUntTV0/Materials/Interview guides/Pupils
#> /tmp/RtmpUntTV0/Materials/Interview guides/Parents
#> /tmp/RtmpUntTV0/Materials/Interview guides/Researchers
#> /tmp/RtmpUntTV0/Materials/Interview guides/Leaders
#> /tmp/RtmpUntTV0/Materials/Interview guides/Teachers
#> /tmp/RtmpUntTV0/Materials/Interview guides/Principals
#> /tmp/RtmpUntTV0/Materials/Interview guides/Students
#> /tmp/RtmpUntTV0/Materials/Interview guides/Population
#> /tmp/RtmpUntTV0/Materials/Request of data from
#> /tmp/RtmpUntTV0/Materials/Literature review-design
#> /tmp/RtmpUntTV0/Materials/Intervention materials
#> /tmp/RtmpUntTV0/Materials/Randomizing participants
#> /tmp/RtmpUntTV0/Materials/Chapter overviews
#> /tmp/RtmpUntTV0/Literature
#> /tmp/RtmpUntTV0/Literature/Topic has policy relevance
#> /tmp/RtmpUntTV0/Literature/Pure theory and framework
#> /tmp/RtmpUntTV0/Literature/Similar empirical studies
#> /tmp/RtmpUntTV0/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpUntTV0/Literature/Relevant analytic methodology
#> /tmp/RtmpUntTV0/Literature/Unprocessed (remove from here)
#> /tmp/RtmpUntTV0/Data
#> /tmp/RtmpUntTV0/Data/Population data
#> /tmp/RtmpUntTV0/Data/Population data/Codebook
#> /tmp/RtmpUntTV0/Data/Sampling frame
#> /tmp/RtmpUntTV0/Data/Registry data
#> /tmp/RtmpUntTV0/Data/Collected respondent lists
#> /tmp/RtmpUntTV0/Data/Respondent list for survey system
#> /tmp/RtmpUntTV0/Data/Downloaded response data
#> /tmp/RtmpUntTV0/Data/Downloaded response data/Codebook
#> /tmp/RtmpUntTV0/Data/Qualitative data
#> /tmp/RtmpUntTV0/Data/Qualitative data/Interview recordings
#> /tmp/RtmpUntTV0/Data/Qualitative data/Observational notes
#> /tmp/RtmpUntTV0/Data/Text corpus
#> /tmp/RtmpUntTV0/Data/PDF-reports
#> /tmp/RtmpUntTV0/Data/Prepared data
#> /tmp/RtmpUntTV0/Data/Prepared data/Codebooks
#> /tmp/RtmpUntTV0/Saros_SSN
#> /tmp/RtmpUntTV0/Saros_SSN/Scripts
#> /tmp/RtmpUntTV0/Saros_SSN/Resources
#> /tmp/RtmpUntTV0/Saros_SSN/Draft generations
#> /tmp/RtmpUntTV0/Saros_SSN/Draft generations/main
#> /tmp/RtmpUntTV0/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpUntTV0/Saros_SSN/Drafts in editing
#> /tmp/RtmpUntTV0/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpUntTV0/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpUntTV0/Saros_SSN/Completed drafts
#> /tmp/RtmpUntTV0/Saros_SSN/Completed drafts/main
#> /tmp/RtmpUntTV0/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpUntTV0/Publications
#> /tmp/RtmpUntTV0/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpUntTV0/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpUntTV0/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpUntTV0/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpUntTV0/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpUntTV0/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpUntTV0/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpUntTV0/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpUntTV0/Outreach
#> /tmp/RtmpUntTV0/Outreach/Research conference presentation
#> /tmp/RtmpUntTV0/Outreach/Research conference poster
#> /tmp/RtmpUntTV0/Outreach/Stakeholders and reference group
#> /tmp/RtmpUntTV0/Outreach/Stakeholders' communication channels
#> /tmp/RtmpUntTV0/Outreach/Practitioners and special interest channels
#> /tmp/RtmpUntTV0/Outreach/Public through mass media channels
#> /tmp/RtmpUntTV0/Other
```
