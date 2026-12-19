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
#> /tmp/Rtmp52Zflg/Administration
#> /tmp/Rtmp52Zflg/Administration/Application
#> /tmp/Rtmp52Zflg/Administration/Application/Call
#> /tmp/Rtmp52Zflg/Administration/Application/Formalities
#> /tmp/Rtmp52Zflg/Administration/Application/CVs
#> /tmp/Rtmp52Zflg/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp52Zflg/Administration/Application/Application
#> /tmp/Rtmp52Zflg/Administration/Application/Pre-analysis
#> /tmp/Rtmp52Zflg/Administration/Application/For submission
#> /tmp/Rtmp52Zflg/Administration/Budget
#> /tmp/Rtmp52Zflg/Administration/Contracts and agreements
#> /tmp/Rtmp52Zflg/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp52Zflg/Administration/Status reports
#> /tmp/Rtmp52Zflg/Administration/Logo and graphical materials
#> /tmp/Rtmp52Zflg/Administration/Internal meetings
#> /tmp/Rtmp52Zflg/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp52Zflg/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp52Zflg/Administration/Internal meetings/Minutes
#> /tmp/Rtmp52Zflg/Materials
#> /tmp/Rtmp52Zflg/Materials/Overall planning
#> /tmp/Rtmp52Zflg/Materials/Consent form
#> /tmp/Rtmp52Zflg/Materials/Ethical-GDPR approval
#> /tmp/Rtmp52Zflg/Materials/Survey questionnaires
#> /tmp/Rtmp52Zflg/Materials/Interview guides
#> /tmp/Rtmp52Zflg/Materials/Interview guides/Staff
#> /tmp/Rtmp52Zflg/Materials/Interview guides/Pupils
#> /tmp/Rtmp52Zflg/Materials/Interview guides/Parents
#> /tmp/Rtmp52Zflg/Materials/Interview guides/Researchers
#> /tmp/Rtmp52Zflg/Materials/Interview guides/Leaders
#> /tmp/Rtmp52Zflg/Materials/Interview guides/Teachers
#> /tmp/Rtmp52Zflg/Materials/Interview guides/Principals
#> /tmp/Rtmp52Zflg/Materials/Interview guides/Students
#> /tmp/Rtmp52Zflg/Materials/Interview guides/Population
#> /tmp/Rtmp52Zflg/Materials/Request of data from
#> /tmp/Rtmp52Zflg/Materials/Literature review-design
#> /tmp/Rtmp52Zflg/Materials/Intervention materials
#> /tmp/Rtmp52Zflg/Materials/Randomizing participants
#> /tmp/Rtmp52Zflg/Materials/Chapter overviews
#> /tmp/Rtmp52Zflg/Literature
#> /tmp/Rtmp52Zflg/Literature/Topic has policy relevance
#> /tmp/Rtmp52Zflg/Literature/Pure theory and framework
#> /tmp/Rtmp52Zflg/Literature/Similar empirical studies
#> /tmp/Rtmp52Zflg/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp52Zflg/Literature/Relevant analytic methodology
#> /tmp/Rtmp52Zflg/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp52Zflg/Data
#> /tmp/Rtmp52Zflg/Data/Population data
#> /tmp/Rtmp52Zflg/Data/Population data/Codebook
#> /tmp/Rtmp52Zflg/Data/Sampling frame
#> /tmp/Rtmp52Zflg/Data/Registry data
#> /tmp/Rtmp52Zflg/Data/Collected respondent lists
#> /tmp/Rtmp52Zflg/Data/Respondent list for survey system
#> /tmp/Rtmp52Zflg/Data/Downloaded response data
#> /tmp/Rtmp52Zflg/Data/Downloaded response data/Codebook
#> /tmp/Rtmp52Zflg/Data/Qualitative data
#> /tmp/Rtmp52Zflg/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp52Zflg/Data/Qualitative data/Observational notes
#> /tmp/Rtmp52Zflg/Data/Text corpus
#> /tmp/Rtmp52Zflg/Data/PDF-reports
#> /tmp/Rtmp52Zflg/Data/Prepared data
#> /tmp/Rtmp52Zflg/Data/Prepared data/Codebooks
#> /tmp/Rtmp52Zflg/Saros_SSN
#> /tmp/Rtmp52Zflg/Saros_SSN/Scripts
#> /tmp/Rtmp52Zflg/Saros_SSN/Resources
#> /tmp/Rtmp52Zflg/Saros_SSN/Draft generations
#> /tmp/Rtmp52Zflg/Saros_SSN/Draft generations/main
#> /tmp/Rtmp52Zflg/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp52Zflg/Saros_SSN/Drafts in editing
#> /tmp/Rtmp52Zflg/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp52Zflg/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp52Zflg/Saros_SSN/Completed drafts
#> /tmp/Rtmp52Zflg/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp52Zflg/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp52Zflg/Publications
#> /tmp/Rtmp52Zflg/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp52Zflg/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp52Zflg/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp52Zflg/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp52Zflg/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp52Zflg/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp52Zflg/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp52Zflg/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp52Zflg/Outreach
#> /tmp/Rtmp52Zflg/Outreach/Research conference presentation
#> /tmp/Rtmp52Zflg/Outreach/Research conference poster
#> /tmp/Rtmp52Zflg/Outreach/Stakeholders and reference group
#> /tmp/Rtmp52Zflg/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp52Zflg/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp52Zflg/Outreach/Public through mass media channels
#> /tmp/Rtmp52Zflg/Other
```
