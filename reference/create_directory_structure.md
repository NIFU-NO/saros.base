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
#> /tmp/Rtmp30gYKe/Administration
#> /tmp/Rtmp30gYKe/Administration/Application
#> /tmp/Rtmp30gYKe/Administration/Application/Call
#> /tmp/Rtmp30gYKe/Administration/Application/Formalities
#> /tmp/Rtmp30gYKe/Administration/Application/CVs
#> /tmp/Rtmp30gYKe/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp30gYKe/Administration/Application/Application
#> /tmp/Rtmp30gYKe/Administration/Application/Pre-analysis
#> /tmp/Rtmp30gYKe/Administration/Application/For submission
#> /tmp/Rtmp30gYKe/Administration/Budget
#> /tmp/Rtmp30gYKe/Administration/Contracts and agreements
#> /tmp/Rtmp30gYKe/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp30gYKe/Administration/Status reports
#> /tmp/Rtmp30gYKe/Administration/Logo and graphical materials
#> /tmp/Rtmp30gYKe/Administration/Internal meetings
#> /tmp/Rtmp30gYKe/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp30gYKe/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp30gYKe/Administration/Internal meetings/Minutes
#> /tmp/Rtmp30gYKe/Materials
#> /tmp/Rtmp30gYKe/Materials/Overall planning
#> /tmp/Rtmp30gYKe/Materials/Consent form
#> /tmp/Rtmp30gYKe/Materials/Ethical-GDPR approval
#> /tmp/Rtmp30gYKe/Materials/Survey questionnaires
#> /tmp/Rtmp30gYKe/Materials/Interview guides
#> /tmp/Rtmp30gYKe/Materials/Interview guides/Staff
#> /tmp/Rtmp30gYKe/Materials/Interview guides/Pupils
#> /tmp/Rtmp30gYKe/Materials/Interview guides/Parents
#> /tmp/Rtmp30gYKe/Materials/Interview guides/Researchers
#> /tmp/Rtmp30gYKe/Materials/Interview guides/Leaders
#> /tmp/Rtmp30gYKe/Materials/Interview guides/Teachers
#> /tmp/Rtmp30gYKe/Materials/Interview guides/Principals
#> /tmp/Rtmp30gYKe/Materials/Interview guides/Students
#> /tmp/Rtmp30gYKe/Materials/Interview guides/Population
#> /tmp/Rtmp30gYKe/Materials/Request of data from
#> /tmp/Rtmp30gYKe/Materials/Literature review-design
#> /tmp/Rtmp30gYKe/Materials/Intervention materials
#> /tmp/Rtmp30gYKe/Materials/Randomizing participants
#> /tmp/Rtmp30gYKe/Materials/Chapter overviews
#> /tmp/Rtmp30gYKe/Literature
#> /tmp/Rtmp30gYKe/Literature/Topic has policy relevance
#> /tmp/Rtmp30gYKe/Literature/Pure theory and framework
#> /tmp/Rtmp30gYKe/Literature/Similar empirical studies
#> /tmp/Rtmp30gYKe/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp30gYKe/Literature/Relevant analytic methodology
#> /tmp/Rtmp30gYKe/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp30gYKe/Data
#> /tmp/Rtmp30gYKe/Data/Population data
#> /tmp/Rtmp30gYKe/Data/Population data/Codebook
#> /tmp/Rtmp30gYKe/Data/Sampling frame
#> /tmp/Rtmp30gYKe/Data/Registry data
#> /tmp/Rtmp30gYKe/Data/Collected respondent lists
#> /tmp/Rtmp30gYKe/Data/Respondent list for survey system
#> /tmp/Rtmp30gYKe/Data/Downloaded response data
#> /tmp/Rtmp30gYKe/Data/Downloaded response data/Codebook
#> /tmp/Rtmp30gYKe/Data/Qualitative data
#> /tmp/Rtmp30gYKe/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp30gYKe/Data/Qualitative data/Observational notes
#> /tmp/Rtmp30gYKe/Data/Text corpus
#> /tmp/Rtmp30gYKe/Data/PDF-reports
#> /tmp/Rtmp30gYKe/Data/Prepared data
#> /tmp/Rtmp30gYKe/Data/Prepared data/Codebooks
#> /tmp/Rtmp30gYKe/Saros_SSN
#> /tmp/Rtmp30gYKe/Saros_SSN/Scripts
#> /tmp/Rtmp30gYKe/Saros_SSN/Resources
#> /tmp/Rtmp30gYKe/Saros_SSN/Draft generations
#> /tmp/Rtmp30gYKe/Saros_SSN/Draft generations/main
#> /tmp/Rtmp30gYKe/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp30gYKe/Saros_SSN/Drafts in editing
#> /tmp/Rtmp30gYKe/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp30gYKe/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp30gYKe/Saros_SSN/Completed drafts
#> /tmp/Rtmp30gYKe/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp30gYKe/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp30gYKe/Publications
#> /tmp/Rtmp30gYKe/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp30gYKe/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp30gYKe/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp30gYKe/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp30gYKe/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp30gYKe/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp30gYKe/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp30gYKe/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp30gYKe/Outreach
#> /tmp/Rtmp30gYKe/Outreach/Research conference presentation
#> /tmp/Rtmp30gYKe/Outreach/Research conference poster
#> /tmp/Rtmp30gYKe/Outreach/Stakeholders and reference group
#> /tmp/Rtmp30gYKe/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp30gYKe/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp30gYKe/Outreach/Public through mass media channels
#> /tmp/Rtmp30gYKe/Other
```
