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
#> /tmp/RtmpOmiKpV/Administration
#> /tmp/RtmpOmiKpV/Administration/Application
#> /tmp/RtmpOmiKpV/Administration/Application/Call
#> /tmp/RtmpOmiKpV/Administration/Application/Formalities
#> /tmp/RtmpOmiKpV/Administration/Application/CVs
#> /tmp/RtmpOmiKpV/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpOmiKpV/Administration/Application/Application
#> /tmp/RtmpOmiKpV/Administration/Application/Pre-analysis
#> /tmp/RtmpOmiKpV/Administration/Application/For submission
#> /tmp/RtmpOmiKpV/Administration/Budget
#> /tmp/RtmpOmiKpV/Administration/Contracts and agreements
#> /tmp/RtmpOmiKpV/Administration/Invoices, accounting and receipts
#> /tmp/RtmpOmiKpV/Administration/Status reports
#> /tmp/RtmpOmiKpV/Administration/Logo and graphical materials
#> /tmp/RtmpOmiKpV/Administration/Internal meetings
#> /tmp/RtmpOmiKpV/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpOmiKpV/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpOmiKpV/Administration/Internal meetings/Minutes
#> /tmp/RtmpOmiKpV/Materials
#> /tmp/RtmpOmiKpV/Materials/Overall planning
#> /tmp/RtmpOmiKpV/Materials/Consent form
#> /tmp/RtmpOmiKpV/Materials/Ethical-GDPR approval
#> /tmp/RtmpOmiKpV/Materials/Survey questionnaires
#> /tmp/RtmpOmiKpV/Materials/Interview guides
#> /tmp/RtmpOmiKpV/Materials/Interview guides/Staff
#> /tmp/RtmpOmiKpV/Materials/Interview guides/Pupils
#> /tmp/RtmpOmiKpV/Materials/Interview guides/Parents
#> /tmp/RtmpOmiKpV/Materials/Interview guides/Researchers
#> /tmp/RtmpOmiKpV/Materials/Interview guides/Leaders
#> /tmp/RtmpOmiKpV/Materials/Interview guides/Teachers
#> /tmp/RtmpOmiKpV/Materials/Interview guides/Principals
#> /tmp/RtmpOmiKpV/Materials/Interview guides/Students
#> /tmp/RtmpOmiKpV/Materials/Interview guides/Population
#> /tmp/RtmpOmiKpV/Materials/Request of data from
#> /tmp/RtmpOmiKpV/Materials/Literature review-design
#> /tmp/RtmpOmiKpV/Materials/Intervention materials
#> /tmp/RtmpOmiKpV/Materials/Randomizing participants
#> /tmp/RtmpOmiKpV/Materials/Chapter overviews
#> /tmp/RtmpOmiKpV/Literature
#> /tmp/RtmpOmiKpV/Literature/Topic has policy relevance
#> /tmp/RtmpOmiKpV/Literature/Pure theory and framework
#> /tmp/RtmpOmiKpV/Literature/Similar empirical studies
#> /tmp/RtmpOmiKpV/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpOmiKpV/Literature/Relevant analytic methodology
#> /tmp/RtmpOmiKpV/Literature/Unprocessed (remove from here)
#> /tmp/RtmpOmiKpV/Data
#> /tmp/RtmpOmiKpV/Data/Population data
#> /tmp/RtmpOmiKpV/Data/Population data/Codebook
#> /tmp/RtmpOmiKpV/Data/Sampling frame
#> /tmp/RtmpOmiKpV/Data/Registry data
#> /tmp/RtmpOmiKpV/Data/Collected respondent lists
#> /tmp/RtmpOmiKpV/Data/Respondent list for survey system
#> /tmp/RtmpOmiKpV/Data/Downloaded response data
#> /tmp/RtmpOmiKpV/Data/Downloaded response data/Codebook
#> /tmp/RtmpOmiKpV/Data/Qualitative data
#> /tmp/RtmpOmiKpV/Data/Qualitative data/Interview recordings
#> /tmp/RtmpOmiKpV/Data/Qualitative data/Observational notes
#> /tmp/RtmpOmiKpV/Data/Text corpus
#> /tmp/RtmpOmiKpV/Data/PDF-reports
#> /tmp/RtmpOmiKpV/Data/Prepared data
#> /tmp/RtmpOmiKpV/Data/Prepared data/Codebooks
#> /tmp/RtmpOmiKpV/Saros_SSN
#> /tmp/RtmpOmiKpV/Saros_SSN/Scripts
#> /tmp/RtmpOmiKpV/Saros_SSN/Resources
#> /tmp/RtmpOmiKpV/Saros_SSN/Draft generations
#> /tmp/RtmpOmiKpV/Saros_SSN/Draft generations/main
#> /tmp/RtmpOmiKpV/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpOmiKpV/Saros_SSN/Drafts in editing
#> /tmp/RtmpOmiKpV/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpOmiKpV/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpOmiKpV/Saros_SSN/Completed drafts
#> /tmp/RtmpOmiKpV/Saros_SSN/Completed drafts/main
#> /tmp/RtmpOmiKpV/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpOmiKpV/Publications
#> /tmp/RtmpOmiKpV/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpOmiKpV/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpOmiKpV/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpOmiKpV/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpOmiKpV/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpOmiKpV/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpOmiKpV/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpOmiKpV/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpOmiKpV/Outreach
#> /tmp/RtmpOmiKpV/Outreach/Research conference presentation
#> /tmp/RtmpOmiKpV/Outreach/Research conference poster
#> /tmp/RtmpOmiKpV/Outreach/Stakeholders and reference group
#> /tmp/RtmpOmiKpV/Outreach/Stakeholders' communication channels
#> /tmp/RtmpOmiKpV/Outreach/Practitioners and special interest channels
#> /tmp/RtmpOmiKpV/Outreach/Public through mass media channels
#> /tmp/RtmpOmiKpV/Other
```
