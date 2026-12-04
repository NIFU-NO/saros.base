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
#> /tmp/RtmpJxVQed/Administration
#> /tmp/RtmpJxVQed/Administration/Application
#> /tmp/RtmpJxVQed/Administration/Application/Call
#> /tmp/RtmpJxVQed/Administration/Application/Formalities
#> /tmp/RtmpJxVQed/Administration/Application/CVs
#> /tmp/RtmpJxVQed/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpJxVQed/Administration/Application/Application
#> /tmp/RtmpJxVQed/Administration/Application/Pre-analysis
#> /tmp/RtmpJxVQed/Administration/Application/For submission
#> /tmp/RtmpJxVQed/Administration/Budget
#> /tmp/RtmpJxVQed/Administration/Contracts and agreements
#> /tmp/RtmpJxVQed/Administration/Invoices, accounting and receipts
#> /tmp/RtmpJxVQed/Administration/Status reports
#> /tmp/RtmpJxVQed/Administration/Logo and graphical materials
#> /tmp/RtmpJxVQed/Administration/Internal meetings
#> /tmp/RtmpJxVQed/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpJxVQed/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpJxVQed/Administration/Internal meetings/Minutes
#> /tmp/RtmpJxVQed/Materials
#> /tmp/RtmpJxVQed/Materials/Overall planning
#> /tmp/RtmpJxVQed/Materials/Consent form
#> /tmp/RtmpJxVQed/Materials/Ethical-GDPR approval
#> /tmp/RtmpJxVQed/Materials/Survey questionnaires
#> /tmp/RtmpJxVQed/Materials/Interview guides
#> /tmp/RtmpJxVQed/Materials/Interview guides/Staff
#> /tmp/RtmpJxVQed/Materials/Interview guides/Pupils
#> /tmp/RtmpJxVQed/Materials/Interview guides/Parents
#> /tmp/RtmpJxVQed/Materials/Interview guides/Researchers
#> /tmp/RtmpJxVQed/Materials/Interview guides/Leaders
#> /tmp/RtmpJxVQed/Materials/Interview guides/Teachers
#> /tmp/RtmpJxVQed/Materials/Interview guides/Principals
#> /tmp/RtmpJxVQed/Materials/Interview guides/Students
#> /tmp/RtmpJxVQed/Materials/Interview guides/Population
#> /tmp/RtmpJxVQed/Materials/Request of data from
#> /tmp/RtmpJxVQed/Materials/Literature review-design
#> /tmp/RtmpJxVQed/Materials/Intervention materials
#> /tmp/RtmpJxVQed/Materials/Randomizing participants
#> /tmp/RtmpJxVQed/Materials/Chapter overviews
#> /tmp/RtmpJxVQed/Literature
#> /tmp/RtmpJxVQed/Literature/Topic has policy relevance
#> /tmp/RtmpJxVQed/Literature/Pure theory and framework
#> /tmp/RtmpJxVQed/Literature/Similar empirical studies
#> /tmp/RtmpJxVQed/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpJxVQed/Literature/Relevant analytic methodology
#> /tmp/RtmpJxVQed/Literature/Unprocessed (remove from here)
#> /tmp/RtmpJxVQed/Data
#> /tmp/RtmpJxVQed/Data/Population data
#> /tmp/RtmpJxVQed/Data/Population data/Codebook
#> /tmp/RtmpJxVQed/Data/Sampling frame
#> /tmp/RtmpJxVQed/Data/Registry data
#> /tmp/RtmpJxVQed/Data/Collected respondent lists
#> /tmp/RtmpJxVQed/Data/Respondent list for survey system
#> /tmp/RtmpJxVQed/Data/Downloaded response data
#> /tmp/RtmpJxVQed/Data/Downloaded response data/Codebook
#> /tmp/RtmpJxVQed/Data/Qualitative data
#> /tmp/RtmpJxVQed/Data/Qualitative data/Interview recordings
#> /tmp/RtmpJxVQed/Data/Qualitative data/Observational notes
#> /tmp/RtmpJxVQed/Data/Text corpus
#> /tmp/RtmpJxVQed/Data/PDF-reports
#> /tmp/RtmpJxVQed/Data/Prepared data
#> /tmp/RtmpJxVQed/Data/Prepared data/Codebooks
#> /tmp/RtmpJxVQed/Saros_SSN
#> /tmp/RtmpJxVQed/Saros_SSN/Scripts
#> /tmp/RtmpJxVQed/Saros_SSN/Resources
#> /tmp/RtmpJxVQed/Saros_SSN/Draft generations
#> /tmp/RtmpJxVQed/Saros_SSN/Draft generations/main
#> /tmp/RtmpJxVQed/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpJxVQed/Saros_SSN/Drafts in editing
#> /tmp/RtmpJxVQed/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpJxVQed/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpJxVQed/Saros_SSN/Completed drafts
#> /tmp/RtmpJxVQed/Saros_SSN/Completed drafts/main
#> /tmp/RtmpJxVQed/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpJxVQed/Publications
#> /tmp/RtmpJxVQed/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpJxVQed/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpJxVQed/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpJxVQed/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpJxVQed/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpJxVQed/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpJxVQed/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpJxVQed/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpJxVQed/Outreach
#> /tmp/RtmpJxVQed/Outreach/Research conference presentation
#> /tmp/RtmpJxVQed/Outreach/Research conference poster
#> /tmp/RtmpJxVQed/Outreach/Stakeholders and reference group
#> /tmp/RtmpJxVQed/Outreach/Stakeholders' communication channels
#> /tmp/RtmpJxVQed/Outreach/Practitioners and special interest channels
#> /tmp/RtmpJxVQed/Outreach/Public through mass media channels
#> /tmp/RtmpJxVQed/Other
```
