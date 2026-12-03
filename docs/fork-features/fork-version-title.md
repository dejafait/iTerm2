# Fork version in the window title

[Back to the feature index](../../README.md) · [Internal feature PR #6](https://github.com/dejafait/iTerm2/pull/6)

The title bar identifies which build is running when the main fork and Preview are open together. A versioned bundle supplies its public version through the `iTermForkVersion` metadata field. The window adds it after the current session title and status, for example `iterm2 | Ready | 3.7.9-rc7`.

The label appears automatically in versioned fork builds. The regular session title, custom title updates and window shortcut still work. A bundle without the version field keeps its existing title.
