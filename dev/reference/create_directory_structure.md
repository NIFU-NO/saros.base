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
#> /tmp/RtmpLvCarY/Administration
#> /tmp/RtmpLvCarY/Administration/Application
#> /tmp/RtmpLvCarY/Administration/Application/Call
#> /tmp/RtmpLvCarY/Administration/Application/Formalities
#> /tmp/RtmpLvCarY/Administration/Application/CVs
#> /tmp/RtmpLvCarY/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpLvCarY/Administration/Application/Application
#> /tmp/RtmpLvCarY/Administration/Application/Pre-analysis
#> /tmp/RtmpLvCarY/Administration/Application/For submission
#> /tmp/RtmpLvCarY/Administration/Budget
#> /tmp/RtmpLvCarY/Administration/Contracts and agreements
#> /tmp/RtmpLvCarY/Administration/Invoices, accounting and receipts
#> /tmp/RtmpLvCarY/Administration/Status reports
#> /tmp/RtmpLvCarY/Administration/Logo and graphical materials
#> /tmp/RtmpLvCarY/Administration/Internal meetings
#> /tmp/RtmpLvCarY/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpLvCarY/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpLvCarY/Administration/Internal meetings/Minutes
#> /tmp/RtmpLvCarY/Materials
#> /tmp/RtmpLvCarY/Materials/Overall planning
#> /tmp/RtmpLvCarY/Materials/Consent form
#> /tmp/RtmpLvCarY/Materials/Ethical-GDPR approval
#> /tmp/RtmpLvCarY/Materials/Survey questionnaires
#> /tmp/RtmpLvCarY/Materials/Interview guides
#> /tmp/RtmpLvCarY/Materials/Interview guides/Staff
#> /tmp/RtmpLvCarY/Materials/Interview guides/Pupils
#> /tmp/RtmpLvCarY/Materials/Interview guides/Parents
#> /tmp/RtmpLvCarY/Materials/Interview guides/Researchers
#> /tmp/RtmpLvCarY/Materials/Interview guides/Leaders
#> /tmp/RtmpLvCarY/Materials/Interview guides/Teachers
#> /tmp/RtmpLvCarY/Materials/Interview guides/Principals
#> /tmp/RtmpLvCarY/Materials/Interview guides/Students
#> /tmp/RtmpLvCarY/Materials/Interview guides/Population
#> /tmp/RtmpLvCarY/Materials/Request of data from
#> /tmp/RtmpLvCarY/Materials/Literature review-design
#> /tmp/RtmpLvCarY/Materials/Intervention materials
#> /tmp/RtmpLvCarY/Materials/Randomizing participants
#> /tmp/RtmpLvCarY/Materials/Chapter overviews
#> /tmp/RtmpLvCarY/Literature
#> /tmp/RtmpLvCarY/Literature/Topic has policy relevance
#> /tmp/RtmpLvCarY/Literature/Pure theory and framework
#> /tmp/RtmpLvCarY/Literature/Similar empirical studies
#> /tmp/RtmpLvCarY/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpLvCarY/Literature/Relevant analytic methodology
#> /tmp/RtmpLvCarY/Literature/Unprocessed (remove from here)
#> /tmp/RtmpLvCarY/Data
#> /tmp/RtmpLvCarY/Data/Population data
#> /tmp/RtmpLvCarY/Data/Population data/Codebook
#> /tmp/RtmpLvCarY/Data/Sampling frame
#> /tmp/RtmpLvCarY/Data/Registry data
#> /tmp/RtmpLvCarY/Data/Collected respondent lists
#> /tmp/RtmpLvCarY/Data/Respondent list for survey system
#> /tmp/RtmpLvCarY/Data/Downloaded response data
#> /tmp/RtmpLvCarY/Data/Downloaded response data/Codebook
#> /tmp/RtmpLvCarY/Data/Qualitative data
#> /tmp/RtmpLvCarY/Data/Qualitative data/Interview recordings
#> /tmp/RtmpLvCarY/Data/Qualitative data/Observational notes
#> /tmp/RtmpLvCarY/Data/Text corpus
#> /tmp/RtmpLvCarY/Data/PDF-reports
#> /tmp/RtmpLvCarY/Data/Prepared data
#> /tmp/RtmpLvCarY/Data/Prepared data/Codebooks
#> /tmp/RtmpLvCarY/Saros_SSN
#> /tmp/RtmpLvCarY/Saros_SSN/Scripts
#> /tmp/RtmpLvCarY/Saros_SSN/Resources
#> /tmp/RtmpLvCarY/Saros_SSN/Draft generations
#> /tmp/RtmpLvCarY/Saros_SSN/Draft generations/main
#> /tmp/RtmpLvCarY/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpLvCarY/Saros_SSN/Drafts in editing
#> /tmp/RtmpLvCarY/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpLvCarY/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpLvCarY/Saros_SSN/Completed drafts
#> /tmp/RtmpLvCarY/Saros_SSN/Completed drafts/main
#> /tmp/RtmpLvCarY/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpLvCarY/Publications
#> /tmp/RtmpLvCarY/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpLvCarY/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpLvCarY/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpLvCarY/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpLvCarY/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpLvCarY/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpLvCarY/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpLvCarY/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpLvCarY/Outreach
#> /tmp/RtmpLvCarY/Outreach/Research conference presentation
#> /tmp/RtmpLvCarY/Outreach/Research conference poster
#> /tmp/RtmpLvCarY/Outreach/Stakeholders and reference group
#> /tmp/RtmpLvCarY/Outreach/Stakeholders' communication channels
#> /tmp/RtmpLvCarY/Outreach/Practitioners and special interest channels
#> /tmp/RtmpLvCarY/Outreach/Public through mass media channels
#> /tmp/RtmpLvCarY/Other
```
