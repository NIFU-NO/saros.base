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

  Boolean. Defaults to TRUE in initialize_saros_project(), FALSE in
  create_directory_structure().

- count_existing_folders:

  Boolean. Defaults to FALSE.

## Value

No return value, called for side effects

## Examples

``` r
struct <- create_directory_structure(path = tempdir(), create = FALSE)
#> /tmp/RtmpV0x6hz/Administration
#> /tmp/RtmpV0x6hz/Administration/Application
#> /tmp/RtmpV0x6hz/Administration/Application/Call
#> /tmp/RtmpV0x6hz/Administration/Application/Formalities
#> /tmp/RtmpV0x6hz/Administration/Application/CVs
#> /tmp/RtmpV0x6hz/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpV0x6hz/Administration/Application/Application
#> /tmp/RtmpV0x6hz/Administration/Application/Pre-analysis
#> /tmp/RtmpV0x6hz/Administration/Application/For submission
#> /tmp/RtmpV0x6hz/Administration/Budget
#> /tmp/RtmpV0x6hz/Administration/Contracts and agreements
#> /tmp/RtmpV0x6hz/Administration/Invoices, accounting and receipts
#> /tmp/RtmpV0x6hz/Administration/Status reports
#> /tmp/RtmpV0x6hz/Administration/Logo and graphical materials
#> /tmp/RtmpV0x6hz/Administration/Internal meetings
#> /tmp/RtmpV0x6hz/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpV0x6hz/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpV0x6hz/Administration/Internal meetings/Minutes
#> /tmp/RtmpV0x6hz/Materials
#> /tmp/RtmpV0x6hz/Materials/Overall planning
#> /tmp/RtmpV0x6hz/Materials/Consent form
#> /tmp/RtmpV0x6hz/Materials/Ethical-GDPR approval
#> /tmp/RtmpV0x6hz/Materials/Survey questionnaires
#> /tmp/RtmpV0x6hz/Materials/Interview guides
#> /tmp/RtmpV0x6hz/Materials/Interview guides/Staff
#> /tmp/RtmpV0x6hz/Materials/Interview guides/Pupils
#> /tmp/RtmpV0x6hz/Materials/Interview guides/Parents
#> /tmp/RtmpV0x6hz/Materials/Interview guides/Researchers
#> /tmp/RtmpV0x6hz/Materials/Interview guides/Leaders
#> /tmp/RtmpV0x6hz/Materials/Interview guides/Teachers
#> /tmp/RtmpV0x6hz/Materials/Interview guides/Principals
#> /tmp/RtmpV0x6hz/Materials/Interview guides/Students
#> /tmp/RtmpV0x6hz/Materials/Interview guides/Population
#> /tmp/RtmpV0x6hz/Materials/Request of data from
#> /tmp/RtmpV0x6hz/Materials/Literature review-design
#> /tmp/RtmpV0x6hz/Materials/Intervention materials
#> /tmp/RtmpV0x6hz/Materials/Randomizing participants
#> /tmp/RtmpV0x6hz/Materials/Chapter overviews
#> /tmp/RtmpV0x6hz/Literature
#> /tmp/RtmpV0x6hz/Literature/Topic has policy relevance
#> /tmp/RtmpV0x6hz/Literature/Pure theory and framework
#> /tmp/RtmpV0x6hz/Literature/Similar empirical studies
#> /tmp/RtmpV0x6hz/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpV0x6hz/Literature/Relevant analytic methodology
#> /tmp/RtmpV0x6hz/Literature/Unprocessed (remove from here)
#> /tmp/RtmpV0x6hz/Data
#> /tmp/RtmpV0x6hz/Data/Population data
#> /tmp/RtmpV0x6hz/Data/Population data/Codebook
#> /tmp/RtmpV0x6hz/Data/Sampling frame
#> /tmp/RtmpV0x6hz/Data/Registry data
#> /tmp/RtmpV0x6hz/Data/Collected respondent lists
#> /tmp/RtmpV0x6hz/Data/Respondent list for survey system
#> /tmp/RtmpV0x6hz/Data/Downloaded response data
#> /tmp/RtmpV0x6hz/Data/Downloaded response data/Codebook
#> /tmp/RtmpV0x6hz/Data/Qualitative data
#> /tmp/RtmpV0x6hz/Data/Qualitative data/Interview recordings
#> /tmp/RtmpV0x6hz/Data/Qualitative data/Observational notes
#> /tmp/RtmpV0x6hz/Data/Text corpus
#> /tmp/RtmpV0x6hz/Data/PDF-reports
#> /tmp/RtmpV0x6hz/Data/Prepared data
#> /tmp/RtmpV0x6hz/Data/Prepared data/Codebooks
#> /tmp/RtmpV0x6hz/Saros_SSN
#> /tmp/RtmpV0x6hz/Saros_SSN/Scripts
#> /tmp/RtmpV0x6hz/Saros_SSN/Resources
#> /tmp/RtmpV0x6hz/Saros_SSN/Draft generations
#> /tmp/RtmpV0x6hz/Saros_SSN/Draft generations/main
#> /tmp/RtmpV0x6hz/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpV0x6hz/Saros_SSN/Drafts in editing
#> /tmp/RtmpV0x6hz/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpV0x6hz/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpV0x6hz/Saros_SSN/Completed drafts
#> /tmp/RtmpV0x6hz/Saros_SSN/Completed drafts/main
#> /tmp/RtmpV0x6hz/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpV0x6hz/Publications
#> /tmp/RtmpV0x6hz/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpV0x6hz/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpV0x6hz/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpV0x6hz/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpV0x6hz/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpV0x6hz/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpV0x6hz/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpV0x6hz/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpV0x6hz/Outreach
#> /tmp/RtmpV0x6hz/Outreach/Research conference presentation
#> /tmp/RtmpV0x6hz/Outreach/Research conference poster
#> /tmp/RtmpV0x6hz/Outreach/Stakeholders and reference group
#> /tmp/RtmpV0x6hz/Outreach/Stakeholders' communication channels
#> /tmp/RtmpV0x6hz/Outreach/Practitioners and special interest channels
#> /tmp/RtmpV0x6hz/Outreach/Public through mass media channels
#> /tmp/RtmpV0x6hz/Other
```
