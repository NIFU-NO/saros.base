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
#> /tmp/RtmpoKzKmE/Administration
#> /tmp/RtmpoKzKmE/Administration/Application
#> /tmp/RtmpoKzKmE/Administration/Application/Call
#> /tmp/RtmpoKzKmE/Administration/Application/Formalities
#> /tmp/RtmpoKzKmE/Administration/Application/CVs
#> /tmp/RtmpoKzKmE/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpoKzKmE/Administration/Application/Application
#> /tmp/RtmpoKzKmE/Administration/Application/Pre-analysis
#> /tmp/RtmpoKzKmE/Administration/Application/For submission
#> /tmp/RtmpoKzKmE/Administration/Budget
#> /tmp/RtmpoKzKmE/Administration/Contracts and agreements
#> /tmp/RtmpoKzKmE/Administration/Invoices, accounting and receipts
#> /tmp/RtmpoKzKmE/Administration/Status reports
#> /tmp/RtmpoKzKmE/Administration/Logo and graphical materials
#> /tmp/RtmpoKzKmE/Administration/Internal meetings
#> /tmp/RtmpoKzKmE/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpoKzKmE/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpoKzKmE/Administration/Internal meetings/Minutes
#> /tmp/RtmpoKzKmE/Materials
#> /tmp/RtmpoKzKmE/Materials/Overall planning
#> /tmp/RtmpoKzKmE/Materials/Consent form
#> /tmp/RtmpoKzKmE/Materials/Ethical-GDPR approval
#> /tmp/RtmpoKzKmE/Materials/Survey questionnaires
#> /tmp/RtmpoKzKmE/Materials/Interview guides
#> /tmp/RtmpoKzKmE/Materials/Interview guides/Staff
#> /tmp/RtmpoKzKmE/Materials/Interview guides/Pupils
#> /tmp/RtmpoKzKmE/Materials/Interview guides/Parents
#> /tmp/RtmpoKzKmE/Materials/Interview guides/Researchers
#> /tmp/RtmpoKzKmE/Materials/Interview guides/Leaders
#> /tmp/RtmpoKzKmE/Materials/Interview guides/Teachers
#> /tmp/RtmpoKzKmE/Materials/Interview guides/Principals
#> /tmp/RtmpoKzKmE/Materials/Interview guides/Students
#> /tmp/RtmpoKzKmE/Materials/Interview guides/Population
#> /tmp/RtmpoKzKmE/Materials/Request of data from
#> /tmp/RtmpoKzKmE/Materials/Literature review-design
#> /tmp/RtmpoKzKmE/Materials/Intervention materials
#> /tmp/RtmpoKzKmE/Materials/Randomizing participants
#> /tmp/RtmpoKzKmE/Materials/Chapter overviews
#> /tmp/RtmpoKzKmE/Literature
#> /tmp/RtmpoKzKmE/Literature/Topic has policy relevance
#> /tmp/RtmpoKzKmE/Literature/Pure theory and framework
#> /tmp/RtmpoKzKmE/Literature/Similar empirical studies
#> /tmp/RtmpoKzKmE/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpoKzKmE/Literature/Relevant analytic methodology
#> /tmp/RtmpoKzKmE/Literature/Unprocessed (remove from here)
#> /tmp/RtmpoKzKmE/Data
#> /tmp/RtmpoKzKmE/Data/Population data
#> /tmp/RtmpoKzKmE/Data/Population data/Codebook
#> /tmp/RtmpoKzKmE/Data/Sampling frame
#> /tmp/RtmpoKzKmE/Data/Registry data
#> /tmp/RtmpoKzKmE/Data/Collected respondent lists
#> /tmp/RtmpoKzKmE/Data/Respondent list for survey system
#> /tmp/RtmpoKzKmE/Data/Downloaded response data
#> /tmp/RtmpoKzKmE/Data/Downloaded response data/Codebook
#> /tmp/RtmpoKzKmE/Data/Qualitative data
#> /tmp/RtmpoKzKmE/Data/Qualitative data/Interview recordings
#> /tmp/RtmpoKzKmE/Data/Qualitative data/Observational notes
#> /tmp/RtmpoKzKmE/Data/Text corpus
#> /tmp/RtmpoKzKmE/Data/PDF-reports
#> /tmp/RtmpoKzKmE/Data/Prepared data
#> /tmp/RtmpoKzKmE/Data/Prepared data/Codebooks
#> /tmp/RtmpoKzKmE/Saros_SSN
#> /tmp/RtmpoKzKmE/Saros_SSN/Scripts
#> /tmp/RtmpoKzKmE/Saros_SSN/Resources
#> /tmp/RtmpoKzKmE/Saros_SSN/Draft generations
#> /tmp/RtmpoKzKmE/Saros_SSN/Draft generations/main
#> /tmp/RtmpoKzKmE/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpoKzKmE/Saros_SSN/Drafts in editing
#> /tmp/RtmpoKzKmE/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpoKzKmE/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpoKzKmE/Saros_SSN/Completed drafts
#> /tmp/RtmpoKzKmE/Saros_SSN/Completed drafts/main
#> /tmp/RtmpoKzKmE/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpoKzKmE/Publications
#> /tmp/RtmpoKzKmE/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpoKzKmE/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpoKzKmE/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpoKzKmE/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpoKzKmE/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpoKzKmE/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpoKzKmE/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpoKzKmE/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpoKzKmE/Outreach
#> /tmp/RtmpoKzKmE/Outreach/Research conference presentation
#> /tmp/RtmpoKzKmE/Outreach/Research conference poster
#> /tmp/RtmpoKzKmE/Outreach/Stakeholders and reference group
#> /tmp/RtmpoKzKmE/Outreach/Stakeholders' communication channels
#> /tmp/RtmpoKzKmE/Outreach/Practitioners and special interest channels
#> /tmp/RtmpoKzKmE/Outreach/Public through mass media channels
#> /tmp/RtmpoKzKmE/Other
```
