# GH #337. mesos_df_from_data() decides which mesos groups get a report, from
# the number of respondents and the response rate, for each version of the
# report. mesos_leave_out() turns the decisions and the folders of
# setup_mesos() into the leave_out of render_versions().

# A data frame with `n` respondents in each group.
respondents <- function(n, mesos_var = "school") {
  out <- data.frame(rep(names(n), n), stringsAsFactors = FALSE)
  names(out) <- mesos_var
  out
}

sizes_of <- function(size, mesos_var = "school") {
  out <- data.frame(names(size), unname(size), stringsAsFactors = FALSE)
  names(out) <- c(mesos_var, "size")
  out
}

decide <- function(...) suppressMessages(saros.base::mesos_df_from_data(...))

# The decision on each group, named by group, from the table `groups`.
reported <- function(res, version = NA) {
  rows <- res$groups
  rows <- if (is.na(version)) rows[is.na(rows$version), ] else rows[rows$version %in% version, ]
  stats::setNames(rows$report, rows$group)
}

reasons <- function(res, version = NA) {
  rows <- res$groups
  rows <- if (is.na(version)) rows[is.na(rows$version), ] else rows[rows$version %in% version, ]
  stats::setNames(rows$reason, rows$group)
}

error_text <- function(expr) {
  err <- testthat::expect_error(expr)
  gsub("[[:space:]]+", " ", cli::ansi_strip(conditionMessage(err)))
}

messages_of <- function(expr) {
  gsub("[[:space:]]+", " ", trimws(cli::ansi_strip(testthat::capture_messages(expr))))
}

## The limits -------------------------------------------------------------------

testthat::test_that("min_n: a group just below the limit is left out, one at or above it gets a report (#337)", {
  res <- decide(respondents(c(A = 9, B = 10, C = 11)), "school", min_n = 10)
  testthat::expect_identical(reported(res), c(A = FALSE, B = TRUE, C = TRUE))
  testthat::expect_identical(reasons(res), c(A = "fewer than 10 respondents", B = NA, C = NA))
  testthat::expect_identical(res$mesos_df$school$school, c("B", "C"))
  testthat::expect_identical(res$left_out$group, "A")
})

testthat::test_that("min_rate: a rate just below the limit is left out, one at or above it gets a report (#337)", {
  # 20 respondents of 41, 40 and 39: just below, at and just above 50%.
  data <- respondents(c(A = 20, B = 20, C = 20))
  sizes <- list(school = sizes_of(c(A = 41, B = 40, C = 39)))
  res <- decide(data, "school", min_rate = 0.5, population = sizes)
  testthat::expect_identical(reported(res), c(A = FALSE, B = TRUE, C = TRUE))
  testthat::expect_identical(reasons(res), c(A = "response rate below 50%", B = NA, C = NA))
  testthat::expect_identical(res$groups$size, c(41, 40, 39))
  testthat::expect_identical(res$groups$rate, 20 / c(41, 40, 39))

  # The rate is compared as it is. 7 of 25 is 28%, and 0.28 * 25 is a little
  # more than 7 in floating point, so comparing the respondents with the rate
  # times the size would leave this group out.
  # B passes either way, so that the call does not stop for want of a group.
  res <- decide(respondents(c(A = 7, B = 25)), "school", min_rate = 0.28, population = list(school = sizes_of(c(A = 25, B = 25))))
  testthat::expect_identical(reported(res), c(A = TRUE, B = TRUE))
  # Positive control: the two comparisons do differ here.
  testthat::expect_true(7 / 25 >= 0.28)
  testthat::expect_false(7 >= 0.28 * 25)
})

