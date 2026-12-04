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
#> /tmp/RtmpvibTG4/Administration
#> /tmp/RtmpvibTG4/Administration/Application
#> /tmp/RtmpvibTG4/Administration/Application/Call
#> /tmp/RtmpvibTG4/Administration/Application/Formalities
#> /tmp/RtmpvibTG4/Administration/Application/CVs
#> /tmp/RtmpvibTG4/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpvibTG4/Administration/Application/Application
#> /tmp/RtmpvibTG4/Administration/Application/Pre-analysis
#> /tmp/RtmpvibTG4/Administration/Application/For submission
#> /tmp/RtmpvibTG4/Administration/Budget
#> /tmp/RtmpvibTG4/Administration/Contracts and agreements
#> /tmp/RtmpvibTG4/Administration/Invoices, accounting and receipts
#> /tmp/RtmpvibTG4/Administration/Status reports
#> /tmp/RtmpvibTG4/Administration/Logo and graphical materials
#> /tmp/RtmpvibTG4/Administration/Internal meetings
#> /tmp/RtmpvibTG4/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpvibTG4/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpvibTG4/Administration/Internal meetings/Minutes
#> /tmp/RtmpvibTG4/Materials
#> /tmp/RtmpvibTG4/Materials/Overall planning
#> /tmp/RtmpvibTG4/Materials/Consent form
#> /tmp/RtmpvibTG4/Materials/Ethical-GDPR approval
#> /tmp/RtmpvibTG4/Materials/Survey questionnaires
#> /tmp/RtmpvibTG4/Materials/Interview guides
#> /tmp/RtmpvibTG4/Materials/Interview guides/Staff
#> /tmp/RtmpvibTG4/Materials/Interview guides/Pupils
#> /tmp/RtmpvibTG4/Materials/Interview guides/Parents
#> /tmp/RtmpvibTG4/Materials/Interview guides/Researchers
#> /tmp/RtmpvibTG4/Materials/Interview guides/Leaders
#> /tmp/RtmpvibTG4/Materials/Interview guides/Teachers
#> /tmp/RtmpvibTG4/Materials/Interview guides/Principals
#> /tmp/RtmpvibTG4/Materials/Interview guides/Students
#> /tmp/RtmpvibTG4/Materials/Interview guides/Population
#> /tmp/RtmpvibTG4/Materials/Request of data from
#> /tmp/RtmpvibTG4/Materials/Literature review-design
#> /tmp/RtmpvibTG4/Materials/Intervention materials
#> /tmp/RtmpvibTG4/Materials/Randomizing participants
#> /tmp/RtmpvibTG4/Materials/Chapter overviews
#> /tmp/RtmpvibTG4/Literature
#> /tmp/RtmpvibTG4/Literature/Topic has policy relevance
#> /tmp/RtmpvibTG4/Literature/Pure theory and framework
#> /tmp/RtmpvibTG4/Literature/Similar empirical studies
#> /tmp/RtmpvibTG4/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpvibTG4/Literature/Relevant analytic methodology
#> /tmp/RtmpvibTG4/Literature/Unprocessed (remove from here)
#> /tmp/RtmpvibTG4/Data
#> /tmp/RtmpvibTG4/Data/Population data
#> /tmp/RtmpvibTG4/Data/Population data/Codebook
#> /tmp/RtmpvibTG4/Data/Sampling frame
#> /tmp/RtmpvibTG4/Data/Registry data
#> /tmp/RtmpvibTG4/Data/Collected respondent lists
#> /tmp/RtmpvibTG4/Data/Respondent list for survey system
#> /tmp/RtmpvibTG4/Data/Downloaded response data
#> /tmp/RtmpvibTG4/Data/Downloaded response data/Codebook
#> /tmp/RtmpvibTG4/Data/Qualitative data
#> /tmp/RtmpvibTG4/Data/Qualitative data/Interview recordings
#> /tmp/RtmpvibTG4/Data/Qualitative data/Observational notes
#> /tmp/RtmpvibTG4/Data/Text corpus
#> /tmp/RtmpvibTG4/Data/PDF-reports
#> /tmp/RtmpvibTG4/Data/Prepared data
#> /tmp/RtmpvibTG4/Data/Prepared data/Codebooks
#> /tmp/RtmpvibTG4/Saros_SSN
#> /tmp/RtmpvibTG4/Saros_SSN/Scripts
#> /tmp/RtmpvibTG4/Saros_SSN/Resources
#> /tmp/RtmpvibTG4/Saros_SSN/Draft generations
#> /tmp/RtmpvibTG4/Saros_SSN/Draft generations/main
#> /tmp/RtmpvibTG4/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpvibTG4/Saros_SSN/Drafts in editing
#> /tmp/RtmpvibTG4/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpvibTG4/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpvibTG4/Saros_SSN/Completed drafts
#> /tmp/RtmpvibTG4/Saros_SSN/Completed drafts/main
#> /tmp/RtmpvibTG4/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpvibTG4/Publications
#> /tmp/RtmpvibTG4/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpvibTG4/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpvibTG4/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpvibTG4/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpvibTG4/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpvibTG4/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpvibTG4/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpvibTG4/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpvibTG4/Outreach
#> /tmp/RtmpvibTG4/Outreach/Research conference presentation
#> /tmp/RtmpvibTG4/Outreach/Research conference poster
#> /tmp/RtmpvibTG4/Outreach/Stakeholders and reference group
#> /tmp/RtmpvibTG4/Outreach/Stakeholders' communication channels
#> /tmp/RtmpvibTG4/Outreach/Practitioners and special interest channels
#> /tmp/RtmpvibTG4/Outreach/Public through mass media channels
#> /tmp/RtmpvibTG4/Other
```
