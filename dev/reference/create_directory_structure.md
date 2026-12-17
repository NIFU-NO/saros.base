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
#> /tmp/RtmpJVByrH/Administration
#> /tmp/RtmpJVByrH/Administration/Application
#> /tmp/RtmpJVByrH/Administration/Application/Call
#> /tmp/RtmpJVByrH/Administration/Application/Formalities
#> /tmp/RtmpJVByrH/Administration/Application/CVs
#> /tmp/RtmpJVByrH/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpJVByrH/Administration/Application/Application
#> /tmp/RtmpJVByrH/Administration/Application/Pre-analysis
#> /tmp/RtmpJVByrH/Administration/Application/For submission
#> /tmp/RtmpJVByrH/Administration/Budget
#> /tmp/RtmpJVByrH/Administration/Contracts and agreements
#> /tmp/RtmpJVByrH/Administration/Invoices, accounting and receipts
#> /tmp/RtmpJVByrH/Administration/Status reports
#> /tmp/RtmpJVByrH/Administration/Logo and graphical materials
#> /tmp/RtmpJVByrH/Administration/Internal meetings
#> /tmp/RtmpJVByrH/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpJVByrH/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpJVByrH/Administration/Internal meetings/Minutes
#> /tmp/RtmpJVByrH/Materials
#> /tmp/RtmpJVByrH/Materials/Overall planning
#> /tmp/RtmpJVByrH/Materials/Consent form
#> /tmp/RtmpJVByrH/Materials/Ethical-GDPR approval
#> /tmp/RtmpJVByrH/Materials/Survey questionnaires
#> /tmp/RtmpJVByrH/Materials/Interview guides
#> /tmp/RtmpJVByrH/Materials/Interview guides/Staff
#> /tmp/RtmpJVByrH/Materials/Interview guides/Pupils
#> /tmp/RtmpJVByrH/Materials/Interview guides/Parents
#> /tmp/RtmpJVByrH/Materials/Interview guides/Researchers
#> /tmp/RtmpJVByrH/Materials/Interview guides/Leaders
#> /tmp/RtmpJVByrH/Materials/Interview guides/Teachers
#> /tmp/RtmpJVByrH/Materials/Interview guides/Principals
#> /tmp/RtmpJVByrH/Materials/Interview guides/Students
#> /tmp/RtmpJVByrH/Materials/Interview guides/Population
#> /tmp/RtmpJVByrH/Materials/Request of data from
#> /tmp/RtmpJVByrH/Materials/Literature review-design
#> /tmp/RtmpJVByrH/Materials/Intervention materials
#> /tmp/RtmpJVByrH/Materials/Randomizing participants
#> /tmp/RtmpJVByrH/Materials/Chapter overviews
#> /tmp/RtmpJVByrH/Literature
#> /tmp/RtmpJVByrH/Literature/Topic has policy relevance
#> /tmp/RtmpJVByrH/Literature/Pure theory and framework
#> /tmp/RtmpJVByrH/Literature/Similar empirical studies
#> /tmp/RtmpJVByrH/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpJVByrH/Literature/Relevant analytic methodology
#> /tmp/RtmpJVByrH/Literature/Unprocessed (remove from here)
#> /tmp/RtmpJVByrH/Data
#> /tmp/RtmpJVByrH/Data/Population data
#> /tmp/RtmpJVByrH/Data/Population data/Codebook
#> /tmp/RtmpJVByrH/Data/Sampling frame
#> /tmp/RtmpJVByrH/Data/Registry data
#> /tmp/RtmpJVByrH/Data/Collected respondent lists
#> /tmp/RtmpJVByrH/Data/Respondent list for survey system
#> /tmp/RtmpJVByrH/Data/Downloaded response data
#> /tmp/RtmpJVByrH/Data/Downloaded response data/Codebook
#> /tmp/RtmpJVByrH/Data/Qualitative data
#> /tmp/RtmpJVByrH/Data/Qualitative data/Interview recordings
#> /tmp/RtmpJVByrH/Data/Qualitative data/Observational notes
#> /tmp/RtmpJVByrH/Data/Text corpus
#> /tmp/RtmpJVByrH/Data/PDF-reports
#> /tmp/RtmpJVByrH/Data/Prepared data
#> /tmp/RtmpJVByrH/Data/Prepared data/Codebooks
#> /tmp/RtmpJVByrH/Saros_SSN
#> /tmp/RtmpJVByrH/Saros_SSN/Scripts
#> /tmp/RtmpJVByrH/Saros_SSN/Resources
#> /tmp/RtmpJVByrH/Saros_SSN/Draft generations
#> /tmp/RtmpJVByrH/Saros_SSN/Draft generations/main
#> /tmp/RtmpJVByrH/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpJVByrH/Saros_SSN/Drafts in editing
#> /tmp/RtmpJVByrH/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpJVByrH/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpJVByrH/Saros_SSN/Completed drafts
#> /tmp/RtmpJVByrH/Saros_SSN/Completed drafts/main
#> /tmp/RtmpJVByrH/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpJVByrH/Publications
#> /tmp/RtmpJVByrH/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpJVByrH/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpJVByrH/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpJVByrH/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpJVByrH/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpJVByrH/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpJVByrH/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpJVByrH/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpJVByrH/Outreach
#> /tmp/RtmpJVByrH/Outreach/Research conference presentation
#> /tmp/RtmpJVByrH/Outreach/Research conference poster
#> /tmp/RtmpJVByrH/Outreach/Stakeholders and reference group
#> /tmp/RtmpJVByrH/Outreach/Stakeholders' communication channels
#> /tmp/RtmpJVByrH/Outreach/Practitioners and special interest channels
#> /tmp/RtmpJVByrH/Outreach/Public through mass media channels
#> /tmp/RtmpJVByrH/Other
```
