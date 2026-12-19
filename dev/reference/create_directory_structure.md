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
#> /tmp/RtmpDiA2yW/Administration
#> /tmp/RtmpDiA2yW/Administration/Application
#> /tmp/RtmpDiA2yW/Administration/Application/Call
#> /tmp/RtmpDiA2yW/Administration/Application/Formalities
#> /tmp/RtmpDiA2yW/Administration/Application/CVs
#> /tmp/RtmpDiA2yW/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpDiA2yW/Administration/Application/Application
#> /tmp/RtmpDiA2yW/Administration/Application/Pre-analysis
#> /tmp/RtmpDiA2yW/Administration/Application/For submission
#> /tmp/RtmpDiA2yW/Administration/Budget
#> /tmp/RtmpDiA2yW/Administration/Contracts and agreements
#> /tmp/RtmpDiA2yW/Administration/Invoices, accounting and receipts
#> /tmp/RtmpDiA2yW/Administration/Status reports
#> /tmp/RtmpDiA2yW/Administration/Logo and graphical materials
#> /tmp/RtmpDiA2yW/Administration/Internal meetings
#> /tmp/RtmpDiA2yW/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpDiA2yW/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpDiA2yW/Administration/Internal meetings/Minutes
#> /tmp/RtmpDiA2yW/Materials
#> /tmp/RtmpDiA2yW/Materials/Overall planning
#> /tmp/RtmpDiA2yW/Materials/Consent form
#> /tmp/RtmpDiA2yW/Materials/Ethical-GDPR approval
#> /tmp/RtmpDiA2yW/Materials/Survey questionnaires
#> /tmp/RtmpDiA2yW/Materials/Interview guides
#> /tmp/RtmpDiA2yW/Materials/Interview guides/Staff
#> /tmp/RtmpDiA2yW/Materials/Interview guides/Pupils
#> /tmp/RtmpDiA2yW/Materials/Interview guides/Parents
#> /tmp/RtmpDiA2yW/Materials/Interview guides/Researchers
#> /tmp/RtmpDiA2yW/Materials/Interview guides/Leaders
#> /tmp/RtmpDiA2yW/Materials/Interview guides/Teachers
#> /tmp/RtmpDiA2yW/Materials/Interview guides/Principals
#> /tmp/RtmpDiA2yW/Materials/Interview guides/Students
#> /tmp/RtmpDiA2yW/Materials/Interview guides/Population
#> /tmp/RtmpDiA2yW/Materials/Request of data from
#> /tmp/RtmpDiA2yW/Materials/Literature review-design
#> /tmp/RtmpDiA2yW/Materials/Intervention materials
#> /tmp/RtmpDiA2yW/Materials/Randomizing participants
#> /tmp/RtmpDiA2yW/Materials/Chapter overviews
#> /tmp/RtmpDiA2yW/Literature
#> /tmp/RtmpDiA2yW/Literature/Topic has policy relevance
#> /tmp/RtmpDiA2yW/Literature/Pure theory and framework
#> /tmp/RtmpDiA2yW/Literature/Similar empirical studies
#> /tmp/RtmpDiA2yW/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpDiA2yW/Literature/Relevant analytic methodology
#> /tmp/RtmpDiA2yW/Literature/Unprocessed (remove from here)
#> /tmp/RtmpDiA2yW/Data
#> /tmp/RtmpDiA2yW/Data/Population data
#> /tmp/RtmpDiA2yW/Data/Population data/Codebook
#> /tmp/RtmpDiA2yW/Data/Sampling frame
#> /tmp/RtmpDiA2yW/Data/Registry data
#> /tmp/RtmpDiA2yW/Data/Collected respondent lists
#> /tmp/RtmpDiA2yW/Data/Respondent list for survey system
#> /tmp/RtmpDiA2yW/Data/Downloaded response data
#> /tmp/RtmpDiA2yW/Data/Downloaded response data/Codebook
#> /tmp/RtmpDiA2yW/Data/Qualitative data
#> /tmp/RtmpDiA2yW/Data/Qualitative data/Interview recordings
#> /tmp/RtmpDiA2yW/Data/Qualitative data/Observational notes
#> /tmp/RtmpDiA2yW/Data/Text corpus
#> /tmp/RtmpDiA2yW/Data/PDF-reports
#> /tmp/RtmpDiA2yW/Data/Prepared data
#> /tmp/RtmpDiA2yW/Data/Prepared data/Codebooks
#> /tmp/RtmpDiA2yW/Saros_SSN
#> /tmp/RtmpDiA2yW/Saros_SSN/Scripts
#> /tmp/RtmpDiA2yW/Saros_SSN/Resources
#> /tmp/RtmpDiA2yW/Saros_SSN/Draft generations
#> /tmp/RtmpDiA2yW/Saros_SSN/Draft generations/main
#> /tmp/RtmpDiA2yW/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpDiA2yW/Saros_SSN/Drafts in editing
#> /tmp/RtmpDiA2yW/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpDiA2yW/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpDiA2yW/Saros_SSN/Completed drafts
#> /tmp/RtmpDiA2yW/Saros_SSN/Completed drafts/main
#> /tmp/RtmpDiA2yW/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpDiA2yW/Publications
#> /tmp/RtmpDiA2yW/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpDiA2yW/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpDiA2yW/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpDiA2yW/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpDiA2yW/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpDiA2yW/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpDiA2yW/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpDiA2yW/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpDiA2yW/Outreach
#> /tmp/RtmpDiA2yW/Outreach/Research conference presentation
#> /tmp/RtmpDiA2yW/Outreach/Research conference poster
#> /tmp/RtmpDiA2yW/Outreach/Stakeholders and reference group
#> /tmp/RtmpDiA2yW/Outreach/Stakeholders' communication channels
#> /tmp/RtmpDiA2yW/Outreach/Practitioners and special interest channels
#> /tmp/RtmpDiA2yW/Outreach/Public through mass media channels
#> /tmp/RtmpDiA2yW/Other
```
