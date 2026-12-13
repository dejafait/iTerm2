# iTerm2 — accessibility fork

This is an independent fork of [the official iTerm2 project](https://github.com/gnachman/iTerm2), a terminal emulator for macOS.

The goal is to add practical accessibility and usability improvements, particularly for **portrait displays** and **monochrome monitors**. This fork is experimental and is not an official iTerm2 release.

## Features

- [Multi-row bottom tabs](docs/fork-features/multirow-tab-bar.md)
- [Configurable palette-style tabs](docs/fork-features/palette-tab-style.md)
- [Synchronized bars on opposite sides](docs/fork-features/top-and-bottom-tab-bars.md)
- [Portrait-friendly Settings](docs/fork-features/portrait-settings.md)
- [Live monochrome terminal rendering](docs/fork-features/monochrome-terminal.md)
- [Fork version in the window title](docs/fork-features/fork-version-title.md)
- [Terminal status diagnostics](docs/fork-features/terminal-status-trace.md)
- [Execution permit crash fix](docs/fork-features/execution-permit-crash-fix.md)
- [Persistent hidden tabs](docs/fork-features/persistent-hidden-tabs.md)

## Feature branches and pull requests

Each feature has its own branch and an open pull request **inside this fork**. These PRs form a stack: each targets the preceding feature, starting from the stable upstream baseline on `main`. `release` points to the complete stack and is the default branch. This index and its linked pages are cumulative on each branch.

An official upstream pull request is optional and is opened only when explicitly requested by the fork owner. It never replaces the internal feature PR.

## Trying this fork

Download packaged release candidates and their SHA-256 files from the [Fork releases page](https://github.com/dejafait/iTerm2/releases). The release notes identify retrospective rebuilds of earlier snapshots.

For the original project's build instructions and general documentation, see:

- [Official iTerm2 README](https://github.com/gnachman/iTerm2/blob/master/README.md)
- [Official documentation](https://iterm2.com/documentation.html)
- [Official downloads](https://iterm2.com/downloads.html) — these contain the official application, without this fork's additions.

## Credits and license

All credit for the original iTerm2 application belongs to its authors and contributors. This fork builds on their work and preserves the project's existing license files and notices. See [LICENSE](LICENSE), [COPYING](COPYING), and [README.license](README.license).
