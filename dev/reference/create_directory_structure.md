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
#> /tmp/RtmpXpAVtM/Administration
#> /tmp/RtmpXpAVtM/Administration/Application
#> /tmp/RtmpXpAVtM/Administration/Application/Call
#> /tmp/RtmpXpAVtM/Administration/Application/Formalities
#> /tmp/RtmpXpAVtM/Administration/Application/CVs
#> /tmp/RtmpXpAVtM/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpXpAVtM/Administration/Application/Application
#> /tmp/RtmpXpAVtM/Administration/Application/Pre-analysis
#> /tmp/RtmpXpAVtM/Administration/Application/For submission
#> /tmp/RtmpXpAVtM/Administration/Budget
#> /tmp/RtmpXpAVtM/Administration/Contracts and agreements
#> /tmp/RtmpXpAVtM/Administration/Invoices, accounting and receipts
#> /tmp/RtmpXpAVtM/Administration/Status reports
#> /tmp/RtmpXpAVtM/Administration/Logo and graphical materials
#> /tmp/RtmpXpAVtM/Administration/Internal meetings
#> /tmp/RtmpXpAVtM/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpXpAVtM/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpXpAVtM/Administration/Internal meetings/Minutes
#> /tmp/RtmpXpAVtM/Materials
#> /tmp/RtmpXpAVtM/Materials/Overall planning
#> /tmp/RtmpXpAVtM/Materials/Consent form
#> /tmp/RtmpXpAVtM/Materials/Ethical-GDPR approval
#> /tmp/RtmpXpAVtM/Materials/Survey questionnaires
#> /tmp/RtmpXpAVtM/Materials/Interview guides
#> /tmp/RtmpXpAVtM/Materials/Interview guides/Staff
#> /tmp/RtmpXpAVtM/Materials/Interview guides/Pupils
#> /tmp/RtmpXpAVtM/Materials/Interview guides/Parents
#> /tmp/RtmpXpAVtM/Materials/Interview guides/Researchers
#> /tmp/RtmpXpAVtM/Materials/Interview guides/Leaders
#> /tmp/RtmpXpAVtM/Materials/Interview guides/Teachers
#> /tmp/RtmpXpAVtM/Materials/Interview guides/Principals
#> /tmp/RtmpXpAVtM/Materials/Interview guides/Students
#> /tmp/RtmpXpAVtM/Materials/Interview guides/Population
#> /tmp/RtmpXpAVtM/Materials/Request of data from
#> /tmp/RtmpXpAVtM/Materials/Literature review-design
#> /tmp/RtmpXpAVtM/Materials/Intervention materials
#> /tmp/RtmpXpAVtM/Materials/Randomizing participants
#> /tmp/RtmpXpAVtM/Materials/Chapter overviews
#> /tmp/RtmpXpAVtM/Literature
#> /tmp/RtmpXpAVtM/Literature/Topic has policy relevance
#> /tmp/RtmpXpAVtM/Literature/Pure theory and framework
#> /tmp/RtmpXpAVtM/Literature/Similar empirical studies
#> /tmp/RtmpXpAVtM/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpXpAVtM/Literature/Relevant analytic methodology
#> /tmp/RtmpXpAVtM/Literature/Unprocessed (remove from here)
#> /tmp/RtmpXpAVtM/Data
#> /tmp/RtmpXpAVtM/Data/Population data
#> /tmp/RtmpXpAVtM/Data/Population data/Codebook
#> /tmp/RtmpXpAVtM/Data/Sampling frame
#> /tmp/RtmpXpAVtM/Data/Registry data
#> /tmp/RtmpXpAVtM/Data/Collected respondent lists
#> /tmp/RtmpXpAVtM/Data/Respondent list for survey system
#> /tmp/RtmpXpAVtM/Data/Downloaded response data
#> /tmp/RtmpXpAVtM/Data/Downloaded response data/Codebook
#> /tmp/RtmpXpAVtM/Data/Qualitative data
#> /tmp/RtmpXpAVtM/Data/Qualitative data/Interview recordings
#> /tmp/RtmpXpAVtM/Data/Qualitative data/Observational notes
#> /tmp/RtmpXpAVtM/Data/Text corpus
#> /tmp/RtmpXpAVtM/Data/PDF-reports
#> /tmp/RtmpXpAVtM/Data/Prepared data
#> /tmp/RtmpXpAVtM/Data/Prepared data/Codebooks
#> /tmp/RtmpXpAVtM/Saros_SSN
#> /tmp/RtmpXpAVtM/Saros_SSN/Scripts
#> /tmp/RtmpXpAVtM/Saros_SSN/Resources
#> /tmp/RtmpXpAVtM/Saros_SSN/Draft generations
#> /tmp/RtmpXpAVtM/Saros_SSN/Draft generations/main
#> /tmp/RtmpXpAVtM/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpXpAVtM/Saros_SSN/Drafts in editing
#> /tmp/RtmpXpAVtM/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpXpAVtM/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpXpAVtM/Saros_SSN/Completed drafts
#> /tmp/RtmpXpAVtM/Saros_SSN/Completed drafts/main
#> /tmp/RtmpXpAVtM/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpXpAVtM/Publications
#> /tmp/RtmpXpAVtM/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpXpAVtM/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpXpAVtM/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpXpAVtM/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpXpAVtM/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpXpAVtM/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpXpAVtM/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpXpAVtM/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpXpAVtM/Outreach
#> /tmp/RtmpXpAVtM/Outreach/Research conference presentation
#> /tmp/RtmpXpAVtM/Outreach/Research conference poster
#> /tmp/RtmpXpAVtM/Outreach/Stakeholders and reference group
#> /tmp/RtmpXpAVtM/Outreach/Stakeholders' communication channels
#> /tmp/RtmpXpAVtM/Outreach/Practitioners and special interest channels
#> /tmp/RtmpXpAVtM/Outreach/Public through mass media channels
#> /tmp/RtmpXpAVtM/Other
```
