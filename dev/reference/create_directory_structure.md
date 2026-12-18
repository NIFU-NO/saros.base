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
#> /tmp/Rtmp3mqu4F/Administration
#> /tmp/Rtmp3mqu4F/Administration/Application
#> /tmp/Rtmp3mqu4F/Administration/Application/Call
#> /tmp/Rtmp3mqu4F/Administration/Application/Formalities
#> /tmp/Rtmp3mqu4F/Administration/Application/CVs
#> /tmp/Rtmp3mqu4F/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp3mqu4F/Administration/Application/Application
#> /tmp/Rtmp3mqu4F/Administration/Application/Pre-analysis
#> /tmp/Rtmp3mqu4F/Administration/Application/For submission
#> /tmp/Rtmp3mqu4F/Administration/Budget
#> /tmp/Rtmp3mqu4F/Administration/Contracts and agreements
#> /tmp/Rtmp3mqu4F/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp3mqu4F/Administration/Status reports
#> /tmp/Rtmp3mqu4F/Administration/Logo and graphical materials
#> /tmp/Rtmp3mqu4F/Administration/Internal meetings
#> /tmp/Rtmp3mqu4F/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp3mqu4F/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp3mqu4F/Administration/Internal meetings/Minutes
#> /tmp/Rtmp3mqu4F/Materials
#> /tmp/Rtmp3mqu4F/Materials/Overall planning
#> /tmp/Rtmp3mqu4F/Materials/Consent form
#> /tmp/Rtmp3mqu4F/Materials/Ethical-GDPR approval
#> /tmp/Rtmp3mqu4F/Materials/Survey questionnaires
#> /tmp/Rtmp3mqu4F/Materials/Interview guides
#> /tmp/Rtmp3mqu4F/Materials/Interview guides/Staff
#> /tmp/Rtmp3mqu4F/Materials/Interview guides/Pupils
#> /tmp/Rtmp3mqu4F/Materials/Interview guides/Parents
#> /tmp/Rtmp3mqu4F/Materials/Interview guides/Researchers
#> /tmp/Rtmp3mqu4F/Materials/Interview guides/Leaders
#> /tmp/Rtmp3mqu4F/Materials/Interview guides/Teachers
#> /tmp/Rtmp3mqu4F/Materials/Interview guides/Principals
#> /tmp/Rtmp3mqu4F/Materials/Interview guides/Students
#> /tmp/Rtmp3mqu4F/Materials/Interview guides/Population
#> /tmp/Rtmp3mqu4F/Materials/Request of data from
#> /tmp/Rtmp3mqu4F/Materials/Literature review-design
#> /tmp/Rtmp3mqu4F/Materials/Intervention materials
#> /tmp/Rtmp3mqu4F/Materials/Randomizing participants
#> /tmp/Rtmp3mqu4F/Materials/Chapter overviews
#> /tmp/Rtmp3mqu4F/Literature
#> /tmp/Rtmp3mqu4F/Literature/Topic has policy relevance
#> /tmp/Rtmp3mqu4F/Literature/Pure theory and framework
#> /tmp/Rtmp3mqu4F/Literature/Similar empirical studies
#> /tmp/Rtmp3mqu4F/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp3mqu4F/Literature/Relevant analytic methodology
#> /tmp/Rtmp3mqu4F/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp3mqu4F/Data
#> /tmp/Rtmp3mqu4F/Data/Population data
#> /tmp/Rtmp3mqu4F/Data/Population data/Codebook
#> /tmp/Rtmp3mqu4F/Data/Sampling frame
#> /tmp/Rtmp3mqu4F/Data/Registry data
#> /tmp/Rtmp3mqu4F/Data/Collected respondent lists
#> /tmp/Rtmp3mqu4F/Data/Respondent list for survey system
#> /tmp/Rtmp3mqu4F/Data/Downloaded response data
#> /tmp/Rtmp3mqu4F/Data/Downloaded response data/Codebook
#> /tmp/Rtmp3mqu4F/Data/Qualitative data
#> /tmp/Rtmp3mqu4F/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp3mqu4F/Data/Qualitative data/Observational notes
#> /tmp/Rtmp3mqu4F/Data/Text corpus
#> /tmp/Rtmp3mqu4F/Data/PDF-reports
#> /tmp/Rtmp3mqu4F/Data/Prepared data
#> /tmp/Rtmp3mqu4F/Data/Prepared data/Codebooks
#> /tmp/Rtmp3mqu4F/Saros_SSN
#> /tmp/Rtmp3mqu4F/Saros_SSN/Scripts
#> /tmp/Rtmp3mqu4F/Saros_SSN/Resources
#> /tmp/Rtmp3mqu4F/Saros_SSN/Draft generations
#> /tmp/Rtmp3mqu4F/Saros_SSN/Draft generations/main
#> /tmp/Rtmp3mqu4F/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp3mqu4F/Saros_SSN/Drafts in editing
#> /tmp/Rtmp3mqu4F/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp3mqu4F/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp3mqu4F/Saros_SSN/Completed drafts
#> /tmp/Rtmp3mqu4F/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp3mqu4F/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp3mqu4F/Publications
#> /tmp/Rtmp3mqu4F/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp3mqu4F/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp3mqu4F/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp3mqu4F/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp3mqu4F/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp3mqu4F/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp3mqu4F/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp3mqu4F/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp3mqu4F/Outreach
#> /tmp/Rtmp3mqu4F/Outreach/Research conference presentation
#> /tmp/Rtmp3mqu4F/Outreach/Research conference poster
#> /tmp/Rtmp3mqu4F/Outreach/Stakeholders and reference group
#> /tmp/Rtmp3mqu4F/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp3mqu4F/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp3mqu4F/Outreach/Public through mass media channels
#> /tmp/Rtmp3mqu4F/Other
```
