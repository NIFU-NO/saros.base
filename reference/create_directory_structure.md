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
#> /tmp/RtmpqN6Tq0/Administration
#> /tmp/RtmpqN6Tq0/Administration/Application
#> /tmp/RtmpqN6Tq0/Administration/Application/Call
#> /tmp/RtmpqN6Tq0/Administration/Application/Formalities
#> /tmp/RtmpqN6Tq0/Administration/Application/CVs
#> /tmp/RtmpqN6Tq0/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpqN6Tq0/Administration/Application/Application
#> /tmp/RtmpqN6Tq0/Administration/Application/Pre-analysis
#> /tmp/RtmpqN6Tq0/Administration/Application/For submission
#> /tmp/RtmpqN6Tq0/Administration/Budget
#> /tmp/RtmpqN6Tq0/Administration/Contracts and agreements
#> /tmp/RtmpqN6Tq0/Administration/Invoices, accounting and receipts
#> /tmp/RtmpqN6Tq0/Administration/Status reports
#> /tmp/RtmpqN6Tq0/Administration/Logo and graphical materials
#> /tmp/RtmpqN6Tq0/Administration/Internal meetings
#> /tmp/RtmpqN6Tq0/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpqN6Tq0/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpqN6Tq0/Administration/Internal meetings/Minutes
#> /tmp/RtmpqN6Tq0/Materials
#> /tmp/RtmpqN6Tq0/Materials/Overall planning
#> /tmp/RtmpqN6Tq0/Materials/Consent form
#> /tmp/RtmpqN6Tq0/Materials/Ethical-GDPR approval
#> /tmp/RtmpqN6Tq0/Materials/Survey questionnaires
#> /tmp/RtmpqN6Tq0/Materials/Interview guides
#> /tmp/RtmpqN6Tq0/Materials/Interview guides/Staff
#> /tmp/RtmpqN6Tq0/Materials/Interview guides/Pupils
#> /tmp/RtmpqN6Tq0/Materials/Interview guides/Parents
#> /tmp/RtmpqN6Tq0/Materials/Interview guides/Researchers
#> /tmp/RtmpqN6Tq0/Materials/Interview guides/Leaders
#> /tmp/RtmpqN6Tq0/Materials/Interview guides/Teachers
#> /tmp/RtmpqN6Tq0/Materials/Interview guides/Principals
#> /tmp/RtmpqN6Tq0/Materials/Interview guides/Students
#> /tmp/RtmpqN6Tq0/Materials/Interview guides/Population
#> /tmp/RtmpqN6Tq0/Materials/Request of data from
#> /tmp/RtmpqN6Tq0/Materials/Literature review-design
#> /tmp/RtmpqN6Tq0/Materials/Intervention materials
#> /tmp/RtmpqN6Tq0/Materials/Randomizing participants
#> /tmp/RtmpqN6Tq0/Materials/Chapter overviews
#> /tmp/RtmpqN6Tq0/Literature
#> /tmp/RtmpqN6Tq0/Literature/Topic has policy relevance
#> /tmp/RtmpqN6Tq0/Literature/Pure theory and framework
#> /tmp/RtmpqN6Tq0/Literature/Similar empirical studies
#> /tmp/RtmpqN6Tq0/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpqN6Tq0/Literature/Relevant analytic methodology
#> /tmp/RtmpqN6Tq0/Literature/Unprocessed (remove from here)
#> /tmp/RtmpqN6Tq0/Data
#> /tmp/RtmpqN6Tq0/Data/Population data
#> /tmp/RtmpqN6Tq0/Data/Population data/Codebook
#> /tmp/RtmpqN6Tq0/Data/Sampling frame
#> /tmp/RtmpqN6Tq0/Data/Registry data
#> /tmp/RtmpqN6Tq0/Data/Collected respondent lists
#> /tmp/RtmpqN6Tq0/Data/Respondent list for survey system
#> /tmp/RtmpqN6Tq0/Data/Downloaded response data
#> /tmp/RtmpqN6Tq0/Data/Downloaded response data/Codebook
#> /tmp/RtmpqN6Tq0/Data/Qualitative data
#> /tmp/RtmpqN6Tq0/Data/Qualitative data/Interview recordings
#> /tmp/RtmpqN6Tq0/Data/Qualitative data/Observational notes
#> /tmp/RtmpqN6Tq0/Data/Text corpus
#> /tmp/RtmpqN6Tq0/Data/PDF-reports
#> /tmp/RtmpqN6Tq0/Data/Prepared data
#> /tmp/RtmpqN6Tq0/Data/Prepared data/Codebooks
#> /tmp/RtmpqN6Tq0/Saros_SSN
#> /tmp/RtmpqN6Tq0/Saros_SSN/Scripts
#> /tmp/RtmpqN6Tq0/Saros_SSN/Resources
#> /tmp/RtmpqN6Tq0/Saros_SSN/Draft generations
#> /tmp/RtmpqN6Tq0/Saros_SSN/Draft generations/main
#> /tmp/RtmpqN6Tq0/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpqN6Tq0/Saros_SSN/Drafts in editing
#> /tmp/RtmpqN6Tq0/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpqN6Tq0/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpqN6Tq0/Saros_SSN/Completed drafts
#> /tmp/RtmpqN6Tq0/Saros_SSN/Completed drafts/main
#> /tmp/RtmpqN6Tq0/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpqN6Tq0/Publications
#> /tmp/RtmpqN6Tq0/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpqN6Tq0/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpqN6Tq0/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpqN6Tq0/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpqN6Tq0/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpqN6Tq0/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpqN6Tq0/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpqN6Tq0/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpqN6Tq0/Outreach
#> /tmp/RtmpqN6Tq0/Outreach/Research conference presentation
#> /tmp/RtmpqN6Tq0/Outreach/Research conference poster
#> /tmp/RtmpqN6Tq0/Outreach/Stakeholders and reference group
#> /tmp/RtmpqN6Tq0/Outreach/Stakeholders' communication channels
#> /tmp/RtmpqN6Tq0/Outreach/Practitioners and special interest channels
#> /tmp/RtmpqN6Tq0/Outreach/Public through mass media channels
#> /tmp/RtmpqN6Tq0/Other
```
