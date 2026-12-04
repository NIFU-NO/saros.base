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
#> /tmp/RtmpAj1kPT/Administration
#> /tmp/RtmpAj1kPT/Administration/Application
#> /tmp/RtmpAj1kPT/Administration/Application/Call
#> /tmp/RtmpAj1kPT/Administration/Application/Formalities
#> /tmp/RtmpAj1kPT/Administration/Application/CVs
#> /tmp/RtmpAj1kPT/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpAj1kPT/Administration/Application/Application
#> /tmp/RtmpAj1kPT/Administration/Application/Pre-analysis
#> /tmp/RtmpAj1kPT/Administration/Application/For submission
#> /tmp/RtmpAj1kPT/Administration/Budget
#> /tmp/RtmpAj1kPT/Administration/Contracts and agreements
#> /tmp/RtmpAj1kPT/Administration/Invoices, accounting and receipts
#> /tmp/RtmpAj1kPT/Administration/Status reports
#> /tmp/RtmpAj1kPT/Administration/Logo and graphical materials
#> /tmp/RtmpAj1kPT/Administration/Internal meetings
#> /tmp/RtmpAj1kPT/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpAj1kPT/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpAj1kPT/Administration/Internal meetings/Minutes
#> /tmp/RtmpAj1kPT/Materials
#> /tmp/RtmpAj1kPT/Materials/Overall planning
#> /tmp/RtmpAj1kPT/Materials/Consent form
#> /tmp/RtmpAj1kPT/Materials/Ethical-GDPR approval
#> /tmp/RtmpAj1kPT/Materials/Survey questionnaires
#> /tmp/RtmpAj1kPT/Materials/Interview guides
#> /tmp/RtmpAj1kPT/Materials/Interview guides/Staff
#> /tmp/RtmpAj1kPT/Materials/Interview guides/Pupils
#> /tmp/RtmpAj1kPT/Materials/Interview guides/Parents
#> /tmp/RtmpAj1kPT/Materials/Interview guides/Researchers
#> /tmp/RtmpAj1kPT/Materials/Interview guides/Leaders
#> /tmp/RtmpAj1kPT/Materials/Interview guides/Teachers
#> /tmp/RtmpAj1kPT/Materials/Interview guides/Principals
#> /tmp/RtmpAj1kPT/Materials/Interview guides/Students
#> /tmp/RtmpAj1kPT/Materials/Interview guides/Population
#> /tmp/RtmpAj1kPT/Materials/Request of data from
#> /tmp/RtmpAj1kPT/Materials/Literature review-design
#> /tmp/RtmpAj1kPT/Materials/Intervention materials
#> /tmp/RtmpAj1kPT/Materials/Randomizing participants
#> /tmp/RtmpAj1kPT/Materials/Chapter overviews
#> /tmp/RtmpAj1kPT/Literature
#> /tmp/RtmpAj1kPT/Literature/Topic has policy relevance
#> /tmp/RtmpAj1kPT/Literature/Pure theory and framework
#> /tmp/RtmpAj1kPT/Literature/Similar empirical studies
#> /tmp/RtmpAj1kPT/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpAj1kPT/Literature/Relevant analytic methodology
#> /tmp/RtmpAj1kPT/Literature/Unprocessed (remove from here)
#> /tmp/RtmpAj1kPT/Data
#> /tmp/RtmpAj1kPT/Data/Population data
#> /tmp/RtmpAj1kPT/Data/Population data/Codebook
#> /tmp/RtmpAj1kPT/Data/Sampling frame
#> /tmp/RtmpAj1kPT/Data/Registry data
#> /tmp/RtmpAj1kPT/Data/Collected respondent lists
#> /tmp/RtmpAj1kPT/Data/Respondent list for survey system
#> /tmp/RtmpAj1kPT/Data/Downloaded response data
#> /tmp/RtmpAj1kPT/Data/Downloaded response data/Codebook
#> /tmp/RtmpAj1kPT/Data/Qualitative data
#> /tmp/RtmpAj1kPT/Data/Qualitative data/Interview recordings
#> /tmp/RtmpAj1kPT/Data/Qualitative data/Observational notes
#> /tmp/RtmpAj1kPT/Data/Text corpus
#> /tmp/RtmpAj1kPT/Data/PDF-reports
#> /tmp/RtmpAj1kPT/Data/Prepared data
#> /tmp/RtmpAj1kPT/Data/Prepared data/Codebooks
#> /tmp/RtmpAj1kPT/Saros_SSN
#> /tmp/RtmpAj1kPT/Saros_SSN/Scripts
#> /tmp/RtmpAj1kPT/Saros_SSN/Resources
#> /tmp/RtmpAj1kPT/Saros_SSN/Draft generations
#> /tmp/RtmpAj1kPT/Saros_SSN/Draft generations/main
#> /tmp/RtmpAj1kPT/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpAj1kPT/Saros_SSN/Drafts in editing
#> /tmp/RtmpAj1kPT/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpAj1kPT/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpAj1kPT/Saros_SSN/Completed drafts
#> /tmp/RtmpAj1kPT/Saros_SSN/Completed drafts/main
#> /tmp/RtmpAj1kPT/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpAj1kPT/Publications
#> /tmp/RtmpAj1kPT/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpAj1kPT/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpAj1kPT/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpAj1kPT/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpAj1kPT/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpAj1kPT/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpAj1kPT/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpAj1kPT/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpAj1kPT/Outreach
#> /tmp/RtmpAj1kPT/Outreach/Research conference presentation
#> /tmp/RtmpAj1kPT/Outreach/Research conference poster
#> /tmp/RtmpAj1kPT/Outreach/Stakeholders and reference group
#> /tmp/RtmpAj1kPT/Outreach/Stakeholders' communication channels
#> /tmp/RtmpAj1kPT/Outreach/Practitioners and special interest channels
#> /tmp/RtmpAj1kPT/Outreach/Public through mass media channels
#> /tmp/RtmpAj1kPT/Other
```
