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
#> /tmp/RtmpkL5wR5/Administration
#> /tmp/RtmpkL5wR5/Administration/Application
#> /tmp/RtmpkL5wR5/Administration/Application/Call
#> /tmp/RtmpkL5wR5/Administration/Application/Formalities
#> /tmp/RtmpkL5wR5/Administration/Application/CVs
#> /tmp/RtmpkL5wR5/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpkL5wR5/Administration/Application/Application
#> /tmp/RtmpkL5wR5/Administration/Application/Pre-analysis
#> /tmp/RtmpkL5wR5/Administration/Application/For submission
#> /tmp/RtmpkL5wR5/Administration/Budget
#> /tmp/RtmpkL5wR5/Administration/Contracts and agreements
#> /tmp/RtmpkL5wR5/Administration/Invoices, accounting and receipts
#> /tmp/RtmpkL5wR5/Administration/Status reports
#> /tmp/RtmpkL5wR5/Administration/Logo and graphical materials
#> /tmp/RtmpkL5wR5/Administration/Internal meetings
#> /tmp/RtmpkL5wR5/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpkL5wR5/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpkL5wR5/Administration/Internal meetings/Minutes
#> /tmp/RtmpkL5wR5/Materials
#> /tmp/RtmpkL5wR5/Materials/Overall planning
#> /tmp/RtmpkL5wR5/Materials/Consent form
#> /tmp/RtmpkL5wR5/Materials/Ethical-GDPR approval
#> /tmp/RtmpkL5wR5/Materials/Survey questionnaires
#> /tmp/RtmpkL5wR5/Materials/Interview guides
#> /tmp/RtmpkL5wR5/Materials/Interview guides/Staff
#> /tmp/RtmpkL5wR5/Materials/Interview guides/Pupils
#> /tmp/RtmpkL5wR5/Materials/Interview guides/Parents
#> /tmp/RtmpkL5wR5/Materials/Interview guides/Researchers
#> /tmp/RtmpkL5wR5/Materials/Interview guides/Leaders
#> /tmp/RtmpkL5wR5/Materials/Interview guides/Teachers
#> /tmp/RtmpkL5wR5/Materials/Interview guides/Principals
#> /tmp/RtmpkL5wR5/Materials/Interview guides/Students
#> /tmp/RtmpkL5wR5/Materials/Interview guides/Population
#> /tmp/RtmpkL5wR5/Materials/Request of data from
#> /tmp/RtmpkL5wR5/Materials/Literature review-design
#> /tmp/RtmpkL5wR5/Materials/Intervention materials
#> /tmp/RtmpkL5wR5/Materials/Randomizing participants
#> /tmp/RtmpkL5wR5/Materials/Chapter overviews
#> /tmp/RtmpkL5wR5/Literature
#> /tmp/RtmpkL5wR5/Literature/Topic has policy relevance
#> /tmp/RtmpkL5wR5/Literature/Pure theory and framework
#> /tmp/RtmpkL5wR5/Literature/Similar empirical studies
#> /tmp/RtmpkL5wR5/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpkL5wR5/Literature/Relevant analytic methodology
#> /tmp/RtmpkL5wR5/Literature/Unprocessed (remove from here)
#> /tmp/RtmpkL5wR5/Data
#> /tmp/RtmpkL5wR5/Data/Population data
#> /tmp/RtmpkL5wR5/Data/Population data/Codebook
#> /tmp/RtmpkL5wR5/Data/Sampling frame
#> /tmp/RtmpkL5wR5/Data/Registry data
#> /tmp/RtmpkL5wR5/Data/Collected respondent lists
#> /tmp/RtmpkL5wR5/Data/Respondent list for survey system
#> /tmp/RtmpkL5wR5/Data/Downloaded response data
#> /tmp/RtmpkL5wR5/Data/Downloaded response data/Codebook
#> /tmp/RtmpkL5wR5/Data/Qualitative data
#> /tmp/RtmpkL5wR5/Data/Qualitative data/Interview recordings
#> /tmp/RtmpkL5wR5/Data/Qualitative data/Observational notes
#> /tmp/RtmpkL5wR5/Data/Text corpus
#> /tmp/RtmpkL5wR5/Data/PDF-reports
#> /tmp/RtmpkL5wR5/Data/Prepared data
#> /tmp/RtmpkL5wR5/Data/Prepared data/Codebooks
#> /tmp/RtmpkL5wR5/Saros_SSN
#> /tmp/RtmpkL5wR5/Saros_SSN/Scripts
#> /tmp/RtmpkL5wR5/Saros_SSN/Resources
#> /tmp/RtmpkL5wR5/Saros_SSN/Draft generations
#> /tmp/RtmpkL5wR5/Saros_SSN/Draft generations/main
#> /tmp/RtmpkL5wR5/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpkL5wR5/Saros_SSN/Drafts in editing
#> /tmp/RtmpkL5wR5/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpkL5wR5/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpkL5wR5/Saros_SSN/Completed drafts
#> /tmp/RtmpkL5wR5/Saros_SSN/Completed drafts/main
#> /tmp/RtmpkL5wR5/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpkL5wR5/Publications
#> /tmp/RtmpkL5wR5/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpkL5wR5/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpkL5wR5/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpkL5wR5/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpkL5wR5/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpkL5wR5/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpkL5wR5/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpkL5wR5/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpkL5wR5/Outreach
#> /tmp/RtmpkL5wR5/Outreach/Research conference presentation
#> /tmp/RtmpkL5wR5/Outreach/Research conference poster
#> /tmp/RtmpkL5wR5/Outreach/Stakeholders and reference group
#> /tmp/RtmpkL5wR5/Outreach/Stakeholders' communication channels
#> /tmp/RtmpkL5wR5/Outreach/Practitioners and special interest channels
#> /tmp/RtmpkL5wR5/Outreach/Public through mass media channels
#> /tmp/RtmpkL5wR5/Other
```