testthat::test_that("min_rate by band: a group takes the rate of the largest n it reaches (#337)", {
  bands <- data.frame(n = c(1, 20, 50), rate = c(0.8, 0.5, 0.3))
  # Each of A, B and C has a rate of 2/3: enough for the band of 20, not for
  # the band of 1. D and E sit around the next limit, with a rate of 0.4: enough
  # for the band of 50, not for the band of 20.
  data <- respondents(c(A = 19, B = 20, C = 21, D = 49, E = 50))
  sizes <- list(school = sizes_of(c(A = 28.5, B = 30, C = 31.5, D = 122.5, E = 125)))
  res <- decide(data, "school", min_rate = bands, population = sizes)
  testthat::expect_identical(
    reported(res),
    c(A = FALSE, B = TRUE, C = TRUE, D = FALSE, E = TRUE)
  )
  testthat::expect_identical(
    reasons(res),
    c(A = "response rate below 80%", B = NA, C = NA, D = "response rate below 50%", E = NA)
  )

  # The bands can come in any order.
  shuffled <- decide(data, "school", min_rate = bands[c(3, 1, 2), ], population = sizes)
  testthat::expect_identical(shuffled$groups, res$groups)

  # A single rate is one band from 1 respondent.
  testthat::expect_identical(
    decide(data, "school", min_rate = 0.5, population = sizes)$groups,
    decide(data, "school", min_rate = data.frame(n = 1, rate = 0.5), population = sizes)$groups
  )
})

testthat::test_that("min_n is checked before the rate, and each group gets one reason (#337)", {
  # A fails both rules, and is given the one on respondents.
  data <- respondents(c(A = 4, B = 5, C = 5))
  sizes <- list(school = sizes_of(c(A = 100, B = 100, C = 8)))
  res <- decide(data, "school", min_n = 5, min_rate = 0.5, population = sizes)
  testthat::expect_identical(
    reasons(res),
    c(A = "fewer than 5 respondents", B = "response rate below 50%", C = NA)
  )
  # min_n is also checked when it is the only rule, and no respondents
  # is the reason with min_n = 1.
  data <- data.frame(school = factor("A", levels = c("A", "Z")))
  testthat::expect_identical(reasons(decide(data, "school")), c(A = NA, Z = "no respondents"))
})

## Each group on its own numbers ------------------------------------------------

testthat::test_that("each group is judged by its own numbers, whatever happens to the others (#337)", {
  bands <- data.frame(n = c(1, 20), rate = c(0.8, 0.5))
  data <- rbind(
    cbind(respondents(c(A = 3, B = 20, C = 25, D = 5)), region = "North"),
    cbind(respondents(c(E = 30)), region = "South")
  )
  sizes <- list(
    school = sizes_of(c(A = 3, B = 50, C = 40, D = 5, E = 40)),
    region = sizes_of(c(North = 60, South = 100), "region")
  )
  rules <- list(public = list(min_n = 5, min_rate = bands), internal = list(min_n = 3))
  all <- decide(data, c("school", "region"), population = sizes, versions = rules)
  school <- all$groups[all$groups$mesos_var == "school", ]
  rownames(school) <- NULL

  # Without the other mesos variable.
  alone <- decide(data, "school", population = sizes["school"], versions = rules)
  testthat::expect_identical(alone$groups, school)

  # Without groups B and C, or with only them: the decisions on the others stay.
  for (drop in list(c("B", "C"), c("A", "D", "E"))) {
    fewer <- data[!data$school %in% drop, , drop = FALSE]
    fewer_sizes <- list(school = sizes$school[!sizes$school$school %in% drop, ])
    part <- decide(fewer, "school", population = fewer_sizes, versions = rules)$groups
    expected <- school[!school$group %in% drop, ]
    rownames(expected) <- NULL
    testthat::expect_identical(part, expected, info = paste(drop, collapse = ","))
  }

  # Positive control: the table does hold groups that differ by version.
  testthat::expect_true(any(school$report) && !all(school$report))
  testthat::expect_true(any(tapply(school$report, school$group, function(x) length(unique(x)) == 2)))
})

## The population ----------------------------------------------------------------

testthat::test_that("a group without a population size stops, naming it (#337)", {
  data <- respondents(c(Ashby = 5, Brook = 5, Cole = 5))
  full <- sizes_of(c(Ashby = 10, Brook = 10, Cole = 10))

  said <- error_text(decide(data, "school", min_rate = 0.5, population = list(school = full[-2, ])))
  testthat::expect_match(said, "has no size for 1 group with respondents: \"Brook\"", fixed = TRUE)

  # A size of NA is no size.
  na_size <- full
  na_size$size[3] <- NA
  said <- error_text(decide(data, "school", min_rate = 0.5, population = list(school = na_size)))
  testthat::expect_match(said, "\"Cole\"", fixed = TRUE)

  # Without min_rate, a table that is given must still have every group.
  said <- error_text(decide(data, "school", population = list(school = full[-1, ])))
  testthat::expect_match(said, "\"Ashby\"", fixed = TRUE)

  # min_rate needs a table for every mesos variable.
  data$region <- "North"
  said <- error_text(decide(data, c("school", "region"), min_rate = 0.5, population = list(school = full)))
  testthat::expect_match(said, "`population` has none for `region`", fixed = TRUE)
  said <- error_text(decide(data, "school", min_rate = 0.5))
  testthat::expect_match(said, "`population` has none for `school`", fixed = TRUE)

  # Positive control: with every size, the same call goes through.
  res <- decide(data, "school", min_rate = 0.5, population = list(school = full))
  testthat::expect_identical(reported(res), c(Ashby = TRUE, Brook = TRUE, Cole = TRUE))
})

