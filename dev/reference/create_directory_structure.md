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
#> /tmp/Rtmp5ccnIe/Administration
#> /tmp/Rtmp5ccnIe/Administration/Application
#> /tmp/Rtmp5ccnIe/Administration/Application/Call
#> /tmp/Rtmp5ccnIe/Administration/Application/Formalities
#> /tmp/Rtmp5ccnIe/Administration/Application/CVs
#> /tmp/Rtmp5ccnIe/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp5ccnIe/Administration/Application/Application
#> /tmp/Rtmp5ccnIe/Administration/Application/Pre-analysis
#> /tmp/Rtmp5ccnIe/Administration/Application/For submission
#> /tmp/Rtmp5ccnIe/Administration/Budget
#> /tmp/Rtmp5ccnIe/Administration/Contracts and agreements
#> /tmp/Rtmp5ccnIe/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp5ccnIe/Administration/Status reports
#> /tmp/Rtmp5ccnIe/Administration/Logo and graphical materials
#> /tmp/Rtmp5ccnIe/Administration/Internal meetings
#> /tmp/Rtmp5ccnIe/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp5ccnIe/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp5ccnIe/Administration/Internal meetings/Minutes
#> /tmp/Rtmp5ccnIe/Materials
#> /tmp/Rtmp5ccnIe/Materials/Overall planning
#> /tmp/Rtmp5ccnIe/Materials/Consent form
#> /tmp/Rtmp5ccnIe/Materials/Ethical-GDPR approval
#> /tmp/Rtmp5ccnIe/Materials/Survey questionnaires
#> /tmp/Rtmp5ccnIe/Materials/Interview guides
#> /tmp/Rtmp5ccnIe/Materials/Interview guides/Staff
#> /tmp/Rtmp5ccnIe/Materials/Interview guides/Pupils
#> /tmp/Rtmp5ccnIe/Materials/Interview guides/Parents
#> /tmp/Rtmp5ccnIe/Materials/Interview guides/Researchers
#> /tmp/Rtmp5ccnIe/Materials/Interview guides/Leaders
#> /tmp/Rtmp5ccnIe/Materials/Interview guides/Teachers
#> /tmp/Rtmp5ccnIe/Materials/Interview guides/Principals
#> /tmp/Rtmp5ccnIe/Materials/Interview guides/Students
#> /tmp/Rtmp5ccnIe/Materials/Interview guides/Population
#> /tmp/Rtmp5ccnIe/Materials/Request of data from
#> /tmp/Rtmp5ccnIe/Materials/Literature review-design
#> /tmp/Rtmp5ccnIe/Materials/Intervention materials
#> /tmp/Rtmp5ccnIe/Materials/Randomizing participants
#> /tmp/Rtmp5ccnIe/Materials/Chapter overviews
#> /tmp/Rtmp5ccnIe/Literature
#> /tmp/Rtmp5ccnIe/Literature/Topic has policy relevance
#> /tmp/Rtmp5ccnIe/Literature/Pure theory and framework
#> /tmp/Rtmp5ccnIe/Literature/Similar empirical studies
#> /tmp/Rtmp5ccnIe/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp5ccnIe/Literature/Relevant analytic methodology
#> /tmp/Rtmp5ccnIe/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp5ccnIe/Data
#> /tmp/Rtmp5ccnIe/Data/Population data
#> /tmp/Rtmp5ccnIe/Data/Population data/Codebook
#> /tmp/Rtmp5ccnIe/Data/Sampling frame
#> /tmp/Rtmp5ccnIe/Data/Registry data
#> /tmp/Rtmp5ccnIe/Data/Collected respondent lists
#> /tmp/Rtmp5ccnIe/Data/Respondent list for survey system
#> /tmp/Rtmp5ccnIe/Data/Downloaded response data
#> /tmp/Rtmp5ccnIe/Data/Downloaded response data/Codebook
#> /tmp/Rtmp5ccnIe/Data/Qualitative data
#> /tmp/Rtmp5ccnIe/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp5ccnIe/Data/Qualitative data/Observational notes
#> /tmp/Rtmp5ccnIe/Data/Text corpus
#> /tmp/Rtmp5ccnIe/Data/PDF-reports
#> /tmp/Rtmp5ccnIe/Data/Prepared data
#> /tmp/Rtmp5ccnIe/Data/Prepared data/Codebooks
#> /tmp/Rtmp5ccnIe/Saros_SSN
#> /tmp/Rtmp5ccnIe/Saros_SSN/Scripts
#> /tmp/Rtmp5ccnIe/Saros_SSN/Resources
#> /tmp/Rtmp5ccnIe/Saros_SSN/Draft generations
#> /tmp/Rtmp5ccnIe/Saros_SSN/Draft generations/main
#> /tmp/Rtmp5ccnIe/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp5ccnIe/Saros_SSN/Drafts in editing
#> /tmp/Rtmp5ccnIe/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp5ccnIe/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp5ccnIe/Saros_SSN/Completed drafts
#> /tmp/Rtmp5ccnIe/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp5ccnIe/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp5ccnIe/Publications
#> /tmp/Rtmp5ccnIe/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp5ccnIe/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp5ccnIe/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp5ccnIe/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp5ccnIe/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp5ccnIe/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp5ccnIe/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp5ccnIe/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp5ccnIe/Outreach
#> /tmp/Rtmp5ccnIe/Outreach/Research conference presentation
#> /tmp/Rtmp5ccnIe/Outreach/Research conference poster
#> /tmp/Rtmp5ccnIe/Outreach/Stakeholders and reference group
#> /tmp/Rtmp5ccnIe/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp5ccnIe/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp5ccnIe/Outreach/Public through mass media channels
#> /tmp/Rtmp5ccnIe/Other
```
