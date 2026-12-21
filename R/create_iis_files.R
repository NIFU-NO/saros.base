# Helpers for setup_access_restrictions(type = "iis") (GH #374).
#
# IIS reads no password file. Its URL Authorization lets in the Windows or
# Active Directory accounts that the web.config of a folder names, after the
# server has checked their passwords. So no password is generated or read,
# and the names of the mapping and of `universal_usernames` are accounts.

# The second line of each web.config that saros.base writes. Such a file is
# written again on the next run; any other web.config stops the function.
iis_marker <- "<!-- Written by saros.base::setup_access_restrictions(type = \"iis\"). -->"

# A name goes into the `users` attribute, a list separated by commas, where
# "*" stands for every user and "?" for anonymous ones. So none of these may
# be part of a name, and neither may a quote or an angle bracket of XML.
check_iis_names <- function(names) {
  bad <- unique(names[grepl("[,*?\"<>[:cntrl:]]", names, perl = TRUE) | !nzchar(trimws(names))])
  if (length(bad) > 0) {
    cli::cli_abort(c(
      "With {.code type = \"iis\"}, a user name cannot be empty or hold a comma, {.val *}, {.val ?}, a quote or an angle bracket: {.val {bad}}.",
      "i" = "IIS reads the names as a list separated by commas, in which {.val *} lets in every user and {.val ?} anonymous ones. Nothing was written."
    ))
  }
  invisible(names)
}

xml_escape_attribute <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  x <- gsub(">", "&gt;", x, fixed = TRUE)
  gsub("\"", "&quot;", x, fixed = TRUE)
}

written_by_saros_iis <- function(file) {
  any(readLines(file, warn = FALSE, encoding = "UTF-8") == iis_marker)
}

create_iis_files <- function(local_basepath, folders) {
  check_iis_names(unlist(folders$users, use.names = FALSE))
  files <- file.path(local_basepath, folders$parent, folders$name, "web.config")

  # A web.config of the site's own may hold other settings for the folder, so
  # it is not replaced. Checked for every folder before any file is written.
  exists_now <- file.exists(files)
  foreign <- files[exists_now][!vapply(files[exists_now], written_by_saros_iis, logical(1))]
  if (length(foreign) > 0) {
    cli::cli_abort(c(
      "{cli::qty(length(foreign))}{?A restricted folder has/Restricted folders have} a {.file web.config} that saros.base did not write: {.path {foreign}}.",
      "i" = "It is left as it is, and nothing was written. Put its settings in the site's own {.file web.config}, or delete it, and run the function again."
    ))
  }

  for (k in seq_len(nrow(folders))) {
    users <- paste(folders$users[[k]], collapse = ",")
    write_lf_lines(c(
      "<?xml version=\"1.0\" encoding=\"UTF-8\"?>",
      iis_marker,
      "<configuration>",
      "  <system.webServer>",
      "    <security>",
      "      <authorization>",
      "        <clear />",
      paste0("        <add accessType=\"Allow\" users=\"", xml_escape_attribute(users), "\" />"),
      "      </authorization>",
      "    </security>",
      "  </system.webServer>",
      "</configuration>"
    ), files[k])
  }
  files
}
