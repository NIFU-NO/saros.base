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
#> /tmp/RtmpW8mVpW/Administration
#> /tmp/RtmpW8mVpW/Administration/Application
#> /tmp/RtmpW8mVpW/Administration/Application/Call
#> /tmp/RtmpW8mVpW/Administration/Application/Formalities
#> /tmp/RtmpW8mVpW/Administration/Application/CVs
#> /tmp/RtmpW8mVpW/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpW8mVpW/Administration/Application/Application
#> /tmp/RtmpW8mVpW/Administration/Application/Pre-analysis
#> /tmp/RtmpW8mVpW/Administration/Application/For submission
#> /tmp/RtmpW8mVpW/Administration/Budget
#> /tmp/RtmpW8mVpW/Administration/Contracts and agreements
#> /tmp/RtmpW8mVpW/Administration/Invoices, accounting and receipts
#> /tmp/RtmpW8mVpW/Administration/Status reports
#> /tmp/RtmpW8mVpW/Administration/Logo and graphical materials
#> /tmp/RtmpW8mVpW/Administration/Internal meetings
#> /tmp/RtmpW8mVpW/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpW8mVpW/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpW8mVpW/Administration/Internal meetings/Minutes
#> /tmp/RtmpW8mVpW/Materials
#> /tmp/RtmpW8mVpW/Materials/Overall planning
#> /tmp/RtmpW8mVpW/Materials/Consent form
#> /tmp/RtmpW8mVpW/Materials/Ethical-GDPR approval
#> /tmp/RtmpW8mVpW/Materials/Survey questionnaires
#> /tmp/RtmpW8mVpW/Materials/Interview guides
#> /tmp/RtmpW8mVpW/Materials/Interview guides/Staff
#> /tmp/RtmpW8mVpW/Materials/Interview guides/Pupils
#> /tmp/RtmpW8mVpW/Materials/Interview guides/Parents
#> /tmp/RtmpW8mVpW/Materials/Interview guides/Researchers
#> /tmp/RtmpW8mVpW/Materials/Interview guides/Leaders
#> /tmp/RtmpW8mVpW/Materials/Interview guides/Teachers
#> /tmp/RtmpW8mVpW/Materials/Interview guides/Principals
#> /tmp/RtmpW8mVpW/Materials/Interview guides/Students
#> /tmp/RtmpW8mVpW/Materials/Interview guides/Population
#> /tmp/RtmpW8mVpW/Materials/Request of data from
#> /tmp/RtmpW8mVpW/Materials/Literature review-design
#> /tmp/RtmpW8mVpW/Materials/Intervention materials
#> /tmp/RtmpW8mVpW/Materials/Randomizing participants
#> /tmp/RtmpW8mVpW/Materials/Chapter overviews
#> /tmp/RtmpW8mVpW/Literature
#> /tmp/RtmpW8mVpW/Literature/Topic has policy relevance
#> /tmp/RtmpW8mVpW/Literature/Pure theory and framework
#> /tmp/RtmpW8mVpW/Literature/Similar empirical studies
#> /tmp/RtmpW8mVpW/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpW8mVpW/Literature/Relevant analytic methodology
#> /tmp/RtmpW8mVpW/Literature/Unprocessed (remove from here)
#> /tmp/RtmpW8mVpW/Data
#> /tmp/RtmpW8mVpW/Data/Population data
#> /tmp/RtmpW8mVpW/Data/Population data/Codebook
#> /tmp/RtmpW8mVpW/Data/Sampling frame
#> /tmp/RtmpW8mVpW/Data/Registry data
#> /tmp/RtmpW8mVpW/Data/Collected respondent lists
#> /tmp/RtmpW8mVpW/Data/Respondent list for survey system
#> /tmp/RtmpW8mVpW/Data/Downloaded response data
#> /tmp/RtmpW8mVpW/Data/Downloaded response data/Codebook
#> /tmp/RtmpW8mVpW/Data/Qualitative data
#> /tmp/RtmpW8mVpW/Data/Qualitative data/Interview recordings
#> /tmp/RtmpW8mVpW/Data/Qualitative data/Observational notes
#> /tmp/RtmpW8mVpW/Data/Text corpus
#> /tmp/RtmpW8mVpW/Data/PDF-reports
#> /tmp/RtmpW8mVpW/Data/Prepared data
#> /tmp/RtmpW8mVpW/Data/Prepared data/Codebooks
#> /tmp/RtmpW8mVpW/Saros_SSN
#> /tmp/RtmpW8mVpW/Saros_SSN/Scripts
#> /tmp/RtmpW8mVpW/Saros_SSN/Resources
#> /tmp/RtmpW8mVpW/Saros_SSN/Draft generations
#> /tmp/RtmpW8mVpW/Saros_SSN/Draft generations/main
#> /tmp/RtmpW8mVpW/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpW8mVpW/Saros_SSN/Drafts in editing
#> /tmp/RtmpW8mVpW/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpW8mVpW/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpW8mVpW/Saros_SSN/Completed drafts
#> /tmp/RtmpW8mVpW/Saros_SSN/Completed drafts/main
#> /tmp/RtmpW8mVpW/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpW8mVpW/Publications
#> /tmp/RtmpW8mVpW/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpW8mVpW/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpW8mVpW/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpW8mVpW/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpW8mVpW/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpW8mVpW/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpW8mVpW/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpW8mVpW/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpW8mVpW/Outreach
#> /tmp/RtmpW8mVpW/Outreach/Research conference presentation
#> /tmp/RtmpW8mVpW/Outreach/Research conference poster
#> /tmp/RtmpW8mVpW/Outreach/Stakeholders and reference group
#> /tmp/RtmpW8mVpW/Outreach/Stakeholders' communication channels
#> /tmp/RtmpW8mVpW/Outreach/Practitioners and special interest channels
#> /tmp/RtmpW8mVpW/Outreach/Public through mass media channels
#> /tmp/RtmpW8mVpW/Other
```
