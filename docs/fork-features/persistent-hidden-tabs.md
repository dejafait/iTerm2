# Persistent hidden tabs

The Tab menu lists the titles of explicitly hidden tabs below Restore All Hidden
Tabs, after a separator. These entries are disabled and have no action. The list
refreshes whenever the menu opens, using terminal-window and tab order. Renamed,
closed, hidden and restored tabs are reflected on the next opening. The separator
and list are omitted when there are no explicitly hidden tabs.

The **Tab** menu sits between **Window** and **Help**. Use **Hide Tab**
(Control–Option–Command–H) to put the active tab aside and **Restore All Hidden
Tabs** (Control–Option–Command–R) to show hidden tabs in all terminal windows.
Configure a different shortcut in macOS App Shortcuts using the exact menu
title.

Hiding keeps the tab and its panes in their existing window and position. Its
sessions keep running. Both tab bars and the keyboard tab switcher omit hidden
tabs. If the selected tab is the only one available, iTerm2 opens a tab using
the default profile before hiding it.

Window restoration stores the hidden flag alongside the usual arrangement
data. When restoration is enabled, hidden tabs remain hidden after reopening,
and their explicit titles and pane layout use the same restoration path as
visible tabs. A macOS reboot ends local processes. The recovered terminal
content depends on what the session restoration saved and the configured
scrollback limits. A hidden pane that exits remains in its tab for inspection
and manual restart. An immediate exit reported while restoring a session
also keeps the recovered pane open.

Native Tab Groups still work independently. Restoring a set-aside tab clears
its explicit hidden flag. A collapsed group continues to control the visibility
of its own members.

Numbered tab shortcuts count only visible tabs in display order. Command–9
selects the last visible tab. An unavailable number leaves the selection
unchanged. Next/previous tab navigation continues to skip hidden tabs.

Closing the active tab selects the nearest visible tab to its left, skipping
explicitly hidden tabs and collapsed group members. If none is on the left,
the nearest visible tab on the right is selected. If only hidden tabs would
remain, a new visible tab is opened before the closing tab is removed. Hidden
sessions keep running and remain hidden. If that replacement cannot open, the
last visible tab is retained. Closing the final tab of a window with no hidden
tabs keeps the normal window-close behavior.
