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
#> /tmp/Rtmp730KGe/Administration
#> /tmp/Rtmp730KGe/Administration/Application
#> /tmp/Rtmp730KGe/Administration/Application/Call
#> /tmp/Rtmp730KGe/Administration/Application/Formalities
#> /tmp/Rtmp730KGe/Administration/Application/CVs
#> /tmp/Rtmp730KGe/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp730KGe/Administration/Application/Application
#> /tmp/Rtmp730KGe/Administration/Application/Pre-analysis
#> /tmp/Rtmp730KGe/Administration/Application/For submission
#> /tmp/Rtmp730KGe/Administration/Budget
#> /tmp/Rtmp730KGe/Administration/Contracts and agreements
#> /tmp/Rtmp730KGe/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp730KGe/Administration/Status reports
#> /tmp/Rtmp730KGe/Administration/Logo and graphical materials
#> /tmp/Rtmp730KGe/Administration/Internal meetings
#> /tmp/Rtmp730KGe/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp730KGe/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp730KGe/Administration/Internal meetings/Minutes
#> /tmp/Rtmp730KGe/Materials
#> /tmp/Rtmp730KGe/Materials/Overall planning
#> /tmp/Rtmp730KGe/Materials/Consent form
#> /tmp/Rtmp730KGe/Materials/Ethical-GDPR approval
#> /tmp/Rtmp730KGe/Materials/Survey questionnaires
#> /tmp/Rtmp730KGe/Materials/Interview guides
#> /tmp/Rtmp730KGe/Materials/Interview guides/Staff
#> /tmp/Rtmp730KGe/Materials/Interview guides/Pupils
#> /tmp/Rtmp730KGe/Materials/Interview guides/Parents
#> /tmp/Rtmp730KGe/Materials/Interview guides/Researchers
#> /tmp/Rtmp730KGe/Materials/Interview guides/Leaders
#> /tmp/Rtmp730KGe/Materials/Interview guides/Teachers
#> /tmp/Rtmp730KGe/Materials/Interview guides/Principals
#> /tmp/Rtmp730KGe/Materials/Interview guides/Students
#> /tmp/Rtmp730KGe/Materials/Interview guides/Population
#> /tmp/Rtmp730KGe/Materials/Request of data from
#> /tmp/Rtmp730KGe/Materials/Literature review-design
#> /tmp/Rtmp730KGe/Materials/Intervention materials
#> /tmp/Rtmp730KGe/Materials/Randomizing participants
#> /tmp/Rtmp730KGe/Materials/Chapter overviews
#> /tmp/Rtmp730KGe/Literature
#> /tmp/Rtmp730KGe/Literature/Topic has policy relevance
#> /tmp/Rtmp730KGe/Literature/Pure theory and framework
#> /tmp/Rtmp730KGe/Literature/Similar empirical studies
#> /tmp/Rtmp730KGe/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp730KGe/Literature/Relevant analytic methodology
#> /tmp/Rtmp730KGe/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp730KGe/Data
#> /tmp/Rtmp730KGe/Data/Population data
#> /tmp/Rtmp730KGe/Data/Population data/Codebook
#> /tmp/Rtmp730KGe/Data/Sampling frame
#> /tmp/Rtmp730KGe/Data/Registry data
#> /tmp/Rtmp730KGe/Data/Collected respondent lists
#> /tmp/Rtmp730KGe/Data/Respondent list for survey system
#> /tmp/Rtmp730KGe/Data/Downloaded response data
#> /tmp/Rtmp730KGe/Data/Downloaded response data/Codebook
#> /tmp/Rtmp730KGe/Data/Qualitative data
#> /tmp/Rtmp730KGe/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp730KGe/Data/Qualitative data/Observational notes
#> /tmp/Rtmp730KGe/Data/Text corpus
#> /tmp/Rtmp730KGe/Data/PDF-reports
#> /tmp/Rtmp730KGe/Data/Prepared data
#> /tmp/Rtmp730KGe/Data/Prepared data/Codebooks
#> /tmp/Rtmp730KGe/Saros_SSN
#> /tmp/Rtmp730KGe/Saros_SSN/Scripts
#> /tmp/Rtmp730KGe/Saros_SSN/Resources
#> /tmp/Rtmp730KGe/Saros_SSN/Draft generations
#> /tmp/Rtmp730KGe/Saros_SSN/Draft generations/main
#> /tmp/Rtmp730KGe/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp730KGe/Saros_SSN/Drafts in editing
#> /tmp/Rtmp730KGe/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp730KGe/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp730KGe/Saros_SSN/Completed drafts
#> /tmp/Rtmp730KGe/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp730KGe/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp730KGe/Publications
#> /tmp/Rtmp730KGe/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp730KGe/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp730KGe/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp730KGe/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp730KGe/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp730KGe/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp730KGe/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp730KGe/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp730KGe/Outreach
#> /tmp/Rtmp730KGe/Outreach/Research conference presentation
#> /tmp/Rtmp730KGe/Outreach/Research conference poster
#> /tmp/Rtmp730KGe/Outreach/Stakeholders and reference group
#> /tmp/Rtmp730KGe/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp730KGe/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp730KGe/Outreach/Public through mass media channels
#> /tmp/Rtmp730KGe/Other
```
