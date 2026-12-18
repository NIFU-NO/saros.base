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
#> /tmp/RtmpHbtN1z/Administration
#> /tmp/RtmpHbtN1z/Administration/Application
#> /tmp/RtmpHbtN1z/Administration/Application/Call
#> /tmp/RtmpHbtN1z/Administration/Application/Formalities
#> /tmp/RtmpHbtN1z/Administration/Application/CVs
#> /tmp/RtmpHbtN1z/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpHbtN1z/Administration/Application/Application
#> /tmp/RtmpHbtN1z/Administration/Application/Pre-analysis
#> /tmp/RtmpHbtN1z/Administration/Application/For submission
#> /tmp/RtmpHbtN1z/Administration/Budget
#> /tmp/RtmpHbtN1z/Administration/Contracts and agreements
#> /tmp/RtmpHbtN1z/Administration/Invoices, accounting and receipts
#> /tmp/RtmpHbtN1z/Administration/Status reports
#> /tmp/RtmpHbtN1z/Administration/Logo and graphical materials
#> /tmp/RtmpHbtN1z/Administration/Internal meetings
#> /tmp/RtmpHbtN1z/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpHbtN1z/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpHbtN1z/Administration/Internal meetings/Minutes
#> /tmp/RtmpHbtN1z/Materials
#> /tmp/RtmpHbtN1z/Materials/Overall planning
#> /tmp/RtmpHbtN1z/Materials/Consent form
#> /tmp/RtmpHbtN1z/Materials/Ethical-GDPR approval
#> /tmp/RtmpHbtN1z/Materials/Survey questionnaires
#> /tmp/RtmpHbtN1z/Materials/Interview guides
#> /tmp/RtmpHbtN1z/Materials/Interview guides/Staff
#> /tmp/RtmpHbtN1z/Materials/Interview guides/Pupils
#> /tmp/RtmpHbtN1z/Materials/Interview guides/Parents
#> /tmp/RtmpHbtN1z/Materials/Interview guides/Researchers
#> /tmp/RtmpHbtN1z/Materials/Interview guides/Leaders
#> /tmp/RtmpHbtN1z/Materials/Interview guides/Teachers
#> /tmp/RtmpHbtN1z/Materials/Interview guides/Principals
#> /tmp/RtmpHbtN1z/Materials/Interview guides/Students
#> /tmp/RtmpHbtN1z/Materials/Interview guides/Population
#> /tmp/RtmpHbtN1z/Materials/Request of data from
#> /tmp/RtmpHbtN1z/Materials/Literature review-design
#> /tmp/RtmpHbtN1z/Materials/Intervention materials
#> /tmp/RtmpHbtN1z/Materials/Randomizing participants
#> /tmp/RtmpHbtN1z/Materials/Chapter overviews
#> /tmp/RtmpHbtN1z/Literature
#> /tmp/RtmpHbtN1z/Literature/Topic has policy relevance
#> /tmp/RtmpHbtN1z/Literature/Pure theory and framework
#> /tmp/RtmpHbtN1z/Literature/Similar empirical studies
#> /tmp/RtmpHbtN1z/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpHbtN1z/Literature/Relevant analytic methodology
#> /tmp/RtmpHbtN1z/Literature/Unprocessed (remove from here)
#> /tmp/RtmpHbtN1z/Data
#> /tmp/RtmpHbtN1z/Data/Population data
#> /tmp/RtmpHbtN1z/Data/Population data/Codebook
#> /tmp/RtmpHbtN1z/Data/Sampling frame
#> /tmp/RtmpHbtN1z/Data/Registry data
#> /tmp/RtmpHbtN1z/Data/Collected respondent lists
#> /tmp/RtmpHbtN1z/Data/Respondent list for survey system
#> /tmp/RtmpHbtN1z/Data/Downloaded response data
#> /tmp/RtmpHbtN1z/Data/Downloaded response data/Codebook
#> /tmp/RtmpHbtN1z/Data/Qualitative data
#> /tmp/RtmpHbtN1z/Data/Qualitative data/Interview recordings
#> /tmp/RtmpHbtN1z/Data/Qualitative data/Observational notes
#> /tmp/RtmpHbtN1z/Data/Text corpus
#> /tmp/RtmpHbtN1z/Data/PDF-reports
#> /tmp/RtmpHbtN1z/Data/Prepared data
#> /tmp/RtmpHbtN1z/Data/Prepared data/Codebooks
#> /tmp/RtmpHbtN1z/Saros_SSN
#> /tmp/RtmpHbtN1z/Saros_SSN/Scripts
#> /tmp/RtmpHbtN1z/Saros_SSN/Resources
#> /tmp/RtmpHbtN1z/Saros_SSN/Draft generations
#> /tmp/RtmpHbtN1z/Saros_SSN/Draft generations/main
#> /tmp/RtmpHbtN1z/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpHbtN1z/Saros_SSN/Drafts in editing
#> /tmp/RtmpHbtN1z/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpHbtN1z/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpHbtN1z/Saros_SSN/Completed drafts
#> /tmp/RtmpHbtN1z/Saros_SSN/Completed drafts/main
#> /tmp/RtmpHbtN1z/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpHbtN1z/Publications
#> /tmp/RtmpHbtN1z/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpHbtN1z/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpHbtN1z/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpHbtN1z/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpHbtN1z/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpHbtN1z/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpHbtN1z/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpHbtN1z/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpHbtN1z/Outreach
#> /tmp/RtmpHbtN1z/Outreach/Research conference presentation
#> /tmp/RtmpHbtN1z/Outreach/Research conference poster
#> /tmp/RtmpHbtN1z/Outreach/Stakeholders and reference group
#> /tmp/RtmpHbtN1z/Outreach/Stakeholders' communication channels
#> /tmp/RtmpHbtN1z/Outreach/Practitioners and special interest channels
#> /tmp/RtmpHbtN1z/Outreach/Public through mass media channels
#> /tmp/RtmpHbtN1z/Other
```
