# Portrait-friendly Settings

[Back to the feature index](../../README.md) · [Internal feature PR #4](https://github.com/dejafait/iTerm2/pull/4)

## Why this feature exists

Desktop-width Settings forms can clip labels and controls on portrait monitors. This layout keeps the real settings usable at narrow widths and permits vertical scrolling.

## Behavior and setup

The fourth feature makes Settings resizable and readable on narrow portrait displays without scaling down text. Enable **Settings → Advanced → Use a resizable portrait-friendly Settings window**, then close and reopen Settings (the application and terminal sessions keep running). Disabled by default.

![Closing Settings at 800 points](../screenshots/portrait-settings-closing-800.png)

Offscreen capture of the real Closing controls at 800 points. The previously clipped first row is visible; no personal settings or desktop contents are included.

- At widths up to 900 points, controls flow into vertical rows, long labels wrap, and content scrolls vertically. The window supports an 800-point width and can be resized down to 640 points.
- The profile list and its actions move above the profile settings instead of consuming a permanent left column. The toolbar uses icons in narrow mode and returns to its previous presentation when widened.
- Scroll documents start at the correct origin, so the first row is not cut off. The initially selected sub-tab retains its content, and profile-list columns stay within their reserved height when the window is resized. Navigation and desktop forms stay anchored to the top in taller windows.
- Existing scroll wrappers around tall profile forms are reflowed into the outer portrait scroller. Native tables, text editors, font pickers and the Workgroups editor retain their own behavior. Nested pages such as General → AI use the available window height.
- The original controls, values, actions and bindings are retained. Widening restores the desktop form geometry. Switching sections preserves the user’s narrow window width instead of forcing a wider window.
- Oversized custom Settings sheets, including smart-selection and trigger editors, become resizable vertical forms. Native macOS file pickers are left to the system.
- This changes Settings, not terminal text, running jobs or profile contents. On narrow screens the initial window is constrained to the available screen area.
