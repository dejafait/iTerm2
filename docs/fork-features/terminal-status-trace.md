# Terminal status diagnostics

iTerm2 Fork Preview records status assertions as they arrive, including OSC 21337, OSC 7501, and scripting API writes. Each event records its source, a fixed status label and a random identifier for the session instance. It does not record titles, output, commands, details, or the original escape payload.

In Console, filter the macOS unified log by subsystem `org.iterm2.fork` and category `TerminalStatus`. Correlate timestamps and session identifiers within a single run. Preview enables the trace automatically. Fork can enable it with the `ForkTerminalStatusTrace` preference. macOS controls log retention.

The protocol identifies terminal-originated reports, independent of the scripting API. It does not identify which process wrote bytes to a shared terminal.
