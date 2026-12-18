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
#> /tmp/RtmpwdYKgf/Administration
#> /tmp/RtmpwdYKgf/Administration/Application
#> /tmp/RtmpwdYKgf/Administration/Application/Call
#> /tmp/RtmpwdYKgf/Administration/Application/Formalities
#> /tmp/RtmpwdYKgf/Administration/Application/CVs
#> /tmp/RtmpwdYKgf/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpwdYKgf/Administration/Application/Application
#> /tmp/RtmpwdYKgf/Administration/Application/Pre-analysis
#> /tmp/RtmpwdYKgf/Administration/Application/For submission
#> /tmp/RtmpwdYKgf/Administration/Budget
#> /tmp/RtmpwdYKgf/Administration/Contracts and agreements
#> /tmp/RtmpwdYKgf/Administration/Invoices, accounting and receipts
#> /tmp/RtmpwdYKgf/Administration/Status reports
#> /tmp/RtmpwdYKgf/Administration/Logo and graphical materials
#> /tmp/RtmpwdYKgf/Administration/Internal meetings
#> /tmp/RtmpwdYKgf/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpwdYKgf/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpwdYKgf/Administration/Internal meetings/Minutes
#> /tmp/RtmpwdYKgf/Materials
#> /tmp/RtmpwdYKgf/Materials/Overall planning
#> /tmp/RtmpwdYKgf/Materials/Consent form
#> /tmp/RtmpwdYKgf/Materials/Ethical-GDPR approval
#> /tmp/RtmpwdYKgf/Materials/Survey questionnaires
#> /tmp/RtmpwdYKgf/Materials/Interview guides
#> /tmp/RtmpwdYKgf/Materials/Interview guides/Staff
#> /tmp/RtmpwdYKgf/Materials/Interview guides/Pupils
#> /tmp/RtmpwdYKgf/Materials/Interview guides/Parents
#> /tmp/RtmpwdYKgf/Materials/Interview guides/Researchers
#> /tmp/RtmpwdYKgf/Materials/Interview guides/Leaders
#> /tmp/RtmpwdYKgf/Materials/Interview guides/Teachers
#> /tmp/RtmpwdYKgf/Materials/Interview guides/Principals
#> /tmp/RtmpwdYKgf/Materials/Interview guides/Students
#> /tmp/RtmpwdYKgf/Materials/Interview guides/Population
#> /tmp/RtmpwdYKgf/Materials/Request of data from
#> /tmp/RtmpwdYKgf/Materials/Literature review-design
#> /tmp/RtmpwdYKgf/Materials/Intervention materials
#> /tmp/RtmpwdYKgf/Materials/Randomizing participants
#> /tmp/RtmpwdYKgf/Materials/Chapter overviews
#> /tmp/RtmpwdYKgf/Literature
#> /tmp/RtmpwdYKgf/Literature/Topic has policy relevance
#> /tmp/RtmpwdYKgf/Literature/Pure theory and framework
#> /tmp/RtmpwdYKgf/Literature/Similar empirical studies
#> /tmp/RtmpwdYKgf/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpwdYKgf/Literature/Relevant analytic methodology
#> /tmp/RtmpwdYKgf/Literature/Unprocessed (remove from here)
#> /tmp/RtmpwdYKgf/Data
#> /tmp/RtmpwdYKgf/Data/Population data
#> /tmp/RtmpwdYKgf/Data/Population data/Codebook
#> /tmp/RtmpwdYKgf/Data/Sampling frame
#> /tmp/RtmpwdYKgf/Data/Registry data
#> /tmp/RtmpwdYKgf/Data/Collected respondent lists
#> /tmp/RtmpwdYKgf/Data/Respondent list for survey system
#> /tmp/RtmpwdYKgf/Data/Downloaded response data
#> /tmp/RtmpwdYKgf/Data/Downloaded response data/Codebook
#> /tmp/RtmpwdYKgf/Data/Qualitative data
#> /tmp/RtmpwdYKgf/Data/Qualitative data/Interview recordings
#> /tmp/RtmpwdYKgf/Data/Qualitative data/Observational notes
#> /tmp/RtmpwdYKgf/Data/Text corpus
#> /tmp/RtmpwdYKgf/Data/PDF-reports
#> /tmp/RtmpwdYKgf/Data/Prepared data
#> /tmp/RtmpwdYKgf/Data/Prepared data/Codebooks
#> /tmp/RtmpwdYKgf/Saros_SSN
#> /tmp/RtmpwdYKgf/Saros_SSN/Scripts
#> /tmp/RtmpwdYKgf/Saros_SSN/Resources
#> /tmp/RtmpwdYKgf/Saros_SSN/Draft generations
#> /tmp/RtmpwdYKgf/Saros_SSN/Draft generations/main
#> /tmp/RtmpwdYKgf/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpwdYKgf/Saros_SSN/Drafts in editing
#> /tmp/RtmpwdYKgf/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpwdYKgf/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpwdYKgf/Saros_SSN/Completed drafts
#> /tmp/RtmpwdYKgf/Saros_SSN/Completed drafts/main
#> /tmp/RtmpwdYKgf/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpwdYKgf/Publications
#> /tmp/RtmpwdYKgf/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpwdYKgf/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpwdYKgf/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpwdYKgf/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpwdYKgf/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpwdYKgf/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpwdYKgf/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpwdYKgf/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpwdYKgf/Outreach
#> /tmp/RtmpwdYKgf/Outreach/Research conference presentation
#> /tmp/RtmpwdYKgf/Outreach/Research conference poster
#> /tmp/RtmpwdYKgf/Outreach/Stakeholders and reference group
#> /tmp/RtmpwdYKgf/Outreach/Stakeholders' communication channels
#> /tmp/RtmpwdYKgf/Outreach/Practitioners and special interest channels
#> /tmp/RtmpwdYKgf/Outreach/Public through mass media channels
#> /tmp/RtmpwdYKgf/Other
```
