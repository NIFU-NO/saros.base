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
  count_existing_folders = FALSE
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

  Boolean. Defaults to FALSE.

## Value

No return value, called for side effects

## Examples

``` r
struct <- create_directory_structure(path = tempdir(), create = FALSE)
#> /tmp/RtmpEsezSh/Administration
#> /tmp/RtmpEsezSh/Administration/Application
#> /tmp/RtmpEsezSh/Administration/Application/Call
#> /tmp/RtmpEsezSh/Administration/Application/Formalities
#> /tmp/RtmpEsezSh/Administration/Application/CVs
#> /tmp/RtmpEsezSh/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpEsezSh/Administration/Application/Application
#> /tmp/RtmpEsezSh/Administration/Application/Pre-analysis
#> /tmp/RtmpEsezSh/Administration/Application/For submission
#> /tmp/RtmpEsezSh/Administration/Budget
#> /tmp/RtmpEsezSh/Administration/Contracts and agreements
#> /tmp/RtmpEsezSh/Administration/Invoices, accounting and receipts
#> /tmp/RtmpEsezSh/Administration/Status reports
#> /tmp/RtmpEsezSh/Administration/Logo and graphical materials
#> /tmp/RtmpEsezSh/Administration/Internal meetings
#> /tmp/RtmpEsezSh/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpEsezSh/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpEsezSh/Administration/Internal meetings/Minutes
#> /tmp/RtmpEsezSh/Materials
#> /tmp/RtmpEsezSh/Materials/Overall planning
#> /tmp/RtmpEsezSh/Materials/Consent form
#> /tmp/RtmpEsezSh/Materials/Ethical-GDPR approval
#> /tmp/RtmpEsezSh/Materials/Survey questionnaires
#> /tmp/RtmpEsezSh/Materials/Interview guides
#> /tmp/RtmpEsezSh/Materials/Interview guides/Staff
#> /tmp/RtmpEsezSh/Materials/Interview guides/Pupils
#> /tmp/RtmpEsezSh/Materials/Interview guides/Parents
#> /tmp/RtmpEsezSh/Materials/Interview guides/Researchers
#> /tmp/RtmpEsezSh/Materials/Interview guides/Leaders
#> /tmp/RtmpEsezSh/Materials/Interview guides/Teachers
#> /tmp/RtmpEsezSh/Materials/Interview guides/Principals
#> /tmp/RtmpEsezSh/Materials/Interview guides/Students
#> /tmp/RtmpEsezSh/Materials/Interview guides/Population
#> /tmp/RtmpEsezSh/Materials/Request of data from
#> /tmp/RtmpEsezSh/Materials/Literature review-design
#> /tmp/RtmpEsezSh/Materials/Intervention materials
#> /tmp/RtmpEsezSh/Materials/Randomizing participants
#> /tmp/RtmpEsezSh/Materials/Chapter overviews
#> /tmp/RtmpEsezSh/Literature
#> /tmp/RtmpEsezSh/Literature/Topic has policy relevance
#> /tmp/RtmpEsezSh/Literature/Pure theory and framework
#> /tmp/RtmpEsezSh/Literature/Similar empirical studies
#> /tmp/RtmpEsezSh/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpEsezSh/Literature/Relevant analytic methodology
#> /tmp/RtmpEsezSh/Literature/Unprocessed (remove from here)
#> /tmp/RtmpEsezSh/Data
#> /tmp/RtmpEsezSh/Data/Population data
#> /tmp/RtmpEsezSh/Data/Population data/Codebook
#> /tmp/RtmpEsezSh/Data/Sampling frame
#> /tmp/RtmpEsezSh/Data/Registry data
#> /tmp/RtmpEsezSh/Data/Collected respondent lists
#> /tmp/RtmpEsezSh/Data/Respondent list for survey system
#> /tmp/RtmpEsezSh/Data/Downloaded response data
#> /tmp/RtmpEsezSh/Data/Downloaded response data/Codebook
#> /tmp/RtmpEsezSh/Data/Qualitative data
#> /tmp/RtmpEsezSh/Data/Qualitative data/Interview recordings
#> /tmp/RtmpEsezSh/Data/Qualitative data/Observational notes
#> /tmp/RtmpEsezSh/Data/Text corpus
#> /tmp/RtmpEsezSh/Data/PDF-reports
#> /tmp/RtmpEsezSh/Data/Prepared data
#> /tmp/RtmpEsezSh/Data/Prepared data/Codebooks
#> /tmp/RtmpEsezSh/Saros_SSN
#> /tmp/RtmpEsezSh/Saros_SSN/Scripts
#> /tmp/RtmpEsezSh/Saros_SSN/Resources
#> /tmp/RtmpEsezSh/Saros_SSN/Draft generations
#> /tmp/RtmpEsezSh/Saros_SSN/Draft generations/main
#> /tmp/RtmpEsezSh/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpEsezSh/Saros_SSN/Drafts in editing
#> /tmp/RtmpEsezSh/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpEsezSh/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpEsezSh/Saros_SSN/Completed drafts
#> /tmp/RtmpEsezSh/Saros_SSN/Completed drafts/main
#> /tmp/RtmpEsezSh/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpEsezSh/Publications
#> /tmp/RtmpEsezSh/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpEsezSh/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpEsezSh/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpEsezSh/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpEsezSh/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpEsezSh/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpEsezSh/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpEsezSh/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpEsezSh/Outreach
#> /tmp/RtmpEsezSh/Outreach/Research conference presentation
#> /tmp/RtmpEsezSh/Outreach/Research conference poster
#> /tmp/RtmpEsezSh/Outreach/Stakeholders and reference group
#> /tmp/RtmpEsezSh/Outreach/Stakeholders' communication channels
#> /tmp/RtmpEsezSh/Outreach/Practitioners and special interest channels
#> /tmp/RtmpEsezSh/Outreach/Public through mass media channels
#> /tmp/RtmpEsezSh/Other
```
