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
#> /tmp/RtmpKTS30t/Administration
#> /tmp/RtmpKTS30t/Administration/Application
#> /tmp/RtmpKTS30t/Administration/Application/Call
#> /tmp/RtmpKTS30t/Administration/Application/Formalities
#> /tmp/RtmpKTS30t/Administration/Application/CVs
#> /tmp/RtmpKTS30t/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpKTS30t/Administration/Application/Application
#> /tmp/RtmpKTS30t/Administration/Application/Pre-analysis
#> /tmp/RtmpKTS30t/Administration/Application/For submission
#> /tmp/RtmpKTS30t/Administration/Budget
#> /tmp/RtmpKTS30t/Administration/Contracts and agreements
#> /tmp/RtmpKTS30t/Administration/Invoices, accounting and receipts
#> /tmp/RtmpKTS30t/Administration/Status reports
#> /tmp/RtmpKTS30t/Administration/Logo and graphical materials
#> /tmp/RtmpKTS30t/Administration/Internal meetings
#> /tmp/RtmpKTS30t/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpKTS30t/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpKTS30t/Administration/Internal meetings/Minutes
#> /tmp/RtmpKTS30t/Materials
#> /tmp/RtmpKTS30t/Materials/Overall planning
#> /tmp/RtmpKTS30t/Materials/Consent form
#> /tmp/RtmpKTS30t/Materials/Ethical-GDPR approval
#> /tmp/RtmpKTS30t/Materials/Survey questionnaires
#> /tmp/RtmpKTS30t/Materials/Interview guides
#> /tmp/RtmpKTS30t/Materials/Interview guides/Staff
#> /tmp/RtmpKTS30t/Materials/Interview guides/Pupils
#> /tmp/RtmpKTS30t/Materials/Interview guides/Parents
#> /tmp/RtmpKTS30t/Materials/Interview guides/Researchers
#> /tmp/RtmpKTS30t/Materials/Interview guides/Leaders
#> /tmp/RtmpKTS30t/Materials/Interview guides/Teachers
#> /tmp/RtmpKTS30t/Materials/Interview guides/Principals
#> /tmp/RtmpKTS30t/Materials/Interview guides/Students
#> /tmp/RtmpKTS30t/Materials/Interview guides/Population
#> /tmp/RtmpKTS30t/Materials/Request of data from
#> /tmp/RtmpKTS30t/Materials/Literature review-design
#> /tmp/RtmpKTS30t/Materials/Intervention materials
#> /tmp/RtmpKTS30t/Materials/Randomizing participants
#> /tmp/RtmpKTS30t/Materials/Chapter overviews
#> /tmp/RtmpKTS30t/Literature
#> /tmp/RtmpKTS30t/Literature/Topic has policy relevance
#> /tmp/RtmpKTS30t/Literature/Pure theory and framework
#> /tmp/RtmpKTS30t/Literature/Similar empirical studies
#> /tmp/RtmpKTS30t/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpKTS30t/Literature/Relevant analytic methodology
#> /tmp/RtmpKTS30t/Literature/Unprocessed (remove from here)
#> /tmp/RtmpKTS30t/Data
#> /tmp/RtmpKTS30t/Data/Population data
#> /tmp/RtmpKTS30t/Data/Population data/Codebook
#> /tmp/RtmpKTS30t/Data/Sampling frame
#> /tmp/RtmpKTS30t/Data/Registry data
#> /tmp/RtmpKTS30t/Data/Collected respondent lists
#> /tmp/RtmpKTS30t/Data/Respondent list for survey system
#> /tmp/RtmpKTS30t/Data/Downloaded response data
#> /tmp/RtmpKTS30t/Data/Downloaded response data/Codebook
#> /tmp/RtmpKTS30t/Data/Qualitative data
#> /tmp/RtmpKTS30t/Data/Qualitative data/Interview recordings
#> /tmp/RtmpKTS30t/Data/Qualitative data/Observational notes
#> /tmp/RtmpKTS30t/Data/Text corpus
#> /tmp/RtmpKTS30t/Data/PDF-reports
#> /tmp/RtmpKTS30t/Data/Prepared data
#> /tmp/RtmpKTS30t/Data/Prepared data/Codebooks
#> /tmp/RtmpKTS30t/Saros_SSN
#> /tmp/RtmpKTS30t/Saros_SSN/Scripts
#> /tmp/RtmpKTS30t/Saros_SSN/Resources
#> /tmp/RtmpKTS30t/Saros_SSN/Draft generations
#> /tmp/RtmpKTS30t/Saros_SSN/Draft generations/main
#> /tmp/RtmpKTS30t/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpKTS30t/Saros_SSN/Drafts in editing
#> /tmp/RtmpKTS30t/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpKTS30t/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpKTS30t/Saros_SSN/Completed drafts
#> /tmp/RtmpKTS30t/Saros_SSN/Completed drafts/main
#> /tmp/RtmpKTS30t/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpKTS30t/Publications
#> /tmp/RtmpKTS30t/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpKTS30t/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpKTS30t/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpKTS30t/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpKTS30t/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpKTS30t/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpKTS30t/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpKTS30t/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpKTS30t/Outreach
#> /tmp/RtmpKTS30t/Outreach/Research conference presentation
#> /tmp/RtmpKTS30t/Outreach/Research conference poster
#> /tmp/RtmpKTS30t/Outreach/Stakeholders and reference group
#> /tmp/RtmpKTS30t/Outreach/Stakeholders' communication channels
#> /tmp/RtmpKTS30t/Outreach/Practitioners and special interest channels
#> /tmp/RtmpKTS30t/Outreach/Public through mass media channels
#> /tmp/RtmpKTS30t/Other
```
