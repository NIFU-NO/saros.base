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
#> /tmp/RtmpD5ZWTm/Administration
#> /tmp/RtmpD5ZWTm/Administration/Application
#> /tmp/RtmpD5ZWTm/Administration/Application/Call
#> /tmp/RtmpD5ZWTm/Administration/Application/Formalities
#> /tmp/RtmpD5ZWTm/Administration/Application/CVs
#> /tmp/RtmpD5ZWTm/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpD5ZWTm/Administration/Application/Application
#> /tmp/RtmpD5ZWTm/Administration/Application/Pre-analysis
#> /tmp/RtmpD5ZWTm/Administration/Application/For submission
#> /tmp/RtmpD5ZWTm/Administration/Budget
#> /tmp/RtmpD5ZWTm/Administration/Contracts and agreements
#> /tmp/RtmpD5ZWTm/Administration/Invoices, accounting and receipts
#> /tmp/RtmpD5ZWTm/Administration/Status reports
#> /tmp/RtmpD5ZWTm/Administration/Logo and graphical materials
#> /tmp/RtmpD5ZWTm/Administration/Internal meetings
#> /tmp/RtmpD5ZWTm/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpD5ZWTm/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpD5ZWTm/Administration/Internal meetings/Minutes
#> /tmp/RtmpD5ZWTm/Materials
#> /tmp/RtmpD5ZWTm/Materials/Overall planning
#> /tmp/RtmpD5ZWTm/Materials/Consent form
#> /tmp/RtmpD5ZWTm/Materials/Ethical-GDPR approval
#> /tmp/RtmpD5ZWTm/Materials/Survey questionnaires
#> /tmp/RtmpD5ZWTm/Materials/Interview guides
#> /tmp/RtmpD5ZWTm/Materials/Interview guides/Staff
#> /tmp/RtmpD5ZWTm/Materials/Interview guides/Pupils
#> /tmp/RtmpD5ZWTm/Materials/Interview guides/Parents
#> /tmp/RtmpD5ZWTm/Materials/Interview guides/Researchers
#> /tmp/RtmpD5ZWTm/Materials/Interview guides/Leaders
#> /tmp/RtmpD5ZWTm/Materials/Interview guides/Teachers
#> /tmp/RtmpD5ZWTm/Materials/Interview guides/Principals
#> /tmp/RtmpD5ZWTm/Materials/Interview guides/Students
#> /tmp/RtmpD5ZWTm/Materials/Interview guides/Population
#> /tmp/RtmpD5ZWTm/Materials/Request of data from
#> /tmp/RtmpD5ZWTm/Materials/Literature review-design
#> /tmp/RtmpD5ZWTm/Materials/Intervention materials
#> /tmp/RtmpD5ZWTm/Materials/Randomizing participants
#> /tmp/RtmpD5ZWTm/Materials/Chapter overviews
#> /tmp/RtmpD5ZWTm/Literature
#> /tmp/RtmpD5ZWTm/Literature/Topic has policy relevance
#> /tmp/RtmpD5ZWTm/Literature/Pure theory and framework
#> /tmp/RtmpD5ZWTm/Literature/Similar empirical studies
#> /tmp/RtmpD5ZWTm/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpD5ZWTm/Literature/Relevant analytic methodology
#> /tmp/RtmpD5ZWTm/Literature/Unprocessed (remove from here)
#> /tmp/RtmpD5ZWTm/Data
#> /tmp/RtmpD5ZWTm/Data/Population data
#> /tmp/RtmpD5ZWTm/Data/Population data/Codebook
#> /tmp/RtmpD5ZWTm/Data/Sampling frame
#> /tmp/RtmpD5ZWTm/Data/Registry data
#> /tmp/RtmpD5ZWTm/Data/Collected respondent lists
#> /tmp/RtmpD5ZWTm/Data/Respondent list for survey system
#> /tmp/RtmpD5ZWTm/Data/Downloaded response data
#> /tmp/RtmpD5ZWTm/Data/Downloaded response data/Codebook
#> /tmp/RtmpD5ZWTm/Data/Qualitative data
#> /tmp/RtmpD5ZWTm/Data/Qualitative data/Interview recordings
#> /tmp/RtmpD5ZWTm/Data/Qualitative data/Observational notes
#> /tmp/RtmpD5ZWTm/Data/Text corpus
#> /tmp/RtmpD5ZWTm/Data/PDF-reports
#> /tmp/RtmpD5ZWTm/Data/Prepared data
#> /tmp/RtmpD5ZWTm/Data/Prepared data/Codebooks
#> /tmp/RtmpD5ZWTm/Saros_SSN
#> /tmp/RtmpD5ZWTm/Saros_SSN/Scripts
#> /tmp/RtmpD5ZWTm/Saros_SSN/Resources
#> /tmp/RtmpD5ZWTm/Saros_SSN/Draft generations
#> /tmp/RtmpD5ZWTm/Saros_SSN/Draft generations/main
#> /tmp/RtmpD5ZWTm/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpD5ZWTm/Saros_SSN/Drafts in editing
#> /tmp/RtmpD5ZWTm/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpD5ZWTm/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpD5ZWTm/Saros_SSN/Completed drafts
#> /tmp/RtmpD5ZWTm/Saros_SSN/Completed drafts/main
#> /tmp/RtmpD5ZWTm/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpD5ZWTm/Publications
#> /tmp/RtmpD5ZWTm/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpD5ZWTm/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpD5ZWTm/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpD5ZWTm/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpD5ZWTm/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpD5ZWTm/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpD5ZWTm/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpD5ZWTm/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpD5ZWTm/Outreach
#> /tmp/RtmpD5ZWTm/Outreach/Research conference presentation
#> /tmp/RtmpD5ZWTm/Outreach/Research conference poster
#> /tmp/RtmpD5ZWTm/Outreach/Stakeholders and reference group
#> /tmp/RtmpD5ZWTm/Outreach/Stakeholders' communication channels
#> /tmp/RtmpD5ZWTm/Outreach/Practitioners and special interest channels
#> /tmp/RtmpD5ZWTm/Outreach/Public through mass media channels
#> /tmp/RtmpD5ZWTm/Other
```
