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
#> /tmp/RtmpulBZCV/Administration
#> /tmp/RtmpulBZCV/Administration/Application
#> /tmp/RtmpulBZCV/Administration/Application/Call
#> /tmp/RtmpulBZCV/Administration/Application/Formalities
#> /tmp/RtmpulBZCV/Administration/Application/CVs
#> /tmp/RtmpulBZCV/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpulBZCV/Administration/Application/Application
#> /tmp/RtmpulBZCV/Administration/Application/Pre-analysis
#> /tmp/RtmpulBZCV/Administration/Application/For submission
#> /tmp/RtmpulBZCV/Administration/Budget
#> /tmp/RtmpulBZCV/Administration/Contracts and agreements
#> /tmp/RtmpulBZCV/Administration/Invoices, accounting and receipts
#> /tmp/RtmpulBZCV/Administration/Status reports
#> /tmp/RtmpulBZCV/Administration/Logo and graphical materials
#> /tmp/RtmpulBZCV/Administration/Internal meetings
#> /tmp/RtmpulBZCV/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpulBZCV/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpulBZCV/Administration/Internal meetings/Minutes
#> /tmp/RtmpulBZCV/Materials
#> /tmp/RtmpulBZCV/Materials/Overall planning
#> /tmp/RtmpulBZCV/Materials/Consent form
#> /tmp/RtmpulBZCV/Materials/Ethical-GDPR approval
#> /tmp/RtmpulBZCV/Materials/Survey questionnaires
#> /tmp/RtmpulBZCV/Materials/Interview guides
#> /tmp/RtmpulBZCV/Materials/Interview guides/Staff
#> /tmp/RtmpulBZCV/Materials/Interview guides/Pupils
#> /tmp/RtmpulBZCV/Materials/Interview guides/Parents
#> /tmp/RtmpulBZCV/Materials/Interview guides/Researchers
#> /tmp/RtmpulBZCV/Materials/Interview guides/Leaders
#> /tmp/RtmpulBZCV/Materials/Interview guides/Teachers
#> /tmp/RtmpulBZCV/Materials/Interview guides/Principals
#> /tmp/RtmpulBZCV/Materials/Interview guides/Students
#> /tmp/RtmpulBZCV/Materials/Interview guides/Population
#> /tmp/RtmpulBZCV/Materials/Request of data from
#> /tmp/RtmpulBZCV/Materials/Literature review-design
#> /tmp/RtmpulBZCV/Materials/Intervention materials
#> /tmp/RtmpulBZCV/Materials/Randomizing participants
#> /tmp/RtmpulBZCV/Materials/Chapter overviews
#> /tmp/RtmpulBZCV/Literature
#> /tmp/RtmpulBZCV/Literature/Topic has policy relevance
#> /tmp/RtmpulBZCV/Literature/Pure theory and framework
#> /tmp/RtmpulBZCV/Literature/Similar empirical studies
#> /tmp/RtmpulBZCV/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpulBZCV/Literature/Relevant analytic methodology
#> /tmp/RtmpulBZCV/Literature/Unprocessed (remove from here)
#> /tmp/RtmpulBZCV/Data
#> /tmp/RtmpulBZCV/Data/Population data
#> /tmp/RtmpulBZCV/Data/Population data/Codebook
#> /tmp/RtmpulBZCV/Data/Sampling frame
#> /tmp/RtmpulBZCV/Data/Registry data
#> /tmp/RtmpulBZCV/Data/Collected respondent lists
#> /tmp/RtmpulBZCV/Data/Respondent list for survey system
#> /tmp/RtmpulBZCV/Data/Downloaded response data
#> /tmp/RtmpulBZCV/Data/Downloaded response data/Codebook
#> /tmp/RtmpulBZCV/Data/Qualitative data
#> /tmp/RtmpulBZCV/Data/Qualitative data/Interview recordings
#> /tmp/RtmpulBZCV/Data/Qualitative data/Observational notes
#> /tmp/RtmpulBZCV/Data/Text corpus
#> /tmp/RtmpulBZCV/Data/PDF-reports
#> /tmp/RtmpulBZCV/Data/Prepared data
#> /tmp/RtmpulBZCV/Data/Prepared data/Codebooks
#> /tmp/RtmpulBZCV/Saros_SSN
#> /tmp/RtmpulBZCV/Saros_SSN/Scripts
#> /tmp/RtmpulBZCV/Saros_SSN/Resources
#> /tmp/RtmpulBZCV/Saros_SSN/Draft generations
#> /tmp/RtmpulBZCV/Saros_SSN/Draft generations/main
#> /tmp/RtmpulBZCV/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpulBZCV/Saros_SSN/Drafts in editing
#> /tmp/RtmpulBZCV/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpulBZCV/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpulBZCV/Saros_SSN/Completed drafts
#> /tmp/RtmpulBZCV/Saros_SSN/Completed drafts/main
#> /tmp/RtmpulBZCV/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpulBZCV/Publications
#> /tmp/RtmpulBZCV/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpulBZCV/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpulBZCV/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpulBZCV/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpulBZCV/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpulBZCV/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpulBZCV/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpulBZCV/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpulBZCV/Outreach
#> /tmp/RtmpulBZCV/Outreach/Research conference presentation
#> /tmp/RtmpulBZCV/Outreach/Research conference poster
#> /tmp/RtmpulBZCV/Outreach/Stakeholders and reference group
#> /tmp/RtmpulBZCV/Outreach/Stakeholders' communication channels
#> /tmp/RtmpulBZCV/Outreach/Practitioners and special interest channels
#> /tmp/RtmpulBZCV/Outreach/Public through mass media channels
#> /tmp/RtmpulBZCV/Other
```
