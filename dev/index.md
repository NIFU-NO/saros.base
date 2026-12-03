# saros.base: Semi-Automatic Reporting of Ordinary Surveys - base functions

## Sub-package

saros.base is merely an upstream sub-package used in
the[{saros}-package](https://github.com/NIFU-NO/saros/). Go there for
common presentation of the packages, or see [here for documentation of
the saros.base-functions](https://nifu-no.github.io/saros.base/).

## Versions

saros.base has two release lines.

- **1.x** is the released line. `install.packages("saros.base")`
  installs it from CRAN. It receives bug fixes only, on the [`v1`
  branch](https://github.com/NIFU-NO/saros.base/tree/v1).
  `pak::pak("NIFU-NO/saros.base@v1")` installs the latest of those.
- **2.x** is in development on `main` and has not been released.
  `pak::pak("NIFU-NO/saros.base")` installs it. It will change behaviour
  relative to 1.x, and each such change is listed under “Breaking
  changes” in `NEWS.md`.
