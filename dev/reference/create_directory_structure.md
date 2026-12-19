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
#> /tmp/RtmpbmQkuz/Administration
#> /tmp/RtmpbmQkuz/Administration/Application
#> /tmp/RtmpbmQkuz/Administration/Application/Call
#> /tmp/RtmpbmQkuz/Administration/Application/Formalities
#> /tmp/RtmpbmQkuz/Administration/Application/CVs
#> /tmp/RtmpbmQkuz/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpbmQkuz/Administration/Application/Application
#> /tmp/RtmpbmQkuz/Administration/Application/Pre-analysis
#> /tmp/RtmpbmQkuz/Administration/Application/For submission
#> /tmp/RtmpbmQkuz/Administration/Budget
#> /tmp/RtmpbmQkuz/Administration/Contracts and agreements
#> /tmp/RtmpbmQkuz/Administration/Invoices, accounting and receipts
#> /tmp/RtmpbmQkuz/Administration/Status reports
#> /tmp/RtmpbmQkuz/Administration/Logo and graphical materials
#> /tmp/RtmpbmQkuz/Administration/Internal meetings
#> /tmp/RtmpbmQkuz/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpbmQkuz/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpbmQkuz/Administration/Internal meetings/Minutes
#> /tmp/RtmpbmQkuz/Materials
#> /tmp/RtmpbmQkuz/Materials/Overall planning
#> /tmp/RtmpbmQkuz/Materials/Consent form
#> /tmp/RtmpbmQkuz/Materials/Ethical-GDPR approval
#> /tmp/RtmpbmQkuz/Materials/Survey questionnaires
#> /tmp/RtmpbmQkuz/Materials/Interview guides
#> /tmp/RtmpbmQkuz/Materials/Interview guides/Staff
#> /tmp/RtmpbmQkuz/Materials/Interview guides/Pupils
#> /tmp/RtmpbmQkuz/Materials/Interview guides/Parents
#> /tmp/RtmpbmQkuz/Materials/Interview guides/Researchers
#> /tmp/RtmpbmQkuz/Materials/Interview guides/Leaders
#> /tmp/RtmpbmQkuz/Materials/Interview guides/Teachers
#> /tmp/RtmpbmQkuz/Materials/Interview guides/Principals
#> /tmp/RtmpbmQkuz/Materials/Interview guides/Students
#> /tmp/RtmpbmQkuz/Materials/Interview guides/Population
#> /tmp/RtmpbmQkuz/Materials/Request of data from
#> /tmp/RtmpbmQkuz/Materials/Literature review-design
#> /tmp/RtmpbmQkuz/Materials/Intervention materials
#> /tmp/RtmpbmQkuz/Materials/Randomizing participants
#> /tmp/RtmpbmQkuz/Materials/Chapter overviews
#> /tmp/RtmpbmQkuz/Literature
#> /tmp/RtmpbmQkuz/Literature/Topic has policy relevance
#> /tmp/RtmpbmQkuz/Literature/Pure theory and framework
#> /tmp/RtmpbmQkuz/Literature/Similar empirical studies
#> /tmp/RtmpbmQkuz/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpbmQkuz/Literature/Relevant analytic methodology
#> /tmp/RtmpbmQkuz/Literature/Unprocessed (remove from here)
#> /tmp/RtmpbmQkuz/Data
#> /tmp/RtmpbmQkuz/Data/Population data
#> /tmp/RtmpbmQkuz/Data/Population data/Codebook
#> /tmp/RtmpbmQkuz/Data/Sampling frame
#> /tmp/RtmpbmQkuz/Data/Registry data
#> /tmp/RtmpbmQkuz/Data/Collected respondent lists
#> /tmp/RtmpbmQkuz/Data/Respondent list for survey system
#> /tmp/RtmpbmQkuz/Data/Downloaded response data
#> /tmp/RtmpbmQkuz/Data/Downloaded response data/Codebook
#> /tmp/RtmpbmQkuz/Data/Qualitative data
#> /tmp/RtmpbmQkuz/Data/Qualitative data/Interview recordings
#> /tmp/RtmpbmQkuz/Data/Qualitative data/Observational notes
#> /tmp/RtmpbmQkuz/Data/Text corpus
#> /tmp/RtmpbmQkuz/Data/PDF-reports
#> /tmp/RtmpbmQkuz/Data/Prepared data
#> /tmp/RtmpbmQkuz/Data/Prepared data/Codebooks
#> /tmp/RtmpbmQkuz/Saros_SSN
#> /tmp/RtmpbmQkuz/Saros_SSN/Scripts
#> /tmp/RtmpbmQkuz/Saros_SSN/Resources
#> /tmp/RtmpbmQkuz/Saros_SSN/Draft generations
#> /tmp/RtmpbmQkuz/Saros_SSN/Draft generations/main
#> /tmp/RtmpbmQkuz/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpbmQkuz/Saros_SSN/Drafts in editing
#> /tmp/RtmpbmQkuz/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpbmQkuz/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpbmQkuz/Saros_SSN/Completed drafts
#> /tmp/RtmpbmQkuz/Saros_SSN/Completed drafts/main
#> /tmp/RtmpbmQkuz/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpbmQkuz/Publications
#> /tmp/RtmpbmQkuz/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpbmQkuz/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpbmQkuz/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpbmQkuz/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpbmQkuz/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpbmQkuz/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpbmQkuz/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpbmQkuz/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpbmQkuz/Outreach
#> /tmp/RtmpbmQkuz/Outreach/Research conference presentation
#> /tmp/RtmpbmQkuz/Outreach/Research conference poster
#> /tmp/RtmpbmQkuz/Outreach/Stakeholders and reference group
#> /tmp/RtmpbmQkuz/Outreach/Stakeholders' communication channels
#> /tmp/RtmpbmQkuz/Outreach/Practitioners and special interest channels
#> /tmp/RtmpbmQkuz/Outreach/Public through mass media channels
#> /tmp/RtmpbmQkuz/Other
```
