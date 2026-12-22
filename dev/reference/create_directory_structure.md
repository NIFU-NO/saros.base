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
  count_existing_folders = NULL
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

  String. Defaults to word_separator. Put between the number of a
  folder's parent and the number of the folder itself, so it is not used
  with `numbering_prefix = "none"` or `numbering_inheritance = FALSE`.

- numbering_name_separator:

  String. Separator between numbering part and name.

- case:

  String. One of c("asis", "sentence", "lower", "upper", "title",
  "snake"). `"sentence"` puts the first letter of a name in upper case
  and the rest in lower case, as
  [`stringr::str_to_sentence()`](https://stringr.tidyverse.org/reference/case.html)
  does; `"title"` does so for each word.

- replacement_list:

  named character vector. Each name in this vector will be replaced with
  its `"{{value}}"` in the structure_path file

- create:

  Flag. Whether to make the folders, and in
  [`initialize_saros_project()`](https://nifu-no.github.io/saros.base/dev/reference/initialize_saros_project.md)
  the R files of `r_files_out_path`. With `FALSE` nothing is written,
  and the path of each folder is listed instead.

- count_existing_folders:

  Removed in saros.base 2.x. It never had an effect: the numbering of
  the folders starts at 1, whatever is in `path`. A call that gives it
  stops, and says so.

## Value

No return value, called for side effects

## Examples

``` r
struct <- create_directory_structure(path = tempdir(), create = FALSE)
#> /tmp/RtmpcVassU/Administration
#> /tmp/RtmpcVassU/Administration/Application
#> /tmp/RtmpcVassU/Administration/Application/Call
#> /tmp/RtmpcVassU/Administration/Application/Formalities
#> /tmp/RtmpcVassU/Administration/Application/CVs
#> /tmp/RtmpcVassU/Administration/Application/Collaboration and cooperation
#> agreements
#> /tmp/RtmpcVassU/Administration/Application/Application
#> /tmp/RtmpcVassU/Administration/Application/Pre-analysis
#> /tmp/RtmpcVassU/Administration/Application/For submission
#> /tmp/RtmpcVassU/Administration/Budget
#> /tmp/RtmpcVassU/Administration/Contracts and agreements
#> /tmp/RtmpcVassU/Administration/Invoices, accounting and receipts
#> /tmp/RtmpcVassU/Administration/Status reports
#> /tmp/RtmpcVassU/Administration/Logo and graphical materials
#> /tmp/RtmpcVassU/Administration/Internal meetings
#> /tmp/RtmpcVassU/Administration/Internal meetings/Meeting agendas and
#> invitations
#> /tmp/RtmpcVassU/Administration/Internal meetings/Internal presentations
#> /tmp/RtmpcVassU/Administration/Internal meetings/Minutes
#> /tmp/RtmpcVassU/Materials
#> /tmp/RtmpcVassU/Materials/Overall planning
#> /tmp/RtmpcVassU/Materials/Consent form
#> /tmp/RtmpcVassU/Materials/Ethical-GDPR approval
#> /tmp/RtmpcVassU/Materials/Survey questionnaires
#> /tmp/RtmpcVassU/Materials/Interview guides
#> /tmp/RtmpcVassU/Materials/Interview guides/Staff
#> /tmp/RtmpcVassU/Materials/Interview guides/Pupils
#> /tmp/RtmpcVassU/Materials/Interview guides/Parents
#> /tmp/RtmpcVassU/Materials/Interview guides/Researchers
#> /tmp/RtmpcVassU/Materials/Interview guides/Leaders
#> /tmp/RtmpcVassU/Materials/Interview guides/Teachers
#> /tmp/RtmpcVassU/Materials/Interview guides/Principals
#> /tmp/RtmpcVassU/Materials/Interview guides/Students
#> /tmp/RtmpcVassU/Materials/Interview guides/Population
#> /tmp/RtmpcVassU/Materials/Request of data from
#> /tmp/RtmpcVassU/Materials/Literature review-design
#> /tmp/RtmpcVassU/Materials/Intervention materials
#> /tmp/RtmpcVassU/Materials/Randomizing participants
#> /tmp/RtmpcVassU/Materials/Chapter overviews
#> /tmp/RtmpcVassU/Literature
#> /tmp/RtmpcVassU/Literature/Topic has policy relevance
#> /tmp/RtmpcVassU/Literature/Pure theory and framework
#> /tmp/RtmpcVassU/Literature/Similar empirical studies
#> /tmp/RtmpcVassU/Literature/Similar instruments and guides for data collection
#> /tmp/RtmpcVassU/Literature/Relevant analytic methodology
#> /tmp/RtmpcVassU/Literature/Unprocessed (remove from here)
#> /tmp/RtmpcVassU/Data
#> /tmp/RtmpcVassU/Data/Population data
#> /tmp/RtmpcVassU/Data/Population data/Codebook
#> /tmp/RtmpcVassU/Data/Sampling frame
#> /tmp/RtmpcVassU/Data/Registry data
#> /tmp/RtmpcVassU/Data/Collected respondent lists
#> /tmp/RtmpcVassU/Data/Respondent list for survey system
#> /tmp/RtmpcVassU/Data/Downloaded response data
#> /tmp/RtmpcVassU/Data/Downloaded response data/Codebook
#> /tmp/RtmpcVassU/Data/Qualitative data
#> /tmp/RtmpcVassU/Data/Qualitative data/Interview recordings
#> /tmp/RtmpcVassU/Data/Qualitative data/Observational notes
#> /tmp/RtmpcVassU/Data/Text corpus
#> /tmp/RtmpcVassU/Data/PDF-reports
#> /tmp/RtmpcVassU/Data/Prepared data
#> /tmp/RtmpcVassU/Data/Prepared data/Codebooks
#> /tmp/RtmpcVassU/Saros_SSN
#> /tmp/RtmpcVassU/Saros_SSN/Scripts
#> /tmp/RtmpcVassU/Saros_SSN/Resources
#> /tmp/RtmpcVassU/Saros_SSN/Draft generations
#> /tmp/RtmpcVassU/Saros_SSN/Draft generations/main
#> /tmp/RtmpcVassU/Saros_SSN/Draft generations/Reports
#> /tmp/RtmpcVassU/Saros_SSN/Drafts in editing
#> /tmp/RtmpcVassU/Saros_SSN/Drafts in editing/main
#> /tmp/RtmpcVassU/Saros_SSN/Drafts in editing/Reports
#> /tmp/RtmpcVassU/Saros_SSN/Completed drafts
#> /tmp/RtmpcVassU/Saros_SSN/Completed drafts/main
#> /tmp/RtmpcVassU/Saros_SSN/Completed drafts/Reports
#> /tmp/RtmpcVassU/Publications
#> /tmp/RtmpcVassU/Publications/Paper1-Short title (author initials)
#> /tmp/RtmpcVassU/Publications/Paper1-Short title (author initials)/Cover letter
#> & response to reviewers
#> /tmp/RtmpcVassU/Publications/Paper1-Short title (author initials)/Manuscript
#> /tmp/RtmpcVassU/Publications/Paper1-Short title (author initials)/Analysis
#> /tmp/RtmpcVassU/Publications/Paper1-Short title (author initials)/Figures for
#> submission
#> /tmp/RtmpcVassU/Publications/Paper1-Short title (author initials)/Tables for
#> submission
#> /tmp/RtmpcVassU/Publications/Paper1-Short title (author initials)/Appendix
#> /tmp/RtmpcVassU/Publications/Paper1-Short title (author initials)/Online
#> supplementary materials
#> /tmp/RtmpcVassU/Outreach
#> /tmp/RtmpcVassU/Outreach/Research conference presentation
#> /tmp/RtmpcVassU/Outreach/Research conference poster
#> /tmp/RtmpcVassU/Outreach/Stakeholders and reference group
#> /tmp/RtmpcVassU/Outreach/Stakeholders' communication channels
#> /tmp/RtmpcVassU/Outreach/Practitioners and special interest channels
#> /tmp/RtmpcVassU/Outreach/Public through mass media channels
#> /tmp/RtmpcVassU/Other
```
