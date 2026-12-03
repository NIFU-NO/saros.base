# saros.base: Semi-Automatic Reporting of Ordinary Surveys - base functions

## Sub-package

saros.base is merely an upstream sub-package used in
the[{saros}-package](https://github.com/NIFU-NO/saros/). Go there for
common presentation of the packages, or see [here for documentation of
the saros.base-functions](https://nifu-no.github.io/saros.base/).

## Versions

saros.base has two release lines.

- **1.x** is the released line. CRAN carries 1.2.0, which
  `install.packages("saros.base")` installs. Later 1.x versions are
  released on GitHub only: `pak::pak("NIFU-NO/saros.base@v1.3.0")`
  installs 1.3.0, and `pak::pak("NIFU-NO/saros.base@v1")` installs the
  latest 1.x. This line receives bug fixes only, on the [`v1`
  branch](https://github.com/NIFU-NO/saros.base/tree/v1).
- **2.x** is in development on `main` and has not been released.
  `pak::pak("NIFU-NO/saros.base")` installs it. All new features and
  improvements go here. It will change behaviour relative to 1.x, and
  each such change is listed under “Breaking changes” in `NEWS.md`.
