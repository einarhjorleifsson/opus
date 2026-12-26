# Turns the shipped YAML into the dictionary and vocabulary articles, so the
# pages cannot say anything the YAML does not. Sourced by dictionary*.qmd and
# vocabulary.qmd; needs opus and yaml, and no network.

`%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a

TABLES <- c("HH", "HL", "CA", "LT")

read_spec <- function(file) {
  d <- yaml::read_yaml(system.file(file, package = "opus"))
  names(d$tables) <- vapply(d$tables, `[[`, "", "name")
  d$tables <- lapply(d$tables, function(t) {
    names(t$columns) <- vapply(t$columns, `[[`, "", "name")
    t
  })
  d
}

dict     <- read_spec("DATRAS-imbus.yaml")
dict_ice <- read_spec("DATRAS-ices.yaml")
registry <- yaml::read_yaml(system.file("DATRAS-known-issues.yaml", package = "opus"))
vocab    <- utils::read.csv(system.file("DATRAS-vocab-correction.csv", package = "opus"),
                            colClasses = "character", na.strings = NULL)
policy   <- do.call(rbind, lapply(TABLES, op_sentinel_policy))
spec     <- do.call(rbind, lapply(TABLES, op_field_spec))

# ---- text --------------------------------------------------------------

# Some of ICES's descriptions arrive with XML entities left in them
decode <- function(x) {
  x <- gsub("&lt;", "<", x, fixed = TRUE)
  x <- gsub("&gt;", ">", x, fixed = TRUE)
  gsub("&amp;", "&", x, fixed = TRUE)
}
esc <- function(x) {
  x <- decode(x)
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  gsub(">", "&gt;", x, fixed = TRUE)
}
# Prose from the YAML: `code`, *emphasis* and "--" as a dash
prose <- function(x) {
  x <- gsub("`([^`]+)`", "<code>\\1</code>", esc(x))
  x <- gsub("(^|[ (])\\*([[:alnum:]][^*<]*[[:alnum:]])\\*", "\\1<em>\\2</em>", x)
  gsub(" -- ", " \u2013 ", x, fixed = TRUE)
}
code <- function(x) paste0("<code>", esc(x), "</code>")
squash <- function(x) trimws(gsub("[[:space:]]+", " ", x))
emit <- function(...) cat(..., sep = "")
html <- function(x) emit("\n```{=html}\n", paste(x, collapse = "\n"), "\n```\n\n")

# `cells` is a data frame of finished HTML; its names are the header.
html_table <- function(cells) {
  row <- function(x, tag) paste0("<tr>", paste0("<", tag, ">", x, "</", tag, ">", collapse = ""), "</tr>")
  paste(c('<div class="table-responsive">',
          '<table class="table table-sm" data-quarto-disable-processing="true">',
          "<thead>", row(esc(names(cells)), "th"), "</thead>", "<tbody>",
          vapply(seq_len(nrow(cells)), function(i) row(unlist(cells[i, ]), "td"), ""),
          "</tbody></table></div>"), collapse = "\n")
}

field_page <- function(table) paste0("dictionary-", tolower(table), ".html")
field_link <- function(table, field, text = field) {
  sprintf('<a href="%s#%s">%s</a>', field_page(table), tolower(field), code(text))
}

# ---- one field ---------------------------------------------------------

legacy_name <- function(table, field) spec$old_name[spec$RecordHeader == table & spec$new_name == field]

flag <- function(col, what) what %in% unlist(Filter(is.character, as.list(col$constraints)))

code_map <- function(col) {
  v <- col$values
  if (is.null(v)) return(NULL)
  # A bare list of codes has no published meanings
  if (is.null(names(v))) return(data.frame(code = as.character(unlist(v)), label = "(no meaning published)"))
  data.frame(code = names(v), label = vapply(v, function(x) squash(as.character(x)), ""))
}

# Numbers in numeric order, before letters
code_order <- function(x) {
  n <- suppressWarnings(as.numeric(x))
  order(is.na(n), n, tolower(x))
}

type_words <- function(type) {
  known <- c(enum = "code", string = "text", date = "date",
             "number(quantity)" = "number", "number(ordinal)" = "number (ordered)",
             "number(id)" = "number (identifier)")
  stopifnot(type %in% names(known))
  unname(known[type])
}

range_text <- function(col) {
  if (is.null(col$range)) return("")
  r <- vapply(as.list(col$range), function(x) format(x, scientific = FALSE, trim = TRUE), "")
  paste(r, collapse = " to ")
}

without_stamp <- function(x) squash(sub("^Legacy field name: [^.]+\\.", "", squash(x %||% "")))

# Known issues that name this field in this table, under either name
field_issues <- function(table, field) {
  names_ <- c(field, legacy_name(table, field))
  hit <- Filter(function(i) {
    i$scope == "field-level" && grepl(paste0("\\b", table, "\\b"), i$table %||% "") &&
      any(trimws(strsplit(i$field, ",")[[1]]) %in% names_)
  }, registry$known_violations)
  vapply(hit, function(i) squash(i$issue), "")
}

write_field <- function(table, col) {
  f <- col$name
  ices <- dict_ice$tables[[table]]$columns[[f]]
  old <- legacy_name(table, f)
  keep <- policy[policy$table == table & policy$field == f & policy$action == "keep", ]

  facts <- c(
    if (old != f) paste("Legacy name", code(old)) else "Never renamed",
    type_words(col$type),
    if (!is.null(col$units)) paste("unit", esc(col$units)),
    if (nzchar(range_text(col))) paste("expected", esc(range_text(col))),
    if (flag(col, "primary_key") || flag(col, "foreign_key")) "part of the haul key",
    if (flag(col, "required") || flag(col, "primary_key")) "expected on every record")

  emit("### ", f, " {#", tolower(f), "}\n\n")
  about <- squash(col$description %||% "")
  html(c(
    paste0('<p class="text-muted">', paste(facts, collapse = " &middot; "), "</p>"),
    if (nzchar(about)) paste0("<p>", prose(about), "</p>")
    else "<p><em>ICES publishes no description of this field.</em></p>",
    if (nrow(keep)) sprintf(
      "<p><strong><code>-9</code> is an answer here</strong>, not a missing value: %s.</p>",
      esc(keep$label)),
    if (!is.null(ices) && flag(ices, "required") && !flag(col, "required") && !flag(col, "primary_key"))
      "<p>ICES documents this field as mandatory, but the archive has records without it.</p>",
    vapply(field_issues(table, f), function(i) {
      # A long entry opens on demand, so it does not bury the codes below it
      if (nchar(i) <= 250) return(paste0("<p><strong>Known issue.</strong> ", prose(i), "</p>"))
      paste0("<details><summary><strong>Known issue.</strong> ", prose(sub("^(.*?[.])\\s.*$", "\\1", i, perl = TRUE)),
             "</summary><p>", prose(i), "</p></details>")
    }, "")))

  codes <- code_map(col)
  if (!is.null(codes)) {
    codes <- codes[code_order(codes$code), ]
    html(c(sprintf("<details%s><summary>%d %s</summary>",
                   if (nrow(codes) <= 15) " open" else "", nrow(codes),
                   if (nrow(codes) == 1) "code" else "codes"),
           html_table(data.frame(Code = code(codes$code), Meaning = esc(codes$label))),
           "</details>"))
  }

  notes <- without_stamp(col$details)
  ices_about <- squash(ices$description %||% "")
  ices_notes <- without_stamp(ices$details)
  more <- c(
    if (nzchar(notes)) paste0("<p>", prose(notes), "</p>"),
    if (nzchar(ices_about) && decode(ices_about) != decode(about))
      paste0("<p><strong>ICES's own description:</strong> ", prose(ices_about), "</p>"),
    if (nzchar(ices_notes))
      paste0("<p><strong>Where ICES's sources differ:</strong> ", prose(ices_notes), "</p>"))
  if (length(more)) html(c("<details><summary>Evidence and curation notes</summary>", more, "</details>"))
}

# ---- one table ---------------------------------------------------------

write_overview <- function(table) {
  cols <- dict$tables[[table]]$columns
  html(html_table(data.frame(
    Field = vapply(cols, function(x) sprintf('<a href="#%s">%s</a>', tolower(x$name), code(x$name)), ""),
    `Legacy name` = vapply(cols, function(x) code(legacy_name(table, x$name)), ""),
    Type = vapply(cols, function(x) type_words(x$type), ""),
    Unit = vapply(cols, function(x) esc(x$units %||% ""), ""),
    `Expected range` = vapply(cols, function(x) esc(range_text(x)), ""),
    check.names = FALSE)))
}

write_fields <- function(table) for (col in dict$tables[[table]]$columns) write_field(table, col)

write_definitions <- function(table) {
  for (d in dict$tables[[table]]$definitions) {
    html(c(paste0("<p><strong>", code(d$name), "</strong> = ", code(d$expr), "</p>"),
           paste0("<p>", prose(squash(d$description)), "</p>"),
           "<details><summary>When it applies</summary>",
           paste0("<p>", prose(squash(d$details)), "</p>"), "</details>"))
  }
}

# ---- codes across tables ----------------------------------------------

all_codes <- do.call(rbind, unlist(lapply(TABLES, function(t) lapply(dict$tables[[t]]$columns, function(x) {
  m <- code_map(x)
  if (is.null(m)) NULL else data.frame(table = t, field = x$name, m)
})), recursive = FALSE))
rownames(all_codes) <- NULL

# The codes ICES's list holds, for a field in a table (no labels in this file)
ices_codes <- function(table, field) {
  v <- dict_ice$tables[[table]]$columns[[field]]$values
  if (is.null(names(v))) as.character(unlist(v)) else names(v)
}

vocab_key <- function(table, field) {
  k <- vocab$proposed_vocab_key[vocab$table == table & vocab$field == field]
  if (length(k) && !is.na(k) && nzchar(k)) k else NA_character_
}
vocab_link <- function(key) {
  if (is.na(key)) return("none")
  sprintf('<a href="https://vocab.ices.dk/services/api/Code/%s">%s</a>', key, code(key))
}
