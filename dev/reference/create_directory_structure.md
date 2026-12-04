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
#> /tmp/RtmparOHIE/Administration
#> /tmp/RtmparOHIE/Administration/Application
#> /tmp/RtmparOHIE/Administration/Application/Call
#> /tmp/RtmparOHIE/Administration/Application/Formalities
#> /tmp/RtmparOHIE/Administration/Application/CVs
#> /tmp/RtmparOHIE/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmparOHIE/Administration/Application/Application
#> /tmp/RtmparOHIE/Administration/Application/Pre-analysis
#> /tmp/RtmparOHIE/Administration/Application/For submission
#> /tmp/RtmparOHIE/Administration/Budget
#> /tmp/RtmparOHIE/Administration/Contracts and agreements
#> /tmp/RtmparOHIE/Administration/Invoices, accounting and receipts
#> /tmp/RtmparOHIE/Administration/Status reports
#> /tmp/RtmparOHIE/Administration/Logo and graphical materials
#> /tmp/RtmparOHIE/Administration/Internal meetings
#> /tmp/RtmparOHIE/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmparOHIE/Administration/Internal meetings/Internal presentations
#> /tmp/RtmparOHIE/Administration/Internal meetings/Minutes
#> /tmp/RtmparOHIE/Materials
#> /tmp/RtmparOHIE/Materials/Overall planning
#> /tmp/RtmparOHIE/Materials/Consent form
#> /tmp/RtmparOHIE/Materials/Ethical-GDPR approval
#> /tmp/RtmparOHIE/Materials/Survey questionnaires
#> /tmp/RtmparOHIE/Materials/Interview guides
#> /tmp/RtmparOHIE/Materials/Interview guides/Staff
#> /tmp/RtmparOHIE/Materials/Interview guides/Pupils
#> /tmp/RtmparOHIE/Materials/Interview guides/Parents
#> /tmp/RtmparOHIE/Materials/Interview guides/Researchers
#> /tmp/RtmparOHIE/Materials/Interview guides/Leaders
#> /tmp/RtmparOHIE/Materials/Interview guides/Teachers
#> /tmp/RtmparOHIE/Materials/Interview guides/Principals
#> /tmp/RtmparOHIE/Materials/Interview guides/Students
#> /tmp/RtmparOHIE/Materials/Interview guides/Population
#> /tmp/RtmparOHIE/Materials/Request of data from
#> /tmp/RtmparOHIE/Materials/Literature review-design
#> /tmp/RtmparOHIE/Materials/Intervention materials
#> /tmp/RtmparOHIE/Materials/Randomizing participants
#> /tmp/RtmparOHIE/Materials/Chapter overviews
#> /tmp/RtmparOHIE/Literature
#> /tmp/RtmparOHIE/Literature/Topic has policy relevance
#> /tmp/RtmparOHIE/Literature/Pure theory and framework
#> /tmp/RtmparOHIE/Literature/Similar empirical studies
#> /tmp/RtmparOHIE/Literature/Similar instruments and guides for data collection
#> /tmp/RtmparOHIE/Literature/Relevant analytic methodology
#> /tmp/RtmparOHIE/Literature/Unprocessed (remove from here)
#> /tmp/RtmparOHIE/Data
#> /tmp/RtmparOHIE/Data/Population data
#> /tmp/RtmparOHIE/Data/Population data/Codebook
#> /tmp/RtmparOHIE/Data/Sampling frame
#> /tmp/RtmparOHIE/Data/Registry data
#> /tmp/RtmparOHIE/Data/Collected respondent lists
#> /tmp/RtmparOHIE/Data/Respondent list for survey system
#> /tmp/RtmparOHIE/Data/Downloaded response data
#> /tmp/RtmparOHIE/Data/Downloaded response data/Codebook
#> /tmp/RtmparOHIE/Data/Qualitative data
#> /tmp/RtmparOHIE/Data/Qualitative data/Interview recordings
#> /tmp/RtmparOHIE/Data/Qualitative data/Observational notes
#> /tmp/RtmparOHIE/Data/Text corpus
#> /tmp/RtmparOHIE/Data/PDF-reports
#> /tmp/RtmparOHIE/Data/Prepared data
#> /tmp/RtmparOHIE/Data/Prepared data/Codebooks
#> /tmp/RtmparOHIE/Saros_SSN
#> /tmp/RtmparOHIE/Saros_SSN/Scripts
#> /tmp/RtmparOHIE/Saros_SSN/Resources
#> /tmp/RtmparOHIE/Saros_SSN/Draft generations
#> /tmp/RtmparOHIE/Saros_SSN/Draft generations/main
#> /tmp/RtmparOHIE/Saros_SSN/Draft generations/Reports
#> /tmp/RtmparOHIE/Saros_SSN/Drafts in editing
#> /tmp/RtmparOHIE/Saros_SSN/Drafts in editing/main
#> /tmp/RtmparOHIE/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmparOHIE/Saros_SSN/Completed drafts
#> /tmp/RtmparOHIE/Saros_SSN/Completed drafts/main
#> /tmp/RtmparOHIE/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmparOHIE/Publications
#> /tmp/RtmparOHIE/Publications/Paper1-Short title (author initials)
#> /tmp/RtmparOHIE/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmparOHIE/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmparOHIE/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmparOHIE/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmparOHIE/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmparOHIE/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmparOHIE/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmparOHIE/Outreach
#> /tmp/RtmparOHIE/Outreach/Research conference presentation
#> /tmp/RtmparOHIE/Outreach/Research conference poster
#> /tmp/RtmparOHIE/Outreach/Stakeholders and reference group
#> /tmp/RtmparOHIE/Outreach/Stakeholders' communication channels
#> /tmp/RtmparOHIE/Outreach/Practitioners and special interest channels
#> /tmp/RtmparOHIE/Outreach/Public through mass media channels
#> /tmp/RtmparOHIE/Other
```
