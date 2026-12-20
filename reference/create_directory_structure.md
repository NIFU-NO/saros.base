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
#> /tmp/RtmpHeem0Z/Administration
#> /tmp/RtmpHeem0Z/Administration/Application
#> /tmp/RtmpHeem0Z/Administration/Application/Call
#> /tmp/RtmpHeem0Z/Administration/Application/Formalities
#> /tmp/RtmpHeem0Z/Administration/Application/CVs
#> /tmp/RtmpHeem0Z/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpHeem0Z/Administration/Application/Application
#> /tmp/RtmpHeem0Z/Administration/Application/Pre-analysis
#> /tmp/RtmpHeem0Z/Administration/Application/For submission
#> /tmp/RtmpHeem0Z/Administration/Budget
#> /tmp/RtmpHeem0Z/Administration/Contracts and agreements
#> /tmp/RtmpHeem0Z/Administration/Invoices, accounting and receipts
#> /tmp/RtmpHeem0Z/Administration/Status reports
#> /tmp/RtmpHeem0Z/Administration/Logo and graphical materials
#> /tmp/RtmpHeem0Z/Administration/Internal meetings
#> /tmp/RtmpHeem0Z/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpHeem0Z/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpHeem0Z/Administration/Internal meetings/Minutes
#> /tmp/RtmpHeem0Z/Materials
#> /tmp/RtmpHeem0Z/Materials/Overall planning
#> /tmp/RtmpHeem0Z/Materials/Consent form
#> /tmp/RtmpHeem0Z/Materials/Ethical-GDPR approval
#> /tmp/RtmpHeem0Z/Materials/Survey questionnaires
#> /tmp/RtmpHeem0Z/Materials/Interview guides
#> /tmp/RtmpHeem0Z/Materials/Interview guides/Staff
#> /tmp/RtmpHeem0Z/Materials/Interview guides/Pupils
#> /tmp/RtmpHeem0Z/Materials/Interview guides/Parents
#> /tmp/RtmpHeem0Z/Materials/Interview guides/Researchers
#> /tmp/RtmpHeem0Z/Materials/Interview guides/Leaders
#> /tmp/RtmpHeem0Z/Materials/Interview guides/Teachers
#> /tmp/RtmpHeem0Z/Materials/Interview guides/Principals
#> /tmp/RtmpHeem0Z/Materials/Interview guides/Students
#> /tmp/RtmpHeem0Z/Materials/Interview guides/Population
#> /tmp/RtmpHeem0Z/Materials/Request of data from
#> /tmp/RtmpHeem0Z/Materials/Literature review-design
#> /tmp/RtmpHeem0Z/Materials/Intervention materials
#> /tmp/RtmpHeem0Z/Materials/Randomizing participants
#> /tmp/RtmpHeem0Z/Materials/Chapter overviews
#> /tmp/RtmpHeem0Z/Literature
#> /tmp/RtmpHeem0Z/Literature/Topic has policy relevance
#> /tmp/RtmpHeem0Z/Literature/Pure theory and framework
#> /tmp/RtmpHeem0Z/Literature/Similar empirical studies
#> /tmp/RtmpHeem0Z/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpHeem0Z/Literature/Relevant analytic methodology
#> /tmp/RtmpHeem0Z/Literature/Unprocessed (remove from here)
#> /tmp/RtmpHeem0Z/Data
#> /tmp/RtmpHeem0Z/Data/Population data
#> /tmp/RtmpHeem0Z/Data/Population data/Codebook
#> /tmp/RtmpHeem0Z/Data/Sampling frame
#> /tmp/RtmpHeem0Z/Data/Registry data
#> /tmp/RtmpHeem0Z/Data/Collected respondent lists
#> /tmp/RtmpHeem0Z/Data/Respondent list for survey system
#> /tmp/RtmpHeem0Z/Data/Downloaded response data
#> /tmp/RtmpHeem0Z/Data/Downloaded response data/Codebook
#> /tmp/RtmpHeem0Z/Data/Qualitative data
#> /tmp/RtmpHeem0Z/Data/Qualitative data/Interview recordings
#> /tmp/RtmpHeem0Z/Data/Qualitative data/Observational notes
#> /tmp/RtmpHeem0Z/Data/Text corpus
#> /tmp/RtmpHeem0Z/Data/PDF-reports
#> /tmp/RtmpHeem0Z/Data/Prepared data
#> /tmp/RtmpHeem0Z/Data/Prepared data/Codebooks
#> /tmp/RtmpHeem0Z/Saros_SSN
#> /tmp/RtmpHeem0Z/Saros_SSN/Scripts
#> /tmp/RtmpHeem0Z/Saros_SSN/Resources
#> /tmp/RtmpHeem0Z/Saros_SSN/Draft generations
#> /tmp/RtmpHeem0Z/Saros_SSN/Draft generations/main
#> /tmp/RtmpHeem0Z/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpHeem0Z/Saros_SSN/Drafts in editing
#> /tmp/RtmpHeem0Z/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpHeem0Z/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpHeem0Z/Saros_SSN/Completed drafts
#> /tmp/RtmpHeem0Z/Saros_SSN/Completed drafts/main
#> /tmp/RtmpHeem0Z/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpHeem0Z/Publications
#> /tmp/RtmpHeem0Z/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpHeem0Z/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpHeem0Z/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpHeem0Z/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpHeem0Z/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpHeem0Z/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpHeem0Z/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpHeem0Z/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpHeem0Z/Outreach
#> /tmp/RtmpHeem0Z/Outreach/Research conference presentation
#> /tmp/RtmpHeem0Z/Outreach/Research conference poster
#> /tmp/RtmpHeem0Z/Outreach/Stakeholders and reference group
#> /tmp/RtmpHeem0Z/Outreach/Stakeholders' communication channels
#> /tmp/RtmpHeem0Z/Outreach/Practitioners and special interest channels
#> /tmp/RtmpHeem0Z/Outreach/Public through mass media channels
#> /tmp/RtmpHeem0Z/Other
```
