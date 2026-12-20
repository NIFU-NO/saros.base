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
#> /tmp/RtmpGEMUdv/Administration
#> /tmp/RtmpGEMUdv/Administration/Application
#> /tmp/RtmpGEMUdv/Administration/Application/Call
#> /tmp/RtmpGEMUdv/Administration/Application/Formalities
#> /tmp/RtmpGEMUdv/Administration/Application/CVs
#> /tmp/RtmpGEMUdv/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpGEMUdv/Administration/Application/Application
#> /tmp/RtmpGEMUdv/Administration/Application/Pre-analysis
#> /tmp/RtmpGEMUdv/Administration/Application/For submission
#> /tmp/RtmpGEMUdv/Administration/Budget
#> /tmp/RtmpGEMUdv/Administration/Contracts and agreements
#> /tmp/RtmpGEMUdv/Administration/Invoices, accounting and receipts
#> /tmp/RtmpGEMUdv/Administration/Status reports
#> /tmp/RtmpGEMUdv/Administration/Logo and graphical materials
#> /tmp/RtmpGEMUdv/Administration/Internal meetings
#> /tmp/RtmpGEMUdv/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpGEMUdv/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpGEMUdv/Administration/Internal meetings/Minutes
#> /tmp/RtmpGEMUdv/Materials
#> /tmp/RtmpGEMUdv/Materials/Overall planning
#> /tmp/RtmpGEMUdv/Materials/Consent form
#> /tmp/RtmpGEMUdv/Materials/Ethical-GDPR approval
#> /tmp/RtmpGEMUdv/Materials/Survey questionnaires
#> /tmp/RtmpGEMUdv/Materials/Interview guides
#> /tmp/RtmpGEMUdv/Materials/Interview guides/Staff
#> /tmp/RtmpGEMUdv/Materials/Interview guides/Pupils
#> /tmp/RtmpGEMUdv/Materials/Interview guides/Parents
#> /tmp/RtmpGEMUdv/Materials/Interview guides/Researchers
#> /tmp/RtmpGEMUdv/Materials/Interview guides/Leaders
#> /tmp/RtmpGEMUdv/Materials/Interview guides/Teachers
#> /tmp/RtmpGEMUdv/Materials/Interview guides/Principals
#> /tmp/RtmpGEMUdv/Materials/Interview guides/Students
#> /tmp/RtmpGEMUdv/Materials/Interview guides/Population
#> /tmp/RtmpGEMUdv/Materials/Request of data from
#> /tmp/RtmpGEMUdv/Materials/Literature review-design
#> /tmp/RtmpGEMUdv/Materials/Intervention materials
#> /tmp/RtmpGEMUdv/Materials/Randomizing participants
#> /tmp/RtmpGEMUdv/Materials/Chapter overviews
#> /tmp/RtmpGEMUdv/Literature
#> /tmp/RtmpGEMUdv/Literature/Topic has policy relevance
#> /tmp/RtmpGEMUdv/Literature/Pure theory and framework
#> /tmp/RtmpGEMUdv/Literature/Similar empirical studies
#> /tmp/RtmpGEMUdv/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpGEMUdv/Literature/Relevant analytic methodology
#> /tmp/RtmpGEMUdv/Literature/Unprocessed (remove from here)
#> /tmp/RtmpGEMUdv/Data
#> /tmp/RtmpGEMUdv/Data/Population data
#> /tmp/RtmpGEMUdv/Data/Population data/Codebook
#> /tmp/RtmpGEMUdv/Data/Sampling frame
#> /tmp/RtmpGEMUdv/Data/Registry data
#> /tmp/RtmpGEMUdv/Data/Collected respondent lists
#> /tmp/RtmpGEMUdv/Data/Respondent list for survey system
#> /tmp/RtmpGEMUdv/Data/Downloaded response data
#> /tmp/RtmpGEMUdv/Data/Downloaded response data/Codebook
#> /tmp/RtmpGEMUdv/Data/Qualitative data
#> /tmp/RtmpGEMUdv/Data/Qualitative data/Interview recordings
#> /tmp/RtmpGEMUdv/Data/Qualitative data/Observational notes
#> /tmp/RtmpGEMUdv/Data/Text corpus
#> /tmp/RtmpGEMUdv/Data/PDF-reports
#> /tmp/RtmpGEMUdv/Data/Prepared data
#> /tmp/RtmpGEMUdv/Data/Prepared data/Codebooks
#> /tmp/RtmpGEMUdv/Saros_SSN
#> /tmp/RtmpGEMUdv/Saros_SSN/Scripts
#> /tmp/RtmpGEMUdv/Saros_SSN/Resources
#> /tmp/RtmpGEMUdv/Saros_SSN/Draft generations
#> /tmp/RtmpGEMUdv/Saros_SSN/Draft generations/main
#> /tmp/RtmpGEMUdv/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpGEMUdv/Saros_SSN/Drafts in editing
#> /tmp/RtmpGEMUdv/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpGEMUdv/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpGEMUdv/Saros_SSN/Completed drafts
#> /tmp/RtmpGEMUdv/Saros_SSN/Completed drafts/main
#> /tmp/RtmpGEMUdv/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpGEMUdv/Publications
#> /tmp/RtmpGEMUdv/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpGEMUdv/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpGEMUdv/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpGEMUdv/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpGEMUdv/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpGEMUdv/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpGEMUdv/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpGEMUdv/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpGEMUdv/Outreach
#> /tmp/RtmpGEMUdv/Outreach/Research conference presentation
#> /tmp/RtmpGEMUdv/Outreach/Research conference poster
#> /tmp/RtmpGEMUdv/Outreach/Stakeholders and reference group
#> /tmp/RtmpGEMUdv/Outreach/Stakeholders' communication channels
#> /tmp/RtmpGEMUdv/Outreach/Practitioners and special interest channels
#> /tmp/RtmpGEMUdv/Outreach/Public through mass media channels
#> /tmp/RtmpGEMUdv/Other
```
