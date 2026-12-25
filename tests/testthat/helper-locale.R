# Sets LC_CTYPE back to `locale`, a name that Sys.getlocale() gave (#418).
#
# On Windows the name can hold a letter outside ASCII, as in
# "Norwegian Bokmål_Norway.utf8". Sys.getlocale() gives it in the character
# set of that locale, and from a locale that is not UTF-8 Windows reads the
# letter in the other character set and refuses the name. The session then
# stays in that character set, and later tests in it cannot open files with
# such letters in their paths. A UTF-8 locale set by an ASCII name in between
# lets the name be read as it was written.
restore_ctype <- function(locale) {
  set <- function(x) suppressWarnings(Sys.setlocale("LC_CTYPE", x))
  set(locale)
  if (!identical(Sys.getlocale("LC_CTYPE"), locale)) {
    for (utf8 in c(".UTF-8", "C.UTF-8", "en_US.UTF-8", "English_United States.utf8")) {
      if (nzchar(set(utf8))) break
    }
    set(locale)
  }
  if (!identical(Sys.getlocale("LC_CTYPE"), locale)) {
    warning(
      "LC_CTYPE could not be set back to \"", locale, "\", and is \"",
      Sys.getlocale("LC_CTYPE"), "\".",
      call. = FALSE
    )
  }
  invisible(Sys.getlocale("LC_CTYPE"))
}
