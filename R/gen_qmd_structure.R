# Two traversal engines over the grouping tree, producing byte-identical output.
#
# `recursion` is the original implementation. `loop` walks the same tree with an
# explicit stack, so depth is bounded by heap rather than by R's expression
# nesting limit (GH #19).
#
# The per-node work lives in gen_qmd_node() and the two combining steps in
# combine_child_output()/assert_node_output(), so the engines differ ONLY in how
# they traverse. Anything else would let them drift apart silently.

# Everything one (level, value) pair does. Shared by both engines.
#
# Returns the updated `output` plus the filtered `sub_df` and the
# `grouping_structure` to hand to the next level down, and `close`, the line that
# ends the section after everything below it has been added (GH #72).
gen_qmd_node <- function(value,
                         grouped_data,
                         level,
                         grouping_structure,
                         chapter_structure,
                         output,
                         ignore_heading_for_group,
                         replace_heading_for_group,
                         prefix_heading_for_group,
                         suffix_heading_for_group,
                         glue_heading_for_group,
                         section_layout = NULL) {
  # Keep only the part of the metadata that belongs below this value.
  sub_df <-
    vctrs::vec_slice(
      grouped_data,
      as.character(grouped_data[[colnames(grouped_data)[level]]]) %in% value
    ) |>
    droplevels()

  # The *names* of `grouping_structure` are a side channel carrying the path of
  # chosen values down to this level, which avoids threading it through as an
  # extra argument. That path is also what makes the anchor suffix stable and
  # unique (GH #213).
  names(grouping_structure)[level] <- value

  # If innermost/deepest level, insert chunk.
  #
  # `new_out` is local to this node and starts empty, so a section matching no
  # rows contributes nothing. It used to be threaded through the sibling loop
  # and only reassigned when the section was non-empty, which meant an empty
  # section emitted the *previous* sibling's chunk under its own heading --
  # silently, and looking entirely plausible in the rendered report (GH #239).
  new_out <- character()
  if (level == length(grouping_structure)) {
    chapter_structure_section <-
      prepare_chapter_structure_section(
        chapter_structure = chapter_structure,
        grouping_structure = grouping_structure
      )

    if (nrow(chapter_structure_section) >= 1) {
      new_out <-
        insert_chunk(
          chapter_structure_section = chapter_structure_section,
          grouping_structure = unname(grouping_structure)
        )
    }
  }

  heading_line <-
    insert_section_heading_line(
      grouped_data = grouped_data,
      level = level,
      chapter_structure = chapter_structure,
      value = value,
      grouping_structure = grouping_structure,
      ignore_heading_for_group = ignore_heading_for_group,
      replace_heading_for_group = replace_heading_for_group,
      prefix_heading_for_group = prefix_heading_for_group,
      suffix_heading_for_group = suffix_heading_for_group,
      glue_heading_for_group = glue_heading_for_group,
      section_layout = section_layout
    )

  # The opening line goes with the heading, and the closing line only where the
  # two are written.
  close <- NULL
  group <- colnames(grouped_data)[level]
  if (group %in% section_layout$collapsible && section_is_written(new_out, level, grouping_structure)) {
    lines <- collapsible_lines(
      label = if (length(heading_line) > 0) {
        section_layout$labels[[".collapsible"]]
      } else {
        section_label(value, heading = NULL, group = group, section_layout = section_layout)
      },
      collapsed = section_layout$collapsed
    )
    heading_line <- stringi::stri_c(c(heading_line, lines$open), collapse = "\n\n")
    close <- lines$close
  }

  output <-
    attach_new_output_to_output(
      output = output,
      heading_line = heading_line,
      new_out = new_out,
      level = level,
      grouping_structure = grouping_structure
    )

  list(
    output = output,
    grouping_structure = grouping_structure,
    sub_df = sub_df,
    close = close
  )
}

# Fold a completed child's return value into its parent's accumulator. Blank
# line between each section, before the next heading. `close` ends the section
# that the child is the content of.
combine_child_output <- function(output, added, close = NULL) {
  added <- stringi::stri_remove_empty_na(added)
  output <- stringi::stri_c(output, added, close, sep = "\n\n", ignore_null = TRUE)
  if (length(output) > 0) output else ""
}

assert_node_output <- function(output) {
  if (length(output) != 1 || is.na(output)) {
    cli::cli_abort(c(
      "x" = "Internal error in {.fn gen_qmd_structure}",
      "!" = "{.val output} is {output}",
      i = "Please create a bug report at {.url https://github.com/NIFU-NO/saros.base/issues}."
    ))
  }
  output
}

# The values one level iterates over.
#
# `for (value in <factor>)` hands the body a character, not a factor element,
# so the loop engine -- which indexes with [[ ]] -- has to coerce or it would
# pass a one-element factor where the recursion passes a string. Non-factor
# columns are left alone, since `for` yields their elements unchanged.
level_values <- function(grouped_data, level) {
  values <- unique(grouped_data[[level]])
  if (is.factor(values)) as.character(values) else values
}

