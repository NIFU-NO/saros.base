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
#> /tmp/RtmpC9gWEV/Administration
#> /tmp/RtmpC9gWEV/Administration/Application
#> /tmp/RtmpC9gWEV/Administration/Application/Call
#> /tmp/RtmpC9gWEV/Administration/Application/Formalities
#> /tmp/RtmpC9gWEV/Administration/Application/CVs
#> /tmp/RtmpC9gWEV/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpC9gWEV/Administration/Application/Application
#> /tmp/RtmpC9gWEV/Administration/Application/Pre-analysis
#> /tmp/RtmpC9gWEV/Administration/Application/For submission
#> /tmp/RtmpC9gWEV/Administration/Budget
#> /tmp/RtmpC9gWEV/Administration/Contracts and agreements
#> /tmp/RtmpC9gWEV/Administration/Invoices, accounting and receipts
#> /tmp/RtmpC9gWEV/Administration/Status reports
#> /tmp/RtmpC9gWEV/Administration/Logo and graphical materials
#> /tmp/RtmpC9gWEV/Administration/Internal meetings
#> /tmp/RtmpC9gWEV/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpC9gWEV/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpC9gWEV/Administration/Internal meetings/Minutes
#> /tmp/RtmpC9gWEV/Materials
#> /tmp/RtmpC9gWEV/Materials/Overall planning
#> /tmp/RtmpC9gWEV/Materials/Consent form
#> /tmp/RtmpC9gWEV/Materials/Ethical-GDPR approval
#> /tmp/RtmpC9gWEV/Materials/Survey questionnaires
#> /tmp/RtmpC9gWEV/Materials/Interview guides
#> /tmp/RtmpC9gWEV/Materials/Interview guides/Staff
#> /tmp/RtmpC9gWEV/Materials/Interview guides/Pupils
#> /tmp/RtmpC9gWEV/Materials/Interview guides/Parents
#> /tmp/RtmpC9gWEV/Materials/Interview guides/Researchers
#> /tmp/RtmpC9gWEV/Materials/Interview guides/Leaders
#> /tmp/RtmpC9gWEV/Materials/Interview guides/Teachers
#> /tmp/RtmpC9gWEV/Materials/Interview guides/Principals
#> /tmp/RtmpC9gWEV/Materials/Interview guides/Students
#> /tmp/RtmpC9gWEV/Materials/Interview guides/Population
#> /tmp/RtmpC9gWEV/Materials/Request of data from
#> /tmp/RtmpC9gWEV/Materials/Literature review-design
#> /tmp/RtmpC9gWEV/Materials/Intervention materials
#> /tmp/RtmpC9gWEV/Materials/Randomizing participants
#> /tmp/RtmpC9gWEV/Materials/Chapter overviews
#> /tmp/RtmpC9gWEV/Literature
#> /tmp/RtmpC9gWEV/Literature/Topic has policy relevance
#> /tmp/RtmpC9gWEV/Literature/Pure theory and framework
#> /tmp/RtmpC9gWEV/Literature/Similar empirical studies
#> /tmp/RtmpC9gWEV/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpC9gWEV/Literature/Relevant analytic methodology
#> /tmp/RtmpC9gWEV/Literature/Unprocessed (remove from here)
#> /tmp/RtmpC9gWEV/Data
#> /tmp/RtmpC9gWEV/Data/Population data
#> /tmp/RtmpC9gWEV/Data/Population data/Codebook
#> /tmp/RtmpC9gWEV/Data/Sampling frame
#> /tmp/RtmpC9gWEV/Data/Registry data
#> /tmp/RtmpC9gWEV/Data/Collected respondent lists
#> /tmp/RtmpC9gWEV/Data/Respondent list for survey system
#> /tmp/RtmpC9gWEV/Data/Downloaded response data
#> /tmp/RtmpC9gWEV/Data/Downloaded response data/Codebook
#> /tmp/RtmpC9gWEV/Data/Qualitative data
#> /tmp/RtmpC9gWEV/Data/Qualitative data/Interview recordings
#> /tmp/RtmpC9gWEV/Data/Qualitative data/Observational notes
#> /tmp/RtmpC9gWEV/Data/Text corpus
#> /tmp/RtmpC9gWEV/Data/PDF-reports
#> /tmp/RtmpC9gWEV/Data/Prepared data
#> /tmp/RtmpC9gWEV/Data/Prepared data/Codebooks
#> /tmp/RtmpC9gWEV/Saros_SSN
#> /tmp/RtmpC9gWEV/Saros_SSN/Scripts
#> /tmp/RtmpC9gWEV/Saros_SSN/Resources
#> /tmp/RtmpC9gWEV/Saros_SSN/Draft generations
#> /tmp/RtmpC9gWEV/Saros_SSN/Draft generations/main
#> /tmp/RtmpC9gWEV/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpC9gWEV/Saros_SSN/Drafts in editing
#> /tmp/RtmpC9gWEV/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpC9gWEV/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpC9gWEV/Saros_SSN/Completed drafts
#> /tmp/RtmpC9gWEV/Saros_SSN/Completed drafts/main
#> /tmp/RtmpC9gWEV/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpC9gWEV/Publications
#> /tmp/RtmpC9gWEV/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpC9gWEV/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpC9gWEV/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpC9gWEV/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpC9gWEV/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpC9gWEV/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpC9gWEV/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpC9gWEV/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpC9gWEV/Outreach
#> /tmp/RtmpC9gWEV/Outreach/Research conference presentation
#> /tmp/RtmpC9gWEV/Outreach/Research conference poster
#> /tmp/RtmpC9gWEV/Outreach/Stakeholders and reference group
#> /tmp/RtmpC9gWEV/Outreach/Stakeholders' communication channels
#> /tmp/RtmpC9gWEV/Outreach/Practitioners and special interest channels
#> /tmp/RtmpC9gWEV/Outreach/Public through mass media channels
#> /tmp/RtmpC9gWEV/Other
```
