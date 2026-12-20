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

  String. Defaults to word_separator.

- numbering_name_separator:

  String. Separator between numbering part and name.

- case:

  String. One of c("asis", "sentence", "lower", "upper", "title",
  "snake").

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
#> /tmp/RtmpTTWsHs/Administration
#> /tmp/RtmpTTWsHs/Administration/Application
#> /tmp/RtmpTTWsHs/Administration/Application/Call
#> /tmp/RtmpTTWsHs/Administration/Application/Formalities
#> /tmp/RtmpTTWsHs/Administration/Application/CVs
#> /tmp/RtmpTTWsHs/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpTTWsHs/Administration/Application/Application
#> /tmp/RtmpTTWsHs/Administration/Application/Pre-analysis
#> /tmp/RtmpTTWsHs/Administration/Application/For submission
#> /tmp/RtmpTTWsHs/Administration/Budget
#> /tmp/RtmpTTWsHs/Administration/Contracts and agreements
#> /tmp/RtmpTTWsHs/Administration/Invoices, accounting and receipts
#> /tmp/RtmpTTWsHs/Administration/Status reports
#> /tmp/RtmpTTWsHs/Administration/Logo and graphical materials
#> /tmp/RtmpTTWsHs/Administration/Internal meetings
#> /tmp/RtmpTTWsHs/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpTTWsHs/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpTTWsHs/Administration/Internal meetings/Minutes
#> /tmp/RtmpTTWsHs/Materials
#> /tmp/RtmpTTWsHs/Materials/Overall planning
#> /tmp/RtmpTTWsHs/Materials/Consent form
#> /tmp/RtmpTTWsHs/Materials/Ethical-GDPR approval
#> /tmp/RtmpTTWsHs/Materials/Survey questionnaires
#> /tmp/RtmpTTWsHs/Materials/Interview guides
#> /tmp/RtmpTTWsHs/Materials/Interview guides/Staff
#> /tmp/RtmpTTWsHs/Materials/Interview guides/Pupils
#> /tmp/RtmpTTWsHs/Materials/Interview guides/Parents
#> /tmp/RtmpTTWsHs/Materials/Interview guides/Researchers
#> /tmp/RtmpTTWsHs/Materials/Interview guides/Leaders
#> /tmp/RtmpTTWsHs/Materials/Interview guides/Teachers
#> /tmp/RtmpTTWsHs/Materials/Interview guides/Principals
#> /tmp/RtmpTTWsHs/Materials/Interview guides/Students
#> /tmp/RtmpTTWsHs/Materials/Interview guides/Population
#> /tmp/RtmpTTWsHs/Materials/Request of data from
#> /tmp/RtmpTTWsHs/Materials/Literature review-design
#> /tmp/RtmpTTWsHs/Materials/Intervention materials
#> /tmp/RtmpTTWsHs/Materials/Randomizing participants
#> /tmp/RtmpTTWsHs/Materials/Chapter overviews
#> /tmp/RtmpTTWsHs/Literature
#> /tmp/RtmpTTWsHs/Literature/Topic has policy relevance
#> /tmp/RtmpTTWsHs/Literature/Pure theory and framework
#> /tmp/RtmpTTWsHs/Literature/Similar empirical studies
#> /tmp/RtmpTTWsHs/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpTTWsHs/Literature/Relevant analytic methodology
#> /tmp/RtmpTTWsHs/Literature/Unprocessed (remove from here)
#> /tmp/RtmpTTWsHs/Data
#> /tmp/RtmpTTWsHs/Data/Population data
#> /tmp/RtmpTTWsHs/Data/Population data/Codebook
#> /tmp/RtmpTTWsHs/Data/Sampling frame
#> /tmp/RtmpTTWsHs/Data/Registry data
#> /tmp/RtmpTTWsHs/Data/Collected respondent lists
#> /tmp/RtmpTTWsHs/Data/Respondent list for survey system
#> /tmp/RtmpTTWsHs/Data/Downloaded response data
#> /tmp/RtmpTTWsHs/Data/Downloaded response data/Codebook
#> /tmp/RtmpTTWsHs/Data/Qualitative data
#> /tmp/RtmpTTWsHs/Data/Qualitative data/Interview recordings
#> /tmp/RtmpTTWsHs/Data/Qualitative data/Observational notes
#> /tmp/RtmpTTWsHs/Data/Text corpus
#> /tmp/RtmpTTWsHs/Data/PDF-reports
#> /tmp/RtmpTTWsHs/Data/Prepared data
#> /tmp/RtmpTTWsHs/Data/Prepared data/Codebooks
#> /tmp/RtmpTTWsHs/Saros_SSN
#> /tmp/RtmpTTWsHs/Saros_SSN/Scripts
#> /tmp/RtmpTTWsHs/Saros_SSN/Resources
#> /tmp/RtmpTTWsHs/Saros_SSN/Draft generations
#> /tmp/RtmpTTWsHs/Saros_SSN/Draft generations/main
#> /tmp/RtmpTTWsHs/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpTTWsHs/Saros_SSN/Drafts in editing
#> /tmp/RtmpTTWsHs/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpTTWsHs/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpTTWsHs/Saros_SSN/Completed drafts
#> /tmp/RtmpTTWsHs/Saros_SSN/Completed drafts/main
#> /tmp/RtmpTTWsHs/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpTTWsHs/Publications
#> /tmp/RtmpTTWsHs/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpTTWsHs/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpTTWsHs/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpTTWsHs/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpTTWsHs/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpTTWsHs/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpTTWsHs/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpTTWsHs/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpTTWsHs/Outreach
#> /tmp/RtmpTTWsHs/Outreach/Research conference presentation
#> /tmp/RtmpTTWsHs/Outreach/Research conference poster
#> /tmp/RtmpTTWsHs/Outreach/Stakeholders and reference group
#> /tmp/RtmpTTWsHs/Outreach/Stakeholders' communication channels
#> /tmp/RtmpTTWsHs/Outreach/Practitioners and special interest channels
#> /tmp/RtmpTTWsHs/Outreach/Public through mass media channels
#> /tmp/RtmpTTWsHs/Other
```
