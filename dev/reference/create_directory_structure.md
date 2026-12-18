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
#> /tmp/RtmpQGtNSK/Administration
#> /tmp/RtmpQGtNSK/Administration/Application
#> /tmp/RtmpQGtNSK/Administration/Application/Call
#> /tmp/RtmpQGtNSK/Administration/Application/Formalities
#> /tmp/RtmpQGtNSK/Administration/Application/CVs
#> /tmp/RtmpQGtNSK/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpQGtNSK/Administration/Application/Application
#> /tmp/RtmpQGtNSK/Administration/Application/Pre-analysis
#> /tmp/RtmpQGtNSK/Administration/Application/For submission
#> /tmp/RtmpQGtNSK/Administration/Budget
#> /tmp/RtmpQGtNSK/Administration/Contracts and agreements
#> /tmp/RtmpQGtNSK/Administration/Invoices, accounting and receipts
#> /tmp/RtmpQGtNSK/Administration/Status reports
#> /tmp/RtmpQGtNSK/Administration/Logo and graphical materials
#> /tmp/RtmpQGtNSK/Administration/Internal meetings
#> /tmp/RtmpQGtNSK/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpQGtNSK/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpQGtNSK/Administration/Internal meetings/Minutes
#> /tmp/RtmpQGtNSK/Materials
#> /tmp/RtmpQGtNSK/Materials/Overall planning
#> /tmp/RtmpQGtNSK/Materials/Consent form
#> /tmp/RtmpQGtNSK/Materials/Ethical-GDPR approval
#> /tmp/RtmpQGtNSK/Materials/Survey questionnaires
#> /tmp/RtmpQGtNSK/Materials/Interview guides
#> /tmp/RtmpQGtNSK/Materials/Interview guides/Staff
#> /tmp/RtmpQGtNSK/Materials/Interview guides/Pupils
#> /tmp/RtmpQGtNSK/Materials/Interview guides/Parents
#> /tmp/RtmpQGtNSK/Materials/Interview guides/Researchers
#> /tmp/RtmpQGtNSK/Materials/Interview guides/Leaders
#> /tmp/RtmpQGtNSK/Materials/Interview guides/Teachers
#> /tmp/RtmpQGtNSK/Materials/Interview guides/Principals
#> /tmp/RtmpQGtNSK/Materials/Interview guides/Students
#> /tmp/RtmpQGtNSK/Materials/Interview guides/Population
#> /tmp/RtmpQGtNSK/Materials/Request of data from
#> /tmp/RtmpQGtNSK/Materials/Literature review-design
#> /tmp/RtmpQGtNSK/Materials/Intervention materials
#> /tmp/RtmpQGtNSK/Materials/Randomizing participants
#> /tmp/RtmpQGtNSK/Materials/Chapter overviews
#> /tmp/RtmpQGtNSK/Literature
#> /tmp/RtmpQGtNSK/Literature/Topic has policy relevance
#> /tmp/RtmpQGtNSK/Literature/Pure theory and framework
#> /tmp/RtmpQGtNSK/Literature/Similar empirical studies
#> /tmp/RtmpQGtNSK/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpQGtNSK/Literature/Relevant analytic methodology
#> /tmp/RtmpQGtNSK/Literature/Unprocessed (remove from here)
#> /tmp/RtmpQGtNSK/Data
#> /tmp/RtmpQGtNSK/Data/Population data
#> /tmp/RtmpQGtNSK/Data/Population data/Codebook
#> /tmp/RtmpQGtNSK/Data/Sampling frame
#> /tmp/RtmpQGtNSK/Data/Registry data
#> /tmp/RtmpQGtNSK/Data/Collected respondent lists
#> /tmp/RtmpQGtNSK/Data/Respondent list for survey system
#> /tmp/RtmpQGtNSK/Data/Downloaded response data
#> /tmp/RtmpQGtNSK/Data/Downloaded response data/Codebook
#> /tmp/RtmpQGtNSK/Data/Qualitative data
#> /tmp/RtmpQGtNSK/Data/Qualitative data/Interview recordings
#> /tmp/RtmpQGtNSK/Data/Qualitative data/Observational notes
#> /tmp/RtmpQGtNSK/Data/Text corpus
#> /tmp/RtmpQGtNSK/Data/PDF-reports
#> /tmp/RtmpQGtNSK/Data/Prepared data
#> /tmp/RtmpQGtNSK/Data/Prepared data/Codebooks
#> /tmp/RtmpQGtNSK/Saros_SSN
#> /tmp/RtmpQGtNSK/Saros_SSN/Scripts
#> /tmp/RtmpQGtNSK/Saros_SSN/Resources
#> /tmp/RtmpQGtNSK/Saros_SSN/Draft generations
#> /tmp/RtmpQGtNSK/Saros_SSN/Draft generations/main
#> /tmp/RtmpQGtNSK/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpQGtNSK/Saros_SSN/Drafts in editing
#> /tmp/RtmpQGtNSK/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpQGtNSK/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpQGtNSK/Saros_SSN/Completed drafts
#> /tmp/RtmpQGtNSK/Saros_SSN/Completed drafts/main
#> /tmp/RtmpQGtNSK/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpQGtNSK/Publications
#> /tmp/RtmpQGtNSK/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpQGtNSK/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpQGtNSK/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpQGtNSK/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpQGtNSK/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpQGtNSK/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpQGtNSK/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpQGtNSK/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpQGtNSK/Outreach
#> /tmp/RtmpQGtNSK/Outreach/Research conference presentation
#> /tmp/RtmpQGtNSK/Outreach/Research conference poster
#> /tmp/RtmpQGtNSK/Outreach/Stakeholders and reference group
#> /tmp/RtmpQGtNSK/Outreach/Stakeholders' communication channels
#> /tmp/RtmpQGtNSK/Outreach/Practitioners and special interest channels
#> /tmp/RtmpQGtNSK/Outreach/Public through mass media channels
#> /tmp/RtmpQGtNSK/Other
```
