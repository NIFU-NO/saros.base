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
#> /tmp/RtmpROxrJc/Administration
#> /tmp/RtmpROxrJc/Administration/Application
#> /tmp/RtmpROxrJc/Administration/Application/Call
#> /tmp/RtmpROxrJc/Administration/Application/Formalities
#> /tmp/RtmpROxrJc/Administration/Application/CVs
#> /tmp/RtmpROxrJc/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpROxrJc/Administration/Application/Application
#> /tmp/RtmpROxrJc/Administration/Application/Pre-analysis
#> /tmp/RtmpROxrJc/Administration/Application/For submission
#> /tmp/RtmpROxrJc/Administration/Budget
#> /tmp/RtmpROxrJc/Administration/Contracts and agreements
#> /tmp/RtmpROxrJc/Administration/Invoices, accounting and receipts
#> /tmp/RtmpROxrJc/Administration/Status reports
#> /tmp/RtmpROxrJc/Administration/Logo and graphical materials
#> /tmp/RtmpROxrJc/Administration/Internal meetings
#> /tmp/RtmpROxrJc/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpROxrJc/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpROxrJc/Administration/Internal meetings/Minutes
#> /tmp/RtmpROxrJc/Materials
#> /tmp/RtmpROxrJc/Materials/Overall planning
#> /tmp/RtmpROxrJc/Materials/Consent form
#> /tmp/RtmpROxrJc/Materials/Ethical-GDPR approval
#> /tmp/RtmpROxrJc/Materials/Survey questionnaires
#> /tmp/RtmpROxrJc/Materials/Interview guides
#> /tmp/RtmpROxrJc/Materials/Interview guides/Staff
#> /tmp/RtmpROxrJc/Materials/Interview guides/Pupils
#> /tmp/RtmpROxrJc/Materials/Interview guides/Parents
#> /tmp/RtmpROxrJc/Materials/Interview guides/Researchers
#> /tmp/RtmpROxrJc/Materials/Interview guides/Leaders
#> /tmp/RtmpROxrJc/Materials/Interview guides/Teachers
#> /tmp/RtmpROxrJc/Materials/Interview guides/Principals
#> /tmp/RtmpROxrJc/Materials/Interview guides/Students
#> /tmp/RtmpROxrJc/Materials/Interview guides/Population
#> /tmp/RtmpROxrJc/Materials/Request of data from
#> /tmp/RtmpROxrJc/Materials/Literature review-design
#> /tmp/RtmpROxrJc/Materials/Intervention materials
#> /tmp/RtmpROxrJc/Materials/Randomizing participants
#> /tmp/RtmpROxrJc/Materials/Chapter overviews
#> /tmp/RtmpROxrJc/Literature
#> /tmp/RtmpROxrJc/Literature/Topic has policy relevance
#> /tmp/RtmpROxrJc/Literature/Pure theory and framework
#> /tmp/RtmpROxrJc/Literature/Similar empirical studies
#> /tmp/RtmpROxrJc/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpROxrJc/Literature/Relevant analytic methodology
#> /tmp/RtmpROxrJc/Literature/Unprocessed (remove from here)
#> /tmp/RtmpROxrJc/Data
#> /tmp/RtmpROxrJc/Data/Population data
#> /tmp/RtmpROxrJc/Data/Population data/Codebook
#> /tmp/RtmpROxrJc/Data/Sampling frame
#> /tmp/RtmpROxrJc/Data/Registry data
#> /tmp/RtmpROxrJc/Data/Collected respondent lists
#> /tmp/RtmpROxrJc/Data/Respondent list for survey system
#> /tmp/RtmpROxrJc/Data/Downloaded response data
#> /tmp/RtmpROxrJc/Data/Downloaded response data/Codebook
#> /tmp/RtmpROxrJc/Data/Qualitative data
#> /tmp/RtmpROxrJc/Data/Qualitative data/Interview recordings
#> /tmp/RtmpROxrJc/Data/Qualitative data/Observational notes
#> /tmp/RtmpROxrJc/Data/Text corpus
#> /tmp/RtmpROxrJc/Data/PDF-reports
#> /tmp/RtmpROxrJc/Data/Prepared data
#> /tmp/RtmpROxrJc/Data/Prepared data/Codebooks
#> /tmp/RtmpROxrJc/Saros_SSN
#> /tmp/RtmpROxrJc/Saros_SSN/Scripts
#> /tmp/RtmpROxrJc/Saros_SSN/Resources
#> /tmp/RtmpROxrJc/Saros_SSN/Draft generations
#> /tmp/RtmpROxrJc/Saros_SSN/Draft generations/main
#> /tmp/RtmpROxrJc/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpROxrJc/Saros_SSN/Drafts in editing
#> /tmp/RtmpROxrJc/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpROxrJc/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpROxrJc/Saros_SSN/Completed drafts
#> /tmp/RtmpROxrJc/Saros_SSN/Completed drafts/main
#> /tmp/RtmpROxrJc/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpROxrJc/Publications
#> /tmp/RtmpROxrJc/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpROxrJc/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpROxrJc/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpROxrJc/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpROxrJc/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpROxrJc/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpROxrJc/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpROxrJc/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpROxrJc/Outreach
#> /tmp/RtmpROxrJc/Outreach/Research conference presentation
#> /tmp/RtmpROxrJc/Outreach/Research conference poster
#> /tmp/RtmpROxrJc/Outreach/Stakeholders and reference group
#> /tmp/RtmpROxrJc/Outreach/Stakeholders' communication channels
#> /tmp/RtmpROxrJc/Outreach/Practitioners and special interest channels
#> /tmp/RtmpROxrJc/Outreach/Public through mass media channels
#> /tmp/RtmpROxrJc/Other
```
