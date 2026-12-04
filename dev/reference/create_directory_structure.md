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
#> /tmp/RtmpzkbslB/Administration
#> /tmp/RtmpzkbslB/Administration/Application
#> /tmp/RtmpzkbslB/Administration/Application/Call
#> /tmp/RtmpzkbslB/Administration/Application/Formalities
#> /tmp/RtmpzkbslB/Administration/Application/CVs
#> /tmp/RtmpzkbslB/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpzkbslB/Administration/Application/Application
#> /tmp/RtmpzkbslB/Administration/Application/Pre-analysis
#> /tmp/RtmpzkbslB/Administration/Application/For submission
#> /tmp/RtmpzkbslB/Administration/Budget
#> /tmp/RtmpzkbslB/Administration/Contracts and agreements
#> /tmp/RtmpzkbslB/Administration/Invoices, accounting and receipts
#> /tmp/RtmpzkbslB/Administration/Status reports
#> /tmp/RtmpzkbslB/Administration/Logo and graphical materials
#> /tmp/RtmpzkbslB/Administration/Internal meetings
#> /tmp/RtmpzkbslB/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpzkbslB/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpzkbslB/Administration/Internal meetings/Minutes
#> /tmp/RtmpzkbslB/Materials
#> /tmp/RtmpzkbslB/Materials/Overall planning
#> /tmp/RtmpzkbslB/Materials/Consent form
#> /tmp/RtmpzkbslB/Materials/Ethical-GDPR approval
#> /tmp/RtmpzkbslB/Materials/Survey questionnaires
#> /tmp/RtmpzkbslB/Materials/Interview guides
#> /tmp/RtmpzkbslB/Materials/Interview guides/Staff
#> /tmp/RtmpzkbslB/Materials/Interview guides/Pupils
#> /tmp/RtmpzkbslB/Materials/Interview guides/Parents
#> /tmp/RtmpzkbslB/Materials/Interview guides/Researchers
#> /tmp/RtmpzkbslB/Materials/Interview guides/Leaders
#> /tmp/RtmpzkbslB/Materials/Interview guides/Teachers
#> /tmp/RtmpzkbslB/Materials/Interview guides/Principals
#> /tmp/RtmpzkbslB/Materials/Interview guides/Students
#> /tmp/RtmpzkbslB/Materials/Interview guides/Population
#> /tmp/RtmpzkbslB/Materials/Request of data from
#> /tmp/RtmpzkbslB/Materials/Literature review-design
#> /tmp/RtmpzkbslB/Materials/Intervention materials
#> /tmp/RtmpzkbslB/Materials/Randomizing participants
#> /tmp/RtmpzkbslB/Materials/Chapter overviews
#> /tmp/RtmpzkbslB/Literature
#> /tmp/RtmpzkbslB/Literature/Topic has policy relevance
#> /tmp/RtmpzkbslB/Literature/Pure theory and framework
#> /tmp/RtmpzkbslB/Literature/Similar empirical studies
#> /tmp/RtmpzkbslB/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpzkbslB/Literature/Relevant analytic methodology
#> /tmp/RtmpzkbslB/Literature/Unprocessed (remove from here)
#> /tmp/RtmpzkbslB/Data
#> /tmp/RtmpzkbslB/Data/Population data
#> /tmp/RtmpzkbslB/Data/Population data/Codebook
#> /tmp/RtmpzkbslB/Data/Sampling frame
#> /tmp/RtmpzkbslB/Data/Registry data
#> /tmp/RtmpzkbslB/Data/Collected respondent lists
#> /tmp/RtmpzkbslB/Data/Respondent list for survey system
#> /tmp/RtmpzkbslB/Data/Downloaded response data
#> /tmp/RtmpzkbslB/Data/Downloaded response data/Codebook
#> /tmp/RtmpzkbslB/Data/Qualitative data
#> /tmp/RtmpzkbslB/Data/Qualitative data/Interview recordings
#> /tmp/RtmpzkbslB/Data/Qualitative data/Observational notes
#> /tmp/RtmpzkbslB/Data/Text corpus
#> /tmp/RtmpzkbslB/Data/PDF-reports
#> /tmp/RtmpzkbslB/Data/Prepared data
#> /tmp/RtmpzkbslB/Data/Prepared data/Codebooks
#> /tmp/RtmpzkbslB/Saros_SSN
#> /tmp/RtmpzkbslB/Saros_SSN/Scripts
#> /tmp/RtmpzkbslB/Saros_SSN/Resources
#> /tmp/RtmpzkbslB/Saros_SSN/Draft generations
#> /tmp/RtmpzkbslB/Saros_SSN/Draft generations/main
#> /tmp/RtmpzkbslB/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpzkbslB/Saros_SSN/Drafts in editing
#> /tmp/RtmpzkbslB/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpzkbslB/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpzkbslB/Saros_SSN/Completed drafts
#> /tmp/RtmpzkbslB/Saros_SSN/Completed drafts/main
#> /tmp/RtmpzkbslB/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpzkbslB/Publications
#> /tmp/RtmpzkbslB/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpzkbslB/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpzkbslB/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpzkbslB/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpzkbslB/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpzkbslB/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpzkbslB/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpzkbslB/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpzkbslB/Outreach
#> /tmp/RtmpzkbslB/Outreach/Research conference presentation
#> /tmp/RtmpzkbslB/Outreach/Research conference poster
#> /tmp/RtmpzkbslB/Outreach/Stakeholders and reference group
#> /tmp/RtmpzkbslB/Outreach/Stakeholders' communication channels
#> /tmp/RtmpzkbslB/Outreach/Practitioners and special interest channels
#> /tmp/RtmpzkbslB/Outreach/Public through mass media channels
#> /tmp/RtmpzkbslB/Other
```
