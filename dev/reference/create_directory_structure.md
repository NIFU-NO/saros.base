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
#> /tmp/RtmpL4IIpI/Administration
#> /tmp/RtmpL4IIpI/Administration/Application
#> /tmp/RtmpL4IIpI/Administration/Application/Call
#> /tmp/RtmpL4IIpI/Administration/Application/Formalities
#> /tmp/RtmpL4IIpI/Administration/Application/CVs
#> /tmp/RtmpL4IIpI/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpL4IIpI/Administration/Application/Application
#> /tmp/RtmpL4IIpI/Administration/Application/Pre-analysis
#> /tmp/RtmpL4IIpI/Administration/Application/For submission
#> /tmp/RtmpL4IIpI/Administration/Budget
#> /tmp/RtmpL4IIpI/Administration/Contracts and agreements
#> /tmp/RtmpL4IIpI/Administration/Invoices, accounting and receipts
#> /tmp/RtmpL4IIpI/Administration/Status reports
#> /tmp/RtmpL4IIpI/Administration/Logo and graphical materials
#> /tmp/RtmpL4IIpI/Administration/Internal meetings
#> /tmp/RtmpL4IIpI/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpL4IIpI/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpL4IIpI/Administration/Internal meetings/Minutes
#> /tmp/RtmpL4IIpI/Materials
#> /tmp/RtmpL4IIpI/Materials/Overall planning
#> /tmp/RtmpL4IIpI/Materials/Consent form
#> /tmp/RtmpL4IIpI/Materials/Ethical-GDPR approval
#> /tmp/RtmpL4IIpI/Materials/Survey questionnaires
#> /tmp/RtmpL4IIpI/Materials/Interview guides
#> /tmp/RtmpL4IIpI/Materials/Interview guides/Staff
#> /tmp/RtmpL4IIpI/Materials/Interview guides/Pupils
#> /tmp/RtmpL4IIpI/Materials/Interview guides/Parents
#> /tmp/RtmpL4IIpI/Materials/Interview guides/Researchers
#> /tmp/RtmpL4IIpI/Materials/Interview guides/Leaders
#> /tmp/RtmpL4IIpI/Materials/Interview guides/Teachers
#> /tmp/RtmpL4IIpI/Materials/Interview guides/Principals
#> /tmp/RtmpL4IIpI/Materials/Interview guides/Students
#> /tmp/RtmpL4IIpI/Materials/Interview guides/Population
#> /tmp/RtmpL4IIpI/Materials/Request of data from
#> /tmp/RtmpL4IIpI/Materials/Literature review-design
#> /tmp/RtmpL4IIpI/Materials/Intervention materials
#> /tmp/RtmpL4IIpI/Materials/Randomizing participants
#> /tmp/RtmpL4IIpI/Materials/Chapter overviews
#> /tmp/RtmpL4IIpI/Literature
#> /tmp/RtmpL4IIpI/Literature/Topic has policy relevance
#> /tmp/RtmpL4IIpI/Literature/Pure theory and framework
#> /tmp/RtmpL4IIpI/Literature/Similar empirical studies
#> /tmp/RtmpL4IIpI/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpL4IIpI/Literature/Relevant analytic methodology
#> /tmp/RtmpL4IIpI/Literature/Unprocessed (remove from here)
#> /tmp/RtmpL4IIpI/Data
#> /tmp/RtmpL4IIpI/Data/Population data
#> /tmp/RtmpL4IIpI/Data/Population data/Codebook
#> /tmp/RtmpL4IIpI/Data/Sampling frame
#> /tmp/RtmpL4IIpI/Data/Registry data
#> /tmp/RtmpL4IIpI/Data/Collected respondent lists
#> /tmp/RtmpL4IIpI/Data/Respondent list for survey system
#> /tmp/RtmpL4IIpI/Data/Downloaded response data
#> /tmp/RtmpL4IIpI/Data/Downloaded response data/Codebook
#> /tmp/RtmpL4IIpI/Data/Qualitative data
#> /tmp/RtmpL4IIpI/Data/Qualitative data/Interview recordings
#> /tmp/RtmpL4IIpI/Data/Qualitative data/Observational notes
#> /tmp/RtmpL4IIpI/Data/Text corpus
#> /tmp/RtmpL4IIpI/Data/PDF-reports
#> /tmp/RtmpL4IIpI/Data/Prepared data
#> /tmp/RtmpL4IIpI/Data/Prepared data/Codebooks
#> /tmp/RtmpL4IIpI/Saros_SSN
#> /tmp/RtmpL4IIpI/Saros_SSN/Scripts
#> /tmp/RtmpL4IIpI/Saros_SSN/Resources
#> /tmp/RtmpL4IIpI/Saros_SSN/Draft generations
#> /tmp/RtmpL4IIpI/Saros_SSN/Draft generations/main
#> /tmp/RtmpL4IIpI/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpL4IIpI/Saros_SSN/Drafts in editing
#> /tmp/RtmpL4IIpI/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpL4IIpI/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpL4IIpI/Saros_SSN/Completed drafts
#> /tmp/RtmpL4IIpI/Saros_SSN/Completed drafts/main
#> /tmp/RtmpL4IIpI/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpL4IIpI/Publications
#> /tmp/RtmpL4IIpI/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpL4IIpI/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpL4IIpI/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpL4IIpI/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpL4IIpI/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpL4IIpI/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpL4IIpI/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpL4IIpI/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpL4IIpI/Outreach
#> /tmp/RtmpL4IIpI/Outreach/Research conference presentation
#> /tmp/RtmpL4IIpI/Outreach/Research conference poster
#> /tmp/RtmpL4IIpI/Outreach/Stakeholders and reference group
#> /tmp/RtmpL4IIpI/Outreach/Stakeholders' communication channels
#> /tmp/RtmpL4IIpI/Outreach/Practitioners and special interest channels
#> /tmp/RtmpL4IIpI/Outreach/Public through mass media channels
#> /tmp/RtmpL4IIpI/Other
```