testthat::test_that("more respondents than the size stops, naming the group (#337)", {
  data <- respondents(c(Ashby = 11, Brook = 10, Cole = 9))
  sizes <- list(school = sizes_of(c(Ashby = 10, Brook = 10, Cole = 10)))
  said <- error_text(decide(data, "school", population = sizes))
  testthat::expect_match(said, "above 100%, for 1 group of `school`", fixed = TRUE)
  testthat::expect_match(said, "Ashby: 11 respondents, size 10", fixed = TRUE)
  testthat::expect_no_match(said, "Brook", fixed = TRUE)

  # A size of 0 with respondents too.
  sizes$school$size[1] <- 0
  data <- respondents(c(Ashby = 1, Brook = 10))
  said <- error_text(decide(data, "school", population = sizes))
  testthat::expect_match(said, "Ashby: 1 respondent, size 0", fixed = TRUE)
})

testthat::test_that("a group of the population that no one has is left out with n = 0 (#337)", {
  data <- respondents(c(Ashby = 5))
  sizes <- list(school = sizes_of(c(Ashby = 5, Brook = 8, Cole = 0)))
  msgs <- NULL
  msgs <- messages_of(res <- saros.base::mesos_df_from_data(data, "school", population = sizes))
  testthat::expect_identical(res$groups$group, c("Ashby", "Brook", "Cole"))
  testthat::expect_identical(res$groups$n, c(5L, 0L, 0L))
  # A size of 0 gives no rate.
  testthat::expect_identical(res$groups$rate, c(1, 0, NA))
  testthat::expect_identical(res$left_out$group, c("Brook", "Cole"))
  testthat::expect_identical(msgs, "Left out 2 groups of `school` with no respondents: Brook (0) and Cole (0).")
})

