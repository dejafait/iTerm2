# Multi-row bottom tabs

[Back to the feature index](../../README.md) · [Internal feature PR #1](https://github.com/dejafait/iTerm2/pull/1)

## Why this feature exists

A single row becomes difficult to navigate when many terminals share a narrow portrait display. Wrapping keeps tab titles readable without covering terminal contents.

## Behavior and setup

There is currently **one custom native feature**: a bottom tab bar that wraps onto multiple rows. It makes large collections of tabs easier to read when horizontal space is limited.

- Rows occupy their own space below the terminal instead of covering its contents.
- Choose automatic sizing based on minimum tab width, or a fixed number of tabs per row, such as six.
- The bar is limited to 40% of the window height; additional tabs remain accessible through the overflow menu.
- The feature is disabled by default.

![Native tabs wrapping into three rows](../screenshots/multirow-three-rows.png)

Native renderer fixture with sample titles; no personal terminal contents.

### Enable it

1. Open **Settings → Appearance → General** and set **Tab bar location** to **Bottom**.
2. Open **Settings → Advanced**. In the search field inside the Advanced panel, search for **Wrap bottom tabs** and enable **Wrap bottom tabs onto multiple rows**.
3. Search for **Number of tabs per row**:
   - **0** selects automatic sizing (the default).
   - **1–100** sets a fixed count; **6** gives six tabs per row.
4. In automatic mode, adjust **Minimum width of tabs in a wrapping bottom tab bar** if desired (default: 160 points). Fixed columns override this minimum.

The implementation and current testing notes are available in [the draft pull request within this fork](https://github.com/dejafait/iTerm2/pull/1). It is not an upstream submission. Broader manual testing, including dragging, tab groups and fullscreen, is still needed.
