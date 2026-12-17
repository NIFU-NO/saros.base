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
#> /tmp/RtmpJY5lIa/Administration
#> /tmp/RtmpJY5lIa/Administration/Application
#> /tmp/RtmpJY5lIa/Administration/Application/Call
#> /tmp/RtmpJY5lIa/Administration/Application/Formalities
#> /tmp/RtmpJY5lIa/Administration/Application/CVs
#> /tmp/RtmpJY5lIa/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpJY5lIa/Administration/Application/Application
#> /tmp/RtmpJY5lIa/Administration/Application/Pre-analysis
#> /tmp/RtmpJY5lIa/Administration/Application/For submission
#> /tmp/RtmpJY5lIa/Administration/Budget
#> /tmp/RtmpJY5lIa/Administration/Contracts and agreements
#> /tmp/RtmpJY5lIa/Administration/Invoices, accounting and receipts
#> /tmp/RtmpJY5lIa/Administration/Status reports
#> /tmp/RtmpJY5lIa/Administration/Logo and graphical materials
#> /tmp/RtmpJY5lIa/Administration/Internal meetings
#> /tmp/RtmpJY5lIa/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpJY5lIa/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpJY5lIa/Administration/Internal meetings/Minutes
#> /tmp/RtmpJY5lIa/Materials
#> /tmp/RtmpJY5lIa/Materials/Overall planning
#> /tmp/RtmpJY5lIa/Materials/Consent form
#> /tmp/RtmpJY5lIa/Materials/Ethical-GDPR approval
#> /tmp/RtmpJY5lIa/Materials/Survey questionnaires
#> /tmp/RtmpJY5lIa/Materials/Interview guides
#> /tmp/RtmpJY5lIa/Materials/Interview guides/Staff
#> /tmp/RtmpJY5lIa/Materials/Interview guides/Pupils
#> /tmp/RtmpJY5lIa/Materials/Interview guides/Parents
#> /tmp/RtmpJY5lIa/Materials/Interview guides/Researchers
#> /tmp/RtmpJY5lIa/Materials/Interview guides/Leaders
#> /tmp/RtmpJY5lIa/Materials/Interview guides/Teachers
#> /tmp/RtmpJY5lIa/Materials/Interview guides/Principals
#> /tmp/RtmpJY5lIa/Materials/Interview guides/Students
#> /tmp/RtmpJY5lIa/Materials/Interview guides/Population
#> /tmp/RtmpJY5lIa/Materials/Request of data from
#> /tmp/RtmpJY5lIa/Materials/Literature review-design
#> /tmp/RtmpJY5lIa/Materials/Intervention materials
#> /tmp/RtmpJY5lIa/Materials/Randomizing participants
#> /tmp/RtmpJY5lIa/Materials/Chapter overviews
#> /tmp/RtmpJY5lIa/Literature
#> /tmp/RtmpJY5lIa/Literature/Topic has policy relevance
#> /tmp/RtmpJY5lIa/Literature/Pure theory and framework
#> /tmp/RtmpJY5lIa/Literature/Similar empirical studies
#> /tmp/RtmpJY5lIa/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpJY5lIa/Literature/Relevant analytic methodology
#> /tmp/RtmpJY5lIa/Literature/Unprocessed (remove from here)
#> /tmp/RtmpJY5lIa/Data
#> /tmp/RtmpJY5lIa/Data/Population data
#> /tmp/RtmpJY5lIa/Data/Population data/Codebook
#> /tmp/RtmpJY5lIa/Data/Sampling frame
#> /tmp/RtmpJY5lIa/Data/Registry data
#> /tmp/RtmpJY5lIa/Data/Collected respondent lists
#> /tmp/RtmpJY5lIa/Data/Respondent list for survey system
#> /tmp/RtmpJY5lIa/Data/Downloaded response data
#> /tmp/RtmpJY5lIa/Data/Downloaded response data/Codebook
#> /tmp/RtmpJY5lIa/Data/Qualitative data
#> /tmp/RtmpJY5lIa/Data/Qualitative data/Interview recordings
#> /tmp/RtmpJY5lIa/Data/Qualitative data/Observational notes
#> /tmp/RtmpJY5lIa/Data/Text corpus
#> /tmp/RtmpJY5lIa/Data/PDF-reports
#> /tmp/RtmpJY5lIa/Data/Prepared data
#> /tmp/RtmpJY5lIa/Data/Prepared data/Codebooks
#> /tmp/RtmpJY5lIa/Saros_SSN
#> /tmp/RtmpJY5lIa/Saros_SSN/Scripts
#> /tmp/RtmpJY5lIa/Saros_SSN/Resources
#> /tmp/RtmpJY5lIa/Saros_SSN/Draft generations
#> /tmp/RtmpJY5lIa/Saros_SSN/Draft generations/main
#> /tmp/RtmpJY5lIa/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpJY5lIa/Saros_SSN/Drafts in editing
#> /tmp/RtmpJY5lIa/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpJY5lIa/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpJY5lIa/Saros_SSN/Completed drafts
#> /tmp/RtmpJY5lIa/Saros_SSN/Completed drafts/main
#> /tmp/RtmpJY5lIa/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpJY5lIa/Publications
#> /tmp/RtmpJY5lIa/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpJY5lIa/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpJY5lIa/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpJY5lIa/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpJY5lIa/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpJY5lIa/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpJY5lIa/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpJY5lIa/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpJY5lIa/Outreach
#> /tmp/RtmpJY5lIa/Outreach/Research conference presentation
#> /tmp/RtmpJY5lIa/Outreach/Research conference poster
#> /tmp/RtmpJY5lIa/Outreach/Stakeholders and reference group
#> /tmp/RtmpJY5lIa/Outreach/Stakeholders' communication channels
#> /tmp/RtmpJY5lIa/Outreach/Practitioners and special interest channels
#> /tmp/RtmpJY5lIa/Outreach/Public through mass media channels
#> /tmp/RtmpJY5lIa/Other
```
