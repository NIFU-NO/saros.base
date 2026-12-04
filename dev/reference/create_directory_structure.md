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
#> /tmp/Rtmpsk21Xv/Administration
#> /tmp/Rtmpsk21Xv/Administration/Application
#> /tmp/Rtmpsk21Xv/Administration/Application/Call
#> /tmp/Rtmpsk21Xv/Administration/Application/Formalities
#> /tmp/Rtmpsk21Xv/Administration/Application/CVs
#> /tmp/Rtmpsk21Xv/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmpsk21Xv/Administration/Application/Application
#> /tmp/Rtmpsk21Xv/Administration/Application/Pre-analysis
#> /tmp/Rtmpsk21Xv/Administration/Application/For submission
#> /tmp/Rtmpsk21Xv/Administration/Budget
#> /tmp/Rtmpsk21Xv/Administration/Contracts and agreements
#> /tmp/Rtmpsk21Xv/Administration/Invoices, accounting and receipts
#> /tmp/Rtmpsk21Xv/Administration/Status reports
#> /tmp/Rtmpsk21Xv/Administration/Logo and graphical materials
#> /tmp/Rtmpsk21Xv/Administration/Internal meetings
#> /tmp/Rtmpsk21Xv/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmpsk21Xv/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmpsk21Xv/Administration/Internal meetings/Minutes
#> /tmp/Rtmpsk21Xv/Materials
#> /tmp/Rtmpsk21Xv/Materials/Overall planning
#> /tmp/Rtmpsk21Xv/Materials/Consent form
#> /tmp/Rtmpsk21Xv/Materials/Ethical-GDPR approval
#> /tmp/Rtmpsk21Xv/Materials/Survey questionnaires
#> /tmp/Rtmpsk21Xv/Materials/Interview guides
#> /tmp/Rtmpsk21Xv/Materials/Interview guides/Staff
#> /tmp/Rtmpsk21Xv/Materials/Interview guides/Pupils
#> /tmp/Rtmpsk21Xv/Materials/Interview guides/Parents
#> /tmp/Rtmpsk21Xv/Materials/Interview guides/Researchers
#> /tmp/Rtmpsk21Xv/Materials/Interview guides/Leaders
#> /tmp/Rtmpsk21Xv/Materials/Interview guides/Teachers
#> /tmp/Rtmpsk21Xv/Materials/Interview guides/Principals
#> /tmp/Rtmpsk21Xv/Materials/Interview guides/Students
#> /tmp/Rtmpsk21Xv/Materials/Interview guides/Population
#> /tmp/Rtmpsk21Xv/Materials/Request of data from
#> /tmp/Rtmpsk21Xv/Materials/Literature review-design
#> /tmp/Rtmpsk21Xv/Materials/Intervention materials
#> /tmp/Rtmpsk21Xv/Materials/Randomizing participants
#> /tmp/Rtmpsk21Xv/Materials/Chapter overviews
#> /tmp/Rtmpsk21Xv/Literature
#> /tmp/Rtmpsk21Xv/Literature/Topic has policy relevance
#> /tmp/Rtmpsk21Xv/Literature/Pure theory and framework
#> /tmp/Rtmpsk21Xv/Literature/Similar empirical studies
#> /tmp/Rtmpsk21Xv/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmpsk21Xv/Literature/Relevant analytic methodology
#> /tmp/Rtmpsk21Xv/Literature/Unprocessed (remove from here)
#> /tmp/Rtmpsk21Xv/Data
#> /tmp/Rtmpsk21Xv/Data/Population data
#> /tmp/Rtmpsk21Xv/Data/Population data/Codebook
#> /tmp/Rtmpsk21Xv/Data/Sampling frame
#> /tmp/Rtmpsk21Xv/Data/Registry data
#> /tmp/Rtmpsk21Xv/Data/Collected respondent lists
#> /tmp/Rtmpsk21Xv/Data/Respondent list for survey system
#> /tmp/Rtmpsk21Xv/Data/Downloaded response data
#> /tmp/Rtmpsk21Xv/Data/Downloaded response data/Codebook
#> /tmp/Rtmpsk21Xv/Data/Qualitative data
#> /tmp/Rtmpsk21Xv/Data/Qualitative data/Interview recordings
#> /tmp/Rtmpsk21Xv/Data/Qualitative data/Observational notes
#> /tmp/Rtmpsk21Xv/Data/Text corpus
#> /tmp/Rtmpsk21Xv/Data/PDF-reports
#> /tmp/Rtmpsk21Xv/Data/Prepared data
#> /tmp/Rtmpsk21Xv/Data/Prepared data/Codebooks
#> /tmp/Rtmpsk21Xv/Saros_SSN
#> /tmp/Rtmpsk21Xv/Saros_SSN/Scripts
#> /tmp/Rtmpsk21Xv/Saros_SSN/Resources
#> /tmp/Rtmpsk21Xv/Saros_SSN/Draft generations
#> /tmp/Rtmpsk21Xv/Saros_SSN/Draft generations/main
#> /tmp/Rtmpsk21Xv/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmpsk21Xv/Saros_SSN/Drafts in editing
#> /tmp/Rtmpsk21Xv/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmpsk21Xv/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmpsk21Xv/Saros_SSN/Completed drafts
#> /tmp/Rtmpsk21Xv/Saros_SSN/Completed drafts/main
#> /tmp/Rtmpsk21Xv/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmpsk21Xv/Publications
#> /tmp/Rtmpsk21Xv/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmpsk21Xv/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmpsk21Xv/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmpsk21Xv/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmpsk21Xv/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmpsk21Xv/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmpsk21Xv/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmpsk21Xv/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmpsk21Xv/Outreach
#> /tmp/Rtmpsk21Xv/Outreach/Research conference presentation
#> /tmp/Rtmpsk21Xv/Outreach/Research conference poster
#> /tmp/Rtmpsk21Xv/Outreach/Stakeholders and reference group
#> /tmp/Rtmpsk21Xv/Outreach/Stakeholders' communication channels
#> /tmp/Rtmpsk21Xv/Outreach/Practitioners and special interest channels
#> /tmp/Rtmpsk21Xv/Outreach/Public through mass media channels
#> /tmp/Rtmpsk21Xv/Other
```
