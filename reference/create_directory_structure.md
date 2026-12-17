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
#> /tmp/RtmpXpVzJ6/Administration
#> /tmp/RtmpXpVzJ6/Administration/Application
#> /tmp/RtmpXpVzJ6/Administration/Application/Call
#> /tmp/RtmpXpVzJ6/Administration/Application/Formalities
#> /tmp/RtmpXpVzJ6/Administration/Application/CVs
#> /tmp/RtmpXpVzJ6/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpXpVzJ6/Administration/Application/Application
#> /tmp/RtmpXpVzJ6/Administration/Application/Pre-analysis
#> /tmp/RtmpXpVzJ6/Administration/Application/For submission
#> /tmp/RtmpXpVzJ6/Administration/Budget
#> /tmp/RtmpXpVzJ6/Administration/Contracts and agreements
#> /tmp/RtmpXpVzJ6/Administration/Invoices, accounting and receipts
#> /tmp/RtmpXpVzJ6/Administration/Status reports
#> /tmp/RtmpXpVzJ6/Administration/Logo and graphical materials
#> /tmp/RtmpXpVzJ6/Administration/Internal meetings
#> /tmp/RtmpXpVzJ6/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpXpVzJ6/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpXpVzJ6/Administration/Internal meetings/Minutes
#> /tmp/RtmpXpVzJ6/Materials
#> /tmp/RtmpXpVzJ6/Materials/Overall planning
#> /tmp/RtmpXpVzJ6/Materials/Consent form
#> /tmp/RtmpXpVzJ6/Materials/Ethical-GDPR approval
#> /tmp/RtmpXpVzJ6/Materials/Survey questionnaires
#> /tmp/RtmpXpVzJ6/Materials/Interview guides
#> /tmp/RtmpXpVzJ6/Materials/Interview guides/Staff
#> /tmp/RtmpXpVzJ6/Materials/Interview guides/Pupils
#> /tmp/RtmpXpVzJ6/Materials/Interview guides/Parents
#> /tmp/RtmpXpVzJ6/Materials/Interview guides/Researchers
#> /tmp/RtmpXpVzJ6/Materials/Interview guides/Leaders
#> /tmp/RtmpXpVzJ6/Materials/Interview guides/Teachers
#> /tmp/RtmpXpVzJ6/Materials/Interview guides/Principals
#> /tmp/RtmpXpVzJ6/Materials/Interview guides/Students
#> /tmp/RtmpXpVzJ6/Materials/Interview guides/Population
#> /tmp/RtmpXpVzJ6/Materials/Request of data from
#> /tmp/RtmpXpVzJ6/Materials/Literature review-design
#> /tmp/RtmpXpVzJ6/Materials/Intervention materials
#> /tmp/RtmpXpVzJ6/Materials/Randomizing participants
#> /tmp/RtmpXpVzJ6/Materials/Chapter overviews
#> /tmp/RtmpXpVzJ6/Literature
#> /tmp/RtmpXpVzJ6/Literature/Topic has policy relevance
#> /tmp/RtmpXpVzJ6/Literature/Pure theory and framework
#> /tmp/RtmpXpVzJ6/Literature/Similar empirical studies
#> /tmp/RtmpXpVzJ6/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpXpVzJ6/Literature/Relevant analytic methodology
#> /tmp/RtmpXpVzJ6/Literature/Unprocessed (remove from here)
#> /tmp/RtmpXpVzJ6/Data
#> /tmp/RtmpXpVzJ6/Data/Population data
#> /tmp/RtmpXpVzJ6/Data/Population data/Codebook
#> /tmp/RtmpXpVzJ6/Data/Sampling frame
#> /tmp/RtmpXpVzJ6/Data/Registry data
#> /tmp/RtmpXpVzJ6/Data/Collected respondent lists
#> /tmp/RtmpXpVzJ6/Data/Respondent list for survey system
#> /tmp/RtmpXpVzJ6/Data/Downloaded response data
#> /tmp/RtmpXpVzJ6/Data/Downloaded response data/Codebook
#> /tmp/RtmpXpVzJ6/Data/Qualitative data
#> /tmp/RtmpXpVzJ6/Data/Qualitative data/Interview recordings
#> /tmp/RtmpXpVzJ6/Data/Qualitative data/Observational notes
#> /tmp/RtmpXpVzJ6/Data/Text corpus
#> /tmp/RtmpXpVzJ6/Data/PDF-reports
#> /tmp/RtmpXpVzJ6/Data/Prepared data
#> /tmp/RtmpXpVzJ6/Data/Prepared data/Codebooks
#> /tmp/RtmpXpVzJ6/Saros_SSN
#> /tmp/RtmpXpVzJ6/Saros_SSN/Scripts
#> /tmp/RtmpXpVzJ6/Saros_SSN/Resources
#> /tmp/RtmpXpVzJ6/Saros_SSN/Draft generations
#> /tmp/RtmpXpVzJ6/Saros_SSN/Draft generations/main
#> /tmp/RtmpXpVzJ6/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpXpVzJ6/Saros_SSN/Drafts in editing
#> /tmp/RtmpXpVzJ6/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpXpVzJ6/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpXpVzJ6/Saros_SSN/Completed drafts
#> /tmp/RtmpXpVzJ6/Saros_SSN/Completed drafts/main
#> /tmp/RtmpXpVzJ6/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpXpVzJ6/Publications
#> /tmp/RtmpXpVzJ6/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpXpVzJ6/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpXpVzJ6/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpXpVzJ6/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpXpVzJ6/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpXpVzJ6/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpXpVzJ6/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpXpVzJ6/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpXpVzJ6/Outreach
#> /tmp/RtmpXpVzJ6/Outreach/Research conference presentation
#> /tmp/RtmpXpVzJ6/Outreach/Research conference poster
#> /tmp/RtmpXpVzJ6/Outreach/Stakeholders and reference group
#> /tmp/RtmpXpVzJ6/Outreach/Stakeholders' communication channels
#> /tmp/RtmpXpVzJ6/Outreach/Practitioners and special interest channels
#> /tmp/RtmpXpVzJ6/Outreach/Public through mass media channels
#> /tmp/RtmpXpVzJ6/Other
```