testthat::test_that("population, min_rate and versions stop on what they cannot use (#337)", {
  data <- respondents(c(Ashby = 5, Brook = 5))
  sizes <- sizes_of(c(Ashby = 10, Brook = 10))

  # population
  testthat::expect_match(error_text(decide(data, "school", population = sizes)), "must be a list named by mesos variable", fixed = TRUE)
  testthat::expect_match(error_text(decide(data, "school", population = list(sizes))), "must be a list named by mesos variable", fixed = TRUE)
  testthat::expect_match(error_text(decide(data, "school", population = list(region = sizes))), "which is not in `mesos_vars`", fixed = TRUE)
  testthat::expect_match(error_text(decide(data, "school", population = list(school = sizes[, "size", drop = FALSE]))), "with the columns `school` and `size`", fixed = TRUE)
  testthat::expect_match(error_text(decide(data, "school", population = list(school = rbind(sizes, sizes[1, ])))), "more than one size for \"Ashby\"", fixed = TRUE)
  negative <- sizes
  negative$size[2] <- -1
  testthat::expect_match(error_text(decide(data, "school", population = list(school = negative))), "numbers of at least 0", fixed = TRUE)
  unnamed <- sizes
  unnamed$school[2] <- NA
  testthat::expect_match(error_text(decide(data, "school", population = list(school = unnamed))), "must name a group in every row", fixed = TRUE)

  # min_rate
  sizes <- list(school = sizes)
  for (bad in list(1.5, -0.1, NA, "0.5", c(0.5, 0.6))) {
    testthat::expect_match(error_text(decide(data, "school", min_rate = bad, population = sizes)), "single rate from 0 to 1", fixed = TRUE, info = deparse(bad))
  }
  testthat::expect_match(error_text(decide(data, "school", min_rate = data.frame(n = 1, share = 0.5), population = sizes)), "must have the columns `n` and `rate`", fixed = TRUE)
  testthat::expect_match(error_text(decide(data, "school", min_rate = data.frame(n = c(1, 1), rate = 0.5), population = sizes)), "whole numbers of at least 1, each once", fixed = TRUE)
  testthat::expect_match(error_text(decide(data, "school", min_rate = data.frame(n = 1.5, rate = 0.5), population = sizes)), "whole numbers of at least 1, each once", fixed = TRUE)
  testthat::expect_match(error_text(decide(data, "school", min_rate = data.frame(n = 1, rate = 2), population = sizes)), "rates from 0 to 1", fixed = TRUE)
  said <- error_text(decide(data, "school", min_n = 5, min_rate = data.frame(n = 10, rate = 0.5), population = sizes))
  testthat::expect_match(said, "starts at 10 respondents, above `min_n` of 5", fixed = TRUE)
  testthat::expect_match(said, "A group of 5 to 9 respondents would have no rate to meet", fixed = TRUE)
  said <- error_text(decide(data, "school", min_n = 5, min_rate = data.frame(n = 6, rate = 0.5), population = sizes))
  testthat::expect_match(said, "A group of 5 respondents would have no rate to meet", fixed = TRUE)
  # At min_n is fine.
  testthat::expect_no_error(decide(data, "school", min_n = 5, min_rate = data.frame(n = 5, rate = 0.5), population = sizes))

  # versions
  rules <- list(public = list(min_n = 2))
  testthat::expect_match(error_text(decide(data, "school", min_n = 2, versions = rules)), "give `min_n` in the rules of each version", fixed = TRUE)
  testthat::expect_match(error_text(decide(data, "school", min_rate = 0.5, population = sizes, versions = rules)), "give `min_rate` in the rules", fixed = TRUE)
  for (bad in list(list(list(min_n = 2)), list(a = 1, a = 2), list("a b" = list()), list(".." = list()), list(), data.frame(a = 1))) {
    testthat::expect_match(error_text(decide(data, "school", versions = bad)), "must be a list named by version", fixed = TRUE, info = deparse(bad))
  }
  testthat::expect_match(error_text(decide(data, "school", versions = list(a = 2))), "rules of version \"a\" must be a named list", fixed = TRUE)
  testthat::expect_match(error_text(decide(data, "school", versions = list(a = list(min_x = 2)))), "\"min_x\", which is not a rule", fixed = TRUE)
  testthat::expect_match(error_text(decide(data, "school", versions = list(a = list(min_n = 0)))), "`versions$a$min_n` must be a single whole number", fixed = TRUE)
  said <- error_text(decide(data, "school", population = sizes, versions = list(a = list(min_n = 3, min_rate = data.frame(n = 4, rate = 0.5)))))
  testthat::expect_match(said, "`versions$a$min_rate` starts at 4 respondents, above `versions$a$min_n` of 3", fixed = TRUE)
})

## Versions ----------------------------------------------------------------------

