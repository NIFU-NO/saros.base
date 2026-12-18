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
#> /tmp/Rtmp6zb4mt/Administration
#> /tmp/Rtmp6zb4mt/Administration/Application
#> /tmp/Rtmp6zb4mt/Administration/Application/Call
#> /tmp/Rtmp6zb4mt/Administration/Application/Formalities
#> /tmp/Rtmp6zb4mt/Administration/Application/CVs
#> /tmp/Rtmp6zb4mt/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/Rtmp6zb4mt/Administration/Application/Application
#> /tmp/Rtmp6zb4mt/Administration/Application/Pre-analysis
#> /tmp/Rtmp6zb4mt/Administration/Application/For submission
#> /tmp/Rtmp6zb4mt/Administration/Budget
#> /tmp/Rtmp6zb4mt/Administration/Contracts and agreements
#> /tmp/Rtmp6zb4mt/Administration/Invoices, accounting and receipts
#> /tmp/Rtmp6zb4mt/Administration/Status reports
#> /tmp/Rtmp6zb4mt/Administration/Logo and graphical materials
#> /tmp/Rtmp6zb4mt/Administration/Internal meetings
#> /tmp/Rtmp6zb4mt/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/Rtmp6zb4mt/Administration/Internal meetings/Internal presentations
#> /tmp/Rtmp6zb4mt/Administration/Internal meetings/Minutes
#> /tmp/Rtmp6zb4mt/Materials
#> /tmp/Rtmp6zb4mt/Materials/Overall planning
#> /tmp/Rtmp6zb4mt/Materials/Consent form
#> /tmp/Rtmp6zb4mt/Materials/Ethical-GDPR approval
#> /tmp/Rtmp6zb4mt/Materials/Survey questionnaires
#> /tmp/Rtmp6zb4mt/Materials/Interview guides
#> /tmp/Rtmp6zb4mt/Materials/Interview guides/Staff
#> /tmp/Rtmp6zb4mt/Materials/Interview guides/Pupils
#> /tmp/Rtmp6zb4mt/Materials/Interview guides/Parents
#> /tmp/Rtmp6zb4mt/Materials/Interview guides/Researchers
#> /tmp/Rtmp6zb4mt/Materials/Interview guides/Leaders
#> /tmp/Rtmp6zb4mt/Materials/Interview guides/Teachers
#> /tmp/Rtmp6zb4mt/Materials/Interview guides/Principals
#> /tmp/Rtmp6zb4mt/Materials/Interview guides/Students
#> /tmp/Rtmp6zb4mt/Materials/Interview guides/Population
#> /tmp/Rtmp6zb4mt/Materials/Request of data from
#> /tmp/Rtmp6zb4mt/Materials/Literature review-design
#> /tmp/Rtmp6zb4mt/Materials/Intervention materials
#> /tmp/Rtmp6zb4mt/Materials/Randomizing participants
#> /tmp/Rtmp6zb4mt/Materials/Chapter overviews
#> /tmp/Rtmp6zb4mt/Literature
#> /tmp/Rtmp6zb4mt/Literature/Topic has policy relevance
#> /tmp/Rtmp6zb4mt/Literature/Pure theory and framework
#> /tmp/Rtmp6zb4mt/Literature/Similar empirical studies
#> /tmp/Rtmp6zb4mt/Literature/Similar instruments and guides for data collection
#> /tmp/Rtmp6zb4mt/Literature/Relevant analytic methodology
#> /tmp/Rtmp6zb4mt/Literature/Unprocessed (remove from here)
#> /tmp/Rtmp6zb4mt/Data
#> /tmp/Rtmp6zb4mt/Data/Population data
#> /tmp/Rtmp6zb4mt/Data/Population data/Codebook
#> /tmp/Rtmp6zb4mt/Data/Sampling frame
#> /tmp/Rtmp6zb4mt/Data/Registry data
#> /tmp/Rtmp6zb4mt/Data/Collected respondent lists
#> /tmp/Rtmp6zb4mt/Data/Respondent list for survey system
#> /tmp/Rtmp6zb4mt/Data/Downloaded response data
#> /tmp/Rtmp6zb4mt/Data/Downloaded response data/Codebook
#> /tmp/Rtmp6zb4mt/Data/Qualitative data
#> /tmp/Rtmp6zb4mt/Data/Qualitative data/Interview recordings
#> /tmp/Rtmp6zb4mt/Data/Qualitative data/Observational notes
#> /tmp/Rtmp6zb4mt/Data/Text corpus
#> /tmp/Rtmp6zb4mt/Data/PDF-reports
#> /tmp/Rtmp6zb4mt/Data/Prepared data
#> /tmp/Rtmp6zb4mt/Data/Prepared data/Codebooks
#> /tmp/Rtmp6zb4mt/Saros_SSN
#> /tmp/Rtmp6zb4mt/Saros_SSN/Scripts
#> /tmp/Rtmp6zb4mt/Saros_SSN/Resources
#> /tmp/Rtmp6zb4mt/Saros_SSN/Draft generations
#> /tmp/Rtmp6zb4mt/Saros_SSN/Draft generations/main
#> /tmp/Rtmp6zb4mt/Saros_SSN/Draft generations/Reports
#> /tmp/Rtmp6zb4mt/Saros_SSN/Drafts in editing
#> /tmp/Rtmp6zb4mt/Saros_SSN/Drafts in editing/main
#> /tmp/Rtmp6zb4mt/Saros_SSN/Drafts in editing/Reports
#> /tmp/Rtmp6zb4mt/Saros_SSN/Completed drafts
#> /tmp/Rtmp6zb4mt/Saros_SSN/Completed drafts/main
#> /tmp/Rtmp6zb4mt/Saros_SSN/Completed drafts/Reports
#> /tmp/Rtmp6zb4mt/Publications
#> /tmp/Rtmp6zb4mt/Publications/Paper1-Short title (author initials)
#> /tmp/Rtmp6zb4mt/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/Rtmp6zb4mt/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/Rtmp6zb4mt/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/Rtmp6zb4mt/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/Rtmp6zb4mt/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/Rtmp6zb4mt/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/Rtmp6zb4mt/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/Rtmp6zb4mt/Outreach
#> /tmp/Rtmp6zb4mt/Outreach/Research conference presentation
#> /tmp/Rtmp6zb4mt/Outreach/Research conference poster
#> /tmp/Rtmp6zb4mt/Outreach/Stakeholders and reference group
#> /tmp/Rtmp6zb4mt/Outreach/Stakeholders' communication channels
#> /tmp/Rtmp6zb4mt/Outreach/Practitioners and special interest channels
#> /tmp/Rtmp6zb4mt/Outreach/Public through mass media channels
#> /tmp/Rtmp6zb4mt/Other
```
