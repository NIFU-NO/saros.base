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
#> /tmp/RtmpUGNPtF/Administration
#> /tmp/RtmpUGNPtF/Administration/Application
#> /tmp/RtmpUGNPtF/Administration/Application/Call
#> /tmp/RtmpUGNPtF/Administration/Application/Formalities
#> /tmp/RtmpUGNPtF/Administration/Application/CVs
#> /tmp/RtmpUGNPtF/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpUGNPtF/Administration/Application/Application
#> /tmp/RtmpUGNPtF/Administration/Application/Pre-analysis
#> /tmp/RtmpUGNPtF/Administration/Application/For submission
#> /tmp/RtmpUGNPtF/Administration/Budget
#> /tmp/RtmpUGNPtF/Administration/Contracts and agreements
#> /tmp/RtmpUGNPtF/Administration/Invoices, accounting and receipts
#> /tmp/RtmpUGNPtF/Administration/Status reports
#> /tmp/RtmpUGNPtF/Administration/Logo and graphical materials
#> /tmp/RtmpUGNPtF/Administration/Internal meetings
#> /tmp/RtmpUGNPtF/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpUGNPtF/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpUGNPtF/Administration/Internal meetings/Minutes
#> /tmp/RtmpUGNPtF/Materials
#> /tmp/RtmpUGNPtF/Materials/Overall planning
#> /tmp/RtmpUGNPtF/Materials/Consent form
#> /tmp/RtmpUGNPtF/Materials/Ethical-GDPR approval
#> /tmp/RtmpUGNPtF/Materials/Survey questionnaires
#> /tmp/RtmpUGNPtF/Materials/Interview guides
#> /tmp/RtmpUGNPtF/Materials/Interview guides/Staff
#> /tmp/RtmpUGNPtF/Materials/Interview guides/Pupils
#> /tmp/RtmpUGNPtF/Materials/Interview guides/Parents
#> /tmp/RtmpUGNPtF/Materials/Interview guides/Researchers
#> /tmp/RtmpUGNPtF/Materials/Interview guides/Leaders
#> /tmp/RtmpUGNPtF/Materials/Interview guides/Teachers
#> /tmp/RtmpUGNPtF/Materials/Interview guides/Principals
#> /tmp/RtmpUGNPtF/Materials/Interview guides/Students
#> /tmp/RtmpUGNPtF/Materials/Interview guides/Population
#> /tmp/RtmpUGNPtF/Materials/Request of data from
#> /tmp/RtmpUGNPtF/Materials/Literature review-design
#> /tmp/RtmpUGNPtF/Materials/Intervention materials
#> /tmp/RtmpUGNPtF/Materials/Randomizing participants
#> /tmp/RtmpUGNPtF/Materials/Chapter overviews
#> /tmp/RtmpUGNPtF/Literature
#> /tmp/RtmpUGNPtF/Literature/Topic has policy relevance
#> /tmp/RtmpUGNPtF/Literature/Pure theory and framework
#> /tmp/RtmpUGNPtF/Literature/Similar empirical studies
#> /tmp/RtmpUGNPtF/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpUGNPtF/Literature/Relevant analytic methodology
#> /tmp/RtmpUGNPtF/Literature/Unprocessed (remove from here)
#> /tmp/RtmpUGNPtF/Data
#> /tmp/RtmpUGNPtF/Data/Population data
#> /tmp/RtmpUGNPtF/Data/Population data/Codebook
#> /tmp/RtmpUGNPtF/Data/Sampling frame
#> /tmp/RtmpUGNPtF/Data/Registry data
#> /tmp/RtmpUGNPtF/Data/Collected respondent lists
#> /tmp/RtmpUGNPtF/Data/Respondent list for survey system
#> /tmp/RtmpUGNPtF/Data/Downloaded response data
#> /tmp/RtmpUGNPtF/Data/Downloaded response data/Codebook
#> /tmp/RtmpUGNPtF/Data/Qualitative data
#> /tmp/RtmpUGNPtF/Data/Qualitative data/Interview recordings
#> /tmp/RtmpUGNPtF/Data/Qualitative data/Observational notes
#> /tmp/RtmpUGNPtF/Data/Text corpus
#> /tmp/RtmpUGNPtF/Data/PDF-reports
#> /tmp/RtmpUGNPtF/Data/Prepared data
#> /tmp/RtmpUGNPtF/Data/Prepared data/Codebooks
#> /tmp/RtmpUGNPtF/Saros_SSN
#> /tmp/RtmpUGNPtF/Saros_SSN/Scripts
#> /tmp/RtmpUGNPtF/Saros_SSN/Resources
#> /tmp/RtmpUGNPtF/Saros_SSN/Draft generations
#> /tmp/RtmpUGNPtF/Saros_SSN/Draft generations/main
#> /tmp/RtmpUGNPtF/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpUGNPtF/Saros_SSN/Drafts in editing
#> /tmp/RtmpUGNPtF/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpUGNPtF/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpUGNPtF/Saros_SSN/Completed drafts
#> /tmp/RtmpUGNPtF/Saros_SSN/Completed drafts/main
#> /tmp/RtmpUGNPtF/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpUGNPtF/Publications
#> /tmp/RtmpUGNPtF/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpUGNPtF/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpUGNPtF/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpUGNPtF/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpUGNPtF/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpUGNPtF/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpUGNPtF/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpUGNPtF/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpUGNPtF/Outreach
#> /tmp/RtmpUGNPtF/Outreach/Research conference presentation
#> /tmp/RtmpUGNPtF/Outreach/Research conference poster
#> /tmp/RtmpUGNPtF/Outreach/Stakeholders and reference group
#> /tmp/RtmpUGNPtF/Outreach/Stakeholders' communication channels
#> /tmp/RtmpUGNPtF/Outreach/Practitioners and special interest channels
#> /tmp/RtmpUGNPtF/Outreach/Public through mass media channels
#> /tmp/RtmpUGNPtF/Other
```