gen_group_structure_recursion <-
  function(grouped_data,
           grouping_structure,
           chapter_structure,
           ignore_heading_for_group,
           replace_heading_for_group,
           prefix_heading_for_group,
           suffix_heading_for_group,
           glue_heading_for_group,
           section_layout = NULL) {
    walk <- function(grouped_data, level, grouping_structure) {
      output <- character()

      if (level > ncol(grouped_data)) {
        return(output)
      }

      for (value in level_values(grouped_data, level)) {
        node <-
          gen_qmd_node(
            value = value,
            grouped_data = grouped_data,
            level = level,
            grouping_structure = grouping_structure,
            chapter_structure = chapter_structure,
            output = output,
            ignore_heading_for_group = ignore_heading_for_group,
            replace_heading_for_group = replace_heading_for_group,
            prefix_heading_for_group = prefix_heading_for_group,
            suffix_heading_for_group = suffix_heading_for_group,
            glue_heading_for_group = glue_heading_for_group,
            section_layout = section_layout
          )
        output <- node$output

        added <- walk(node$sub_df, level + 1, node$grouping_structure)
        output <- combine_child_output(output, added, close = node$close)
      }

      wrap_level(assert_node_output(output), grouped_data, level, section_layout)
    }

    walk(grouped_data, 1, grouping_structure)
  }

gen_group_structure_loop <-
  function(grouped_data,
           grouping_structure,
           chapter_structure,
           ignore_heading_for_group,
           replace_heading_for_group,
           prefix_heading_for_group,
           suffix_heading_for_group,
           glue_heading_for_group,
           section_layout = NULL) {
    # One list element per activation the recursion would have had.
    new_frame <- function(grouped_data, level, grouping_structure) {
      beyond <- level > ncol(grouped_data)
      list(
        grouped_data = grouped_data,
        level = level,
        grouping_structure = grouping_structure,
        values = if (beyond) character() else level_values(grouped_data, level),
        idx = 1L,
        output = character(),
        beyond = beyond
      )
    }

    stack <- list(new_frame(grouped_data, 1, grouping_structure))
    # Carries a finished child's return value back to the parent, arriving
    # exactly where `added <- walk(...)` receives it in the recursion.
    pending <- NULL
    have_pending <- FALSE

    repeat {
      depth <- length(stack)
      frame <- stack[[depth]]

      # The recursion's early return: character(), and crucially *before* the
      # length-1 assertion, which it therefore never reaches.
      if (frame$beyond) {
        stack[[depth]] <- NULL
        pending <- character()
        have_pending <- TRUE
        if (length(stack) == 0L) {
          return(pending)
        }
        next
      }

      if (have_pending) {
        frame$output <- combine_child_output(frame$output, pending, close = frame$close)
        have_pending <- FALSE
        frame$idx <- frame$idx + 1L
      }

      # End of this level's loop.
      if (frame$idx > length(frame$values)) {
        output <- wrap_level(
          assert_node_output(frame$output), frame$grouped_data, frame$level, section_layout
        )
        stack[[depth]] <- NULL
        pending <- output
        have_pending <- TRUE
        if (length(stack) == 0L) {
          return(pending)
        }
        next
      }

      node <-
        gen_qmd_node(
          value = frame$values[[frame$idx]],
          grouped_data = frame$grouped_data,
          level = frame$level,
          grouping_structure = frame$grouping_structure,
          chapter_structure = chapter_structure,
          output = frame$output,
          ignore_heading_for_group = ignore_heading_for_group,
          replace_heading_for_group = replace_heading_for_group,
          prefix_heading_for_group = prefix_heading_for_group,
          suffix_heading_for_group = suffix_heading_for_group,
          glue_heading_for_group = glue_heading_for_group,
          section_layout = section_layout
        )
      frame$output <- node$output
      # A list, so that a NULL takes away the line of the sibling before
      frame["close"] <- list(node$close)

      stack[[depth]] <- frame
      stack[[depth + 1L]] <- new_frame(node$sub_df, frame$level + 1, node$grouping_structure)
    }
  }

#' @keywords internal
gen_qmd_structure <-
  function(chapter_structure,
           ignore_heading_for_group = NULL,
           replace_heading_for_group = NULL,
           prefix_heading_for_group = NULL,
           suffix_heading_for_group = NULL,
           glue_heading_for_group = NULL,
           section_layout = NULL,
           engine = c("recursion", "loop")) {
    engine <- rlang::arg_match(engine)

    grouping_structure <- dplyr::group_vars(chapter_structure)

    grouped_data <-
      chapter_structure |>
      dplyr::grouped_df(vars = grouping_structure) |>
      dplyr::distinct(dplyr::pick(tidyselect::all_of(grouping_structure)))

    engine_fn <-
      switch(engine,
        recursion = gen_group_structure_recursion,
        loop = gen_group_structure_loop
      )

    engine_fn(
      grouped_data = grouped_data,
      grouping_structure = grouping_structure,
      chapter_structure = chapter_structure,
      ignore_heading_for_group = ignore_heading_for_group,
      replace_heading_for_group = replace_heading_for_group,
      prefix_heading_for_group = prefix_heading_for_group,
      suffix_heading_for_group = suffix_heading_for_group,
      glue_heading_for_group = glue_heading_for_group,
      section_layout = section_layout
    )
  }