testthat::test_that("versions: a row for each group and version, and mesos_df holds the groups of any version (#337)", {
  data <- cbind(respondents(c(Ashby = 12, Brook = 4, Cole = 2)), region = "North")
  sizes <- list(school = sizes_of(c(Ashby = 40, Brook = 4, Cole = 2)))
  rules <- list(
    public = list(min_n = 10),
    internal = list(min_n = 3, min_rate = 0.5),
    open = list()
  )
  msgs <- NULL
  msgs <- messages_of(res <- saros.base::mesos_df_from_data(data, "school", population = sizes, versions = rules))

  testthat::expect_identical(res$groups, data.frame(
    mesos_var = "school",
    group = rep(c("Ashby", "Brook", "Cole"), each = 3),
    version = rep(c("public", "internal", "open"), 3),
    n = rep(c(12L, 4L, 2L), each = 3),
    size = rep(c(40, 4, 2), each = 3),
    rate = rep(c(0.3, 1, 1), each = 3),
    report = c(TRUE, FALSE, TRUE, FALSE, TRUE, TRUE, FALSE, FALSE, TRUE),
    reason = c(
      NA, "response rate below 50%", NA,
      "fewer than 10 respondents", NA, NA,
      "fewer than 10 respondents", "fewer than 3 respondents", NA
    ),
    stringsAsFactors = FALSE
  ))
  # Every group gets some version here.
  testthat::expect_identical(res$mesos_df$school$school, c("Ashby", "Brook", "Cole"))
  testthat::expect_identical(nrow(res$left_out), 0L)
  testthat::expect_identical(msgs, c(
    "Version \"public\" leaves out 2 groups of `school` with fewer than 10 respondents: Brook (4) and Cole (2).",
    "Version \"internal\" leaves out 1 group of `school` with response rate below 50%: Ashby (12).",
    "Version \"internal\" leaves out 1 group of `school` with fewer than 3 respondents: Cole (2)."
  ))

  # A group that no version keeps is left out, with the reason of each.
  res <- decide(data, "school", versions = rules[1:2], population = sizes)
  testthat::expect_identical(res$mesos_df$school$school, c("Ashby", "Brook"))
  testthat::expect_identical(res$left_out, data.frame(
    mesos_var = "school", group = "Cole", n = 2L,
    reason = "public: fewer than 10 respondents; internal: fewer than 3 respondents",
    stringsAsFactors = FALSE
  ))

  # A version may leave out every group of a mesos variable, as long as
  # another keeps one. With no group in any version, the function stops.
  res <- decide(data, "school", versions = list(public = list(min_n = 100), internal = list(min_n = 1)))
  testthat::expect_false(any(reported(res, "public")))
  said <- error_text(decide(data, "school", versions = list(public = list(min_n = 100), internal = list(min_n = 50))))
  testthat::expect_match(said, "No group of `school` gets a report in any version", fixed = TRUE)
  said <- error_text(decide(data, "school", min_rate = 1, population = list(school = sizes_of(c(Ashby = 40, Brook = 5, Cole = 3)))))
  testthat::expect_match(said, "No group of `school` gets a report.", fixed = TRUE)
})

testthat::test_that("without versions, the version column is NA and the old message stays (#337)", {
  data <- respondents(c(Ashby = 3, Brook = 1))
  msgs <- NULL
  msgs <- messages_of(res <- saros.base::mesos_df_from_data(data, "school", min_n = 2))
  testthat::expect_identical(res$groups$version, c(NA_character_, NA_character_))
  testthat::expect_identical(res$groups$size, c(NA_real_, NA_real_))
  testthat::expect_identical(res$groups$rate, c(NA_real_, NA_real_))
  testthat::expect_identical(msgs, "Left out 1 group of `school` with fewer than 2 respondents: Brook (1).")
})

## The folders, and leave_out ------------------------------------------------------

mesos_project <- function(envir = parent.frame()) {
  project <- withr::local_tempdir(.local_envir = envir)
  writeLines(c("---", "title: Chapter", "---", "", "Text of the chapter."), fs::path(project, "_chapter.qmd"))
  project
}

setup_in <- function(project, mesos_df, ...) {
  suppressMessages(saros.base::setup_mesos(
    main_directory = project,
    files_to_process = fs::path(project, "_chapter.qmd"),
    mesos_df = mesos_df,
    read_syntax_pattern = NULL,
    read_syntax_replacement = NULL,
    ...
  ))
}

testthat::test_that("setup_mesos() and setup_mesos_structure() return the folder of each group (#337)", {
  project <- mesos_project()
  mesos_df <- list(
    school = data.frame(school = c("Ashby", "Brook"), abbr = c("ASH", "BRK")),
    region = data.frame(region = c("North", "South"))
  )
  out <- setup_in(project, mesos_df, mesos_var_subfolder = "Rapport/Del1")
  testthat::expect_identical(out$folders, data.frame(
    mesos_var = c("school", "school", "region", "region"),
    group = c("Ashby", "Brook", "North", "South"),
    folder = as.character(fs::path(project, c("school", "school", "region", "region"), "Rapport/Del1", c("ASH", "BRK", "North", "South"))),
    parent_levels = rep(0L, 4),
    stringsAsFactors = FALSE
  ))
  # Each folder is where the pages of its group went.
  testthat::expect_true(all(fs::file_exists(fs::path(out$folders$folder, "chapter.qmd"))))
  testthat::expect_true(all(fs::file_exists(fs::path(out$folders$folder, "_metadata.yml"))))

  project <- mesos_project()
  structure_out <- suppressMessages(saros.base::setup_mesos_structure(
    main_directory = project,
    files_to_process = fs::path(project, "_chapter.qmd"),
    mesos_groups = list(region = c("North", "South")),
    read_syntax_pattern = NULL
  ))
  # setup_mesos_structure() spells the folders in full, resolving links and
  # short names, such as /private/var for /var on macOS.
  testthat::expect_identical(
    as.character(fs::path_real(structure_out$folders$folder)),
    as.character(fs::path_real(fs::path(project, "region", c("North", "South"))))
  )
  testthat::expect_true(all(fs::file_exists(fs::path(structure_out$folders$folder, "chapter.qmd"))))
})

