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
#> /tmp/RtmpAy5hNI/Administration
#> /tmp/RtmpAy5hNI/Administration/Application
#> /tmp/RtmpAy5hNI/Administration/Application/Call
#> /tmp/RtmpAy5hNI/Administration/Application/Formalities
#> /tmp/RtmpAy5hNI/Administration/Application/CVs
#> /tmp/RtmpAy5hNI/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpAy5hNI/Administration/Application/Application
#> /tmp/RtmpAy5hNI/Administration/Application/Pre-analysis
#> /tmp/RtmpAy5hNI/Administration/Application/For submission
#> /tmp/RtmpAy5hNI/Administration/Budget
#> /tmp/RtmpAy5hNI/Administration/Contracts and agreements
#> /tmp/RtmpAy5hNI/Administration/Invoices, accounting and receipts
#> /tmp/RtmpAy5hNI/Administration/Status reports
#> /tmp/RtmpAy5hNI/Administration/Logo and graphical materials
#> /tmp/RtmpAy5hNI/Administration/Internal meetings
#> /tmp/RtmpAy5hNI/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpAy5hNI/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpAy5hNI/Administration/Internal meetings/Minutes
#> /tmp/RtmpAy5hNI/Materials
#> /tmp/RtmpAy5hNI/Materials/Overall planning
#> /tmp/RtmpAy5hNI/Materials/Consent form
#> /tmp/RtmpAy5hNI/Materials/Ethical-GDPR approval
#> /tmp/RtmpAy5hNI/Materials/Survey questionnaires
#> /tmp/RtmpAy5hNI/Materials/Interview guides
#> /tmp/RtmpAy5hNI/Materials/Interview guides/Staff
#> /tmp/RtmpAy5hNI/Materials/Interview guides/Pupils
#> /tmp/RtmpAy5hNI/Materials/Interview guides/Parents
#> /tmp/RtmpAy5hNI/Materials/Interview guides/Researchers
#> /tmp/RtmpAy5hNI/Materials/Interview guides/Leaders
#> /tmp/RtmpAy5hNI/Materials/Interview guides/Teachers
#> /tmp/RtmpAy5hNI/Materials/Interview guides/Principals
#> /tmp/RtmpAy5hNI/Materials/Interview guides/Students
#> /tmp/RtmpAy5hNI/Materials/Interview guides/Population
#> /tmp/RtmpAy5hNI/Materials/Request of data from
#> /tmp/RtmpAy5hNI/Materials/Literature review-design
#> /tmp/RtmpAy5hNI/Materials/Intervention materials
#> /tmp/RtmpAy5hNI/Materials/Randomizing participants
#> /tmp/RtmpAy5hNI/Materials/Chapter overviews
#> /tmp/RtmpAy5hNI/Literature
#> /tmp/RtmpAy5hNI/Literature/Topic has policy relevance
#> /tmp/RtmpAy5hNI/Literature/Pure theory and framework
#> /tmp/RtmpAy5hNI/Literature/Similar empirical studies
#> /tmp/RtmpAy5hNI/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpAy5hNI/Literature/Relevant analytic methodology
#> /tmp/RtmpAy5hNI/Literature/Unprocessed (remove from here)
#> /tmp/RtmpAy5hNI/Data
#> /tmp/RtmpAy5hNI/Data/Population data
#> /tmp/RtmpAy5hNI/Data/Population data/Codebook
#> /tmp/RtmpAy5hNI/Data/Sampling frame
#> /tmp/RtmpAy5hNI/Data/Registry data
#> /tmp/RtmpAy5hNI/Data/Collected respondent lists
#> /tmp/RtmpAy5hNI/Data/Respondent list for survey system
#> /tmp/RtmpAy5hNI/Data/Downloaded response data
#> /tmp/RtmpAy5hNI/Data/Downloaded response data/Codebook
#> /tmp/RtmpAy5hNI/Data/Qualitative data
#> /tmp/RtmpAy5hNI/Data/Qualitative data/Interview recordings
#> /tmp/RtmpAy5hNI/Data/Qualitative data/Observational notes
#> /tmp/RtmpAy5hNI/Data/Text corpus
#> /tmp/RtmpAy5hNI/Data/PDF-reports
#> /tmp/RtmpAy5hNI/Data/Prepared data
#> /tmp/RtmpAy5hNI/Data/Prepared data/Codebooks
#> /tmp/RtmpAy5hNI/Saros_SSN
#> /tmp/RtmpAy5hNI/Saros_SSN/Scripts
#> /tmp/RtmpAy5hNI/Saros_SSN/Resources
#> /tmp/RtmpAy5hNI/Saros_SSN/Draft generations
#> /tmp/RtmpAy5hNI/Saros_SSN/Draft generations/main
#> /tmp/RtmpAy5hNI/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpAy5hNI/Saros_SSN/Drafts in editing
#> /tmp/RtmpAy5hNI/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpAy5hNI/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpAy5hNI/Saros_SSN/Completed drafts
#> /tmp/RtmpAy5hNI/Saros_SSN/Completed drafts/main
#> /tmp/RtmpAy5hNI/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpAy5hNI/Publications
#> /tmp/RtmpAy5hNI/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpAy5hNI/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpAy5hNI/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpAy5hNI/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpAy5hNI/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpAy5hNI/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpAy5hNI/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpAy5hNI/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpAy5hNI/Outreach
#> /tmp/RtmpAy5hNI/Outreach/Research conference presentation
#> /tmp/RtmpAy5hNI/Outreach/Research conference poster
#> /tmp/RtmpAy5hNI/Outreach/Stakeholders and reference group
#> /tmp/RtmpAy5hNI/Outreach/Stakeholders' communication channels
#> /tmp/RtmpAy5hNI/Outreach/Practitioners and special interest channels
#> /tmp/RtmpAy5hNI/Outreach/Public through mass media channels
#> /tmp/RtmpAy5hNI/Other
```
