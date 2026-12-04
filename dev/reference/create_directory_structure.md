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
#> /tmp/RtmpyNMEp6/Administration
#> /tmp/RtmpyNMEp6/Administration/Application
#> /tmp/RtmpyNMEp6/Administration/Application/Call
#> /tmp/RtmpyNMEp6/Administration/Application/Formalities
#> /tmp/RtmpyNMEp6/Administration/Application/CVs
#> /tmp/RtmpyNMEp6/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpyNMEp6/Administration/Application/Application
#> /tmp/RtmpyNMEp6/Administration/Application/Pre-analysis
#> /tmp/RtmpyNMEp6/Administration/Application/For submission
#> /tmp/RtmpyNMEp6/Administration/Budget
#> /tmp/RtmpyNMEp6/Administration/Contracts and agreements
#> /tmp/RtmpyNMEp6/Administration/Invoices, accounting and receipts
#> /tmp/RtmpyNMEp6/Administration/Status reports
#> /tmp/RtmpyNMEp6/Administration/Logo and graphical materials
#> /tmp/RtmpyNMEp6/Administration/Internal meetings
#> /tmp/RtmpyNMEp6/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpyNMEp6/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpyNMEp6/Administration/Internal meetings/Minutes
#> /tmp/RtmpyNMEp6/Materials
#> /tmp/RtmpyNMEp6/Materials/Overall planning
#> /tmp/RtmpyNMEp6/Materials/Consent form
#> /tmp/RtmpyNMEp6/Materials/Ethical-GDPR approval
#> /tmp/RtmpyNMEp6/Materials/Survey questionnaires
#> /tmp/RtmpyNMEp6/Materials/Interview guides
#> /tmp/RtmpyNMEp6/Materials/Interview guides/Staff
#> /tmp/RtmpyNMEp6/Materials/Interview guides/Pupils
#> /tmp/RtmpyNMEp6/Materials/Interview guides/Parents
#> /tmp/RtmpyNMEp6/Materials/Interview guides/Researchers
#> /tmp/RtmpyNMEp6/Materials/Interview guides/Leaders
#> /tmp/RtmpyNMEp6/Materials/Interview guides/Teachers
#> /tmp/RtmpyNMEp6/Materials/Interview guides/Principals
#> /tmp/RtmpyNMEp6/Materials/Interview guides/Students
#> /tmp/RtmpyNMEp6/Materials/Interview guides/Population
#> /tmp/RtmpyNMEp6/Materials/Request of data from
#> /tmp/RtmpyNMEp6/Materials/Literature review-design
#> /tmp/RtmpyNMEp6/Materials/Intervention materials
#> /tmp/RtmpyNMEp6/Materials/Randomizing participants
#> /tmp/RtmpyNMEp6/Materials/Chapter overviews
#> /tmp/RtmpyNMEp6/Literature
#> /tmp/RtmpyNMEp6/Literature/Topic has policy relevance
#> /tmp/RtmpyNMEp6/Literature/Pure theory and framework
#> /tmp/RtmpyNMEp6/Literature/Similar empirical studies
#> /tmp/RtmpyNMEp6/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpyNMEp6/Literature/Relevant analytic methodology
#> /tmp/RtmpyNMEp6/Literature/Unprocessed (remove from here)
#> /tmp/RtmpyNMEp6/Data
#> /tmp/RtmpyNMEp6/Data/Population data
#> /tmp/RtmpyNMEp6/Data/Population data/Codebook
#> /tmp/RtmpyNMEp6/Data/Sampling frame
#> /tmp/RtmpyNMEp6/Data/Registry data
#> /tmp/RtmpyNMEp6/Data/Collected respondent lists
#> /tmp/RtmpyNMEp6/Data/Respondent list for survey system
#> /tmp/RtmpyNMEp6/Data/Downloaded response data
#> /tmp/RtmpyNMEp6/Data/Downloaded response data/Codebook
#> /tmp/RtmpyNMEp6/Data/Qualitative data
#> /tmp/RtmpyNMEp6/Data/Qualitative data/Interview recordings
#> /tmp/RtmpyNMEp6/Data/Qualitative data/Observational notes
#> /tmp/RtmpyNMEp6/Data/Text corpus
#> /tmp/RtmpyNMEp6/Data/PDF-reports
#> /tmp/RtmpyNMEp6/Data/Prepared data
#> /tmp/RtmpyNMEp6/Data/Prepared data/Codebooks
#> /tmp/RtmpyNMEp6/Saros_SSN
#> /tmp/RtmpyNMEp6/Saros_SSN/Scripts
#> /tmp/RtmpyNMEp6/Saros_SSN/Resources
#> /tmp/RtmpyNMEp6/Saros_SSN/Draft generations
#> /tmp/RtmpyNMEp6/Saros_SSN/Draft generations/main
#> /tmp/RtmpyNMEp6/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpyNMEp6/Saros_SSN/Drafts in editing
#> /tmp/RtmpyNMEp6/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpyNMEp6/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpyNMEp6/Saros_SSN/Completed drafts
#> /tmp/RtmpyNMEp6/Saros_SSN/Completed drafts/main
#> /tmp/RtmpyNMEp6/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpyNMEp6/Publications
#> /tmp/RtmpyNMEp6/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpyNMEp6/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpyNMEp6/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpyNMEp6/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpyNMEp6/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpyNMEp6/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpyNMEp6/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpyNMEp6/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpyNMEp6/Outreach
#> /tmp/RtmpyNMEp6/Outreach/Research conference presentation
#> /tmp/RtmpyNMEp6/Outreach/Research conference poster
#> /tmp/RtmpyNMEp6/Outreach/Stakeholders and reference group
#> /tmp/RtmpyNMEp6/Outreach/Stakeholders' communication channels
#> /tmp/RtmpyNMEp6/Outreach/Practitioners and special interest channels
#> /tmp/RtmpyNMEp6/Outreach/Public through mass media channels
#> /tmp/RtmpyNMEp6/Other
```