testthat::test_that("mesos_leave_out() gives the folders of the groups that do not get each version (#337)", {
  project <- mesos_project()
  data <- data.frame(
    school = rep(c("Ashby", "Brook", "Cole"), c(12, 4, 2)),
    region = rep(c("North", "South"), c(16, 2))
  )
  rules <- list(public = list(min_n = 10), internal = list(min_n = 3), all = list())
  groups <- decide(data, c("school", "region"), versions = rules)
  out <- setup_in(project, groups$mesos_df)

  leave_out <- saros.base::mesos_leave_out(groups, out, path = project)
  testthat::expect_identical(leave_out, list(
    public = c("school/Brook", "school/Cole", "region/South"),
    internal = c("school/Cole", "region/South"),
    all = character()
  ))
  # The tables alone do the same.
  testthat::expect_identical(saros.base::mesos_leave_out(groups$groups, out$folders, path = project), leave_out)
  # Every folder exists, so render_versions() takes them.
  testthat::expect_true(all(fs::dir_exists(fs::path(project, unlist(leave_out)))))

  # A relative main_directory is read from the working directory, and the
  # folders are given from `path`.
  withr::with_dir(fs::path_dir(project), {
    rel <- setup_in(basename(project), groups$mesos_df)
    testthat::expect_identical(saros.base::mesos_leave_out(groups, rel, path = basename(project)), leave_out)
  })
})

testthat::test_that("mesos_leave_out() finds the folders however the project folder is spelled (#337)", {
  # setup_mesos_structure() returns the folders spelled in full, with links
  # and short names resolved, while `path` may come through a link, or as the
  # temporary folder of macOS (/var for /private/var) or of Windows (a short
  # name) does.
  project <- mesos_project()
  link <- fs::path(withr::local_tempdir(), "link")
  linked <- tryCatch({
    fs::link_create(project, link)
    TRUE
  }, error = function(e) FALSE)
  testthat::skip_if_not(linked, "A link to a folder cannot be made here.")
  data <- data.frame(region = rep(c("North", "South"), c(16, 2)))
  groups <- decide(data, "region", versions = list(public = list(min_n = 10), internal = list(min_n = 1)))
  out <- suppressMessages(saros.base::setup_mesos_structure(
    main_directory = link,
    files_to_process = fs::path(link, "_chapter.qmd"),
    mesos_groups = list(region = c("North", "South")),
    read_syntax_pattern = NULL
  ))
  # Positive control: the folders are spelled from the project, not the link.
  testthat::expect_false(any(startsWith(out$folders$folder, as.character(link))))
  testthat::expect_identical(
    saros.base::mesos_leave_out(groups, out, path = link),
    list(public = "region/South", internal = character())
  )
  # And the other way round: folders spelled through the link, `path` in full.
  through_link <- out
  through_link$folders$folder <- as.character(fs::path(link, "region", c("North", "South")))
  testthat::expect_identical(
    saros.base::mesos_leave_out(groups, through_link, path = project),
    list(public = "region/South", internal = character())
  )
})

