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
#> /tmp/RtmpVFA4sn/Administration
#> /tmp/RtmpVFA4sn/Administration/Application
#> /tmp/RtmpVFA4sn/Administration/Application/Call
#> /tmp/RtmpVFA4sn/Administration/Application/Formalities
#> /tmp/RtmpVFA4sn/Administration/Application/CVs
#> /tmp/RtmpVFA4sn/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpVFA4sn/Administration/Application/Application
#> /tmp/RtmpVFA4sn/Administration/Application/Pre-analysis
#> /tmp/RtmpVFA4sn/Administration/Application/For submission
#> /tmp/RtmpVFA4sn/Administration/Budget
#> /tmp/RtmpVFA4sn/Administration/Contracts and agreements
#> /tmp/RtmpVFA4sn/Administration/Invoices, accounting and receipts
#> /tmp/RtmpVFA4sn/Administration/Status reports
#> /tmp/RtmpVFA4sn/Administration/Logo and graphical materials
#> /tmp/RtmpVFA4sn/Administration/Internal meetings
#> /tmp/RtmpVFA4sn/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpVFA4sn/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpVFA4sn/Administration/Internal meetings/Minutes
#> /tmp/RtmpVFA4sn/Materials
#> /tmp/RtmpVFA4sn/Materials/Overall planning
#> /tmp/RtmpVFA4sn/Materials/Consent form
#> /tmp/RtmpVFA4sn/Materials/Ethical-GDPR approval
#> /tmp/RtmpVFA4sn/Materials/Survey questionnaires
#> /tmp/RtmpVFA4sn/Materials/Interview guides
#> /tmp/RtmpVFA4sn/Materials/Interview guides/Staff
#> /tmp/RtmpVFA4sn/Materials/Interview guides/Pupils
#> /tmp/RtmpVFA4sn/Materials/Interview guides/Parents
#> /tmp/RtmpVFA4sn/Materials/Interview guides/Researchers
#> /tmp/RtmpVFA4sn/Materials/Interview guides/Leaders
#> /tmp/RtmpVFA4sn/Materials/Interview guides/Teachers
#> /tmp/RtmpVFA4sn/Materials/Interview guides/Principals
#> /tmp/RtmpVFA4sn/Materials/Interview guides/Students
#> /tmp/RtmpVFA4sn/Materials/Interview guides/Population
#> /tmp/RtmpVFA4sn/Materials/Request of data from
#> /tmp/RtmpVFA4sn/Materials/Literature review-design
#> /tmp/RtmpVFA4sn/Materials/Intervention materials
#> /tmp/RtmpVFA4sn/Materials/Randomizing participants
#> /tmp/RtmpVFA4sn/Materials/Chapter overviews
#> /tmp/RtmpVFA4sn/Literature
#> /tmp/RtmpVFA4sn/Literature/Topic has policy relevance
#> /tmp/RtmpVFA4sn/Literature/Pure theory and framework
#> /tmp/RtmpVFA4sn/Literature/Similar empirical studies
#> /tmp/RtmpVFA4sn/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpVFA4sn/Literature/Relevant analytic methodology
#> /tmp/RtmpVFA4sn/Literature/Unprocessed (remove from here)
#> /tmp/RtmpVFA4sn/Data
#> /tmp/RtmpVFA4sn/Data/Population data
#> /tmp/RtmpVFA4sn/Data/Population data/Codebook
#> /tmp/RtmpVFA4sn/Data/Sampling frame
#> /tmp/RtmpVFA4sn/Data/Registry data
#> /tmp/RtmpVFA4sn/Data/Collected respondent lists
#> /tmp/RtmpVFA4sn/Data/Respondent list for survey system
#> /tmp/RtmpVFA4sn/Data/Downloaded response data
#> /tmp/RtmpVFA4sn/Data/Downloaded response data/Codebook
#> /tmp/RtmpVFA4sn/Data/Qualitative data
#> /tmp/RtmpVFA4sn/Data/Qualitative data/Interview recordings
#> /tmp/RtmpVFA4sn/Data/Qualitative data/Observational notes
#> /tmp/RtmpVFA4sn/Data/Text corpus
#> /tmp/RtmpVFA4sn/Data/PDF-reports
#> /tmp/RtmpVFA4sn/Data/Prepared data
#> /tmp/RtmpVFA4sn/Data/Prepared data/Codebooks
#> /tmp/RtmpVFA4sn/Saros_SSN
#> /tmp/RtmpVFA4sn/Saros_SSN/Scripts
#> /tmp/RtmpVFA4sn/Saros_SSN/Resources
#> /tmp/RtmpVFA4sn/Saros_SSN/Draft generations
#> /tmp/RtmpVFA4sn/Saros_SSN/Draft generations/main
#> /tmp/RtmpVFA4sn/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpVFA4sn/Saros_SSN/Drafts in editing
#> /tmp/RtmpVFA4sn/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpVFA4sn/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpVFA4sn/Saros_SSN/Completed drafts
#> /tmp/RtmpVFA4sn/Saros_SSN/Completed drafts/main
#> /tmp/RtmpVFA4sn/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpVFA4sn/Publications
#> /tmp/RtmpVFA4sn/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpVFA4sn/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpVFA4sn/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpVFA4sn/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpVFA4sn/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpVFA4sn/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpVFA4sn/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpVFA4sn/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpVFA4sn/Outreach
#> /tmp/RtmpVFA4sn/Outreach/Research conference presentation
#> /tmp/RtmpVFA4sn/Outreach/Research conference poster
#> /tmp/RtmpVFA4sn/Outreach/Stakeholders and reference group
#> /tmp/RtmpVFA4sn/Outreach/Stakeholders' communication channels
#> /tmp/RtmpVFA4sn/Outreach/Practitioners and special interest channels
#> /tmp/RtmpVFA4sn/Outreach/Public through mass media channels
#> /tmp/RtmpVFA4sn/Other
```