testthat::test_that("mesos_leave_out() stops when the groups and the folders do not belong together (#337)", {
  project <- mesos_project()
  data <- data.frame(school = rep(c("Ashby", "Brook", "Cole"), c(12, 4, 2)))
  rules <- list(public = list(min_n = 10), internal = list(min_n = 3))
  groups <- decide(data, "school", versions = rules)

  # A folder of a group that `groups` does not have.
  extra <- setup_in(project, list(school = data.frame(school = c("Ashby", "Brook", "Dale"))))
  said <- error_text(saros.base::mesos_leave_out(groups, extra, path = project))
  testthat::expect_match(said, "folders of groups that `groups` does not have", fixed = TRUE)
  testthat::expect_match(said, "school: Dale", fixed = TRUE)
  testthat::expect_no_match(said, "Ashby", fixed = TRUE)

  # A group that gets a version without a folder.
  project <- mesos_project()
  fewer <- setup_in(project, list(school = data.frame(school = "Ashby")))
  said <- error_text(saros.base::mesos_leave_out(groups, fewer, path = project))
  testthat::expect_match(said, "1 group that gets a version has no folder", fixed = TRUE)
  testthat::expect_match(said, "school: Brook", fixed = TRUE)

  # A folder of a group that gets no version is left out of every version.
  project <- mesos_project()
  more <- setup_in(project, list(school = data.frame(school = c("Ashby", "Brook", "Cole"))))
  testthat::expect_identical(
    saros.base::mesos_leave_out(groups, more, path = project),
    list(public = c("school/Brook", "school/Cole"), internal = "school/Cole")
  )

  # Folders outside the project.
  said <- error_text(saros.base::mesos_leave_out(groups, more, path = withr::local_tempdir()))
  testthat::expect_match(said, "must be inside the project", fixed = TRUE)

  # Groups made without versions.
  said <- error_text(saros.base::mesos_leave_out(decide(data, "school", min_n = 3), more, path = project))
  testthat::expect_match(said, "made without versions", fixed = TRUE)
  testthat::expect_match(error_text(saros.base::mesos_leave_out(list(), more)), "must be what `mesos_df_from_data()` returns", fixed = TRUE)
  testthat::expect_match(error_text(saros.base::mesos_leave_out(groups, list())), "must be what `setup_mesos()`", fixed = TRUE)
})

testthat::test_that("a group that fails the rules of a version gets no pages in it (#337)", {
  testthat::skip_on_cran()
  testthat::skip_if_not_installed("quarto")
  testthat::skip_if_not_installed("rmarkdown")
  quarto_bin <- tryCatch(quarto::quarto_path(), error = function(e) NULL)
  testthat::skip_if(is.null(quarto_bin) || !nzchar(quarto_bin), "Quarto CLI not found")
  local_package_under_test()

  project <- mesos_project()
  writeLines(c("project:", "  type: website", "website:", "  title: Groups"), fs::path(project, "_quarto.yml"))
  writeLines(c("---", "title: Home", "---", "", "Home."), fs::path(project, "index.qmd"))
  data <- data.frame(school = rep(c("Ashby", "Brook", "Cole"), c(12, 4, 2)))
  sizes <- list(school = sizes_of(c(Ashby = 20, Brook = 4, Cole = 2)))
  rules <- list(public = list(min_n = 3, min_rate = 0.8), internal = list(min_n = 3))
  groups <- decide(data, "school", population = sizes, versions = rules)
  # Cole has too few respondents for any version, and Ashby a rate too low
  # for the public one.
  testthat::expect_identical(groups$mesos_df$school$school, c("Ashby", "Brook"))
  setup <- setup_in(project, groups$mesos_df)
  testthat::expect_false(fs::dir_exists(fs::path(project, "school", "Cole")))

  out <- withr::local_tempdir()
  dirs <- c(public = fs::path(out, "public"), internal = fs::path(out, "internal"))
  suppressMessages(saros.base::render_versions(
    project, dirs,
    leave_out = saros.base::mesos_leave_out(groups, setup, path = project)
  ))
  testthat::expect_true(fs::file_exists(fs::path(dirs[["public"]], "school", "Brook", "chapter.html")))
  testthat::expect_false(fs::dir_exists(fs::path(dirs[["public"]], "school", "Ashby")))
  testthat::expect_true(fs::file_exists(fs::path(dirs[["internal"]], "school", "Ashby", "chapter.html")))
  testthat::expect_true(fs::file_exists(fs::path(dirs[["internal"]], "school", "Brook", "chapter.html")))
  testthat::expect_false(fs::dir_exists(fs::path(dirs[["internal"]], "school", "Cole")))
  # The project keeps the pages of every group that gets a version.
  testthat::expect_true(fs::dir_exists(fs::path(project, "school", "Ashby")))
})
