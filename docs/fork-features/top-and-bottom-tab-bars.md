# Synchronized bars on opposite sides

[Back to the feature index](../../README.md) · [Internal feature PR #3](https://github.com/dejafait/iTerm2/pull/3)

## Why this feature exists

On a tall screen, the nearest tab bar may be far from the current pointer position. Mirrored navigation provides access from either edge while keeping a single tab selection.

## Behavior and setup

![The same tabs above and below the terminal](../screenshots/opposite-bars.png)

Native rendering fixture with sample tabs and placeholder terminal content.

The third feature adds an optional second native navigation bar on the opposite edge. Open **Settings → Advanced**, search **Show tab bars on opposite sides**, and enable it. It is disabled by default and can be toggled without restarting. The stored key remains `ShowTopAndBottomTabBars` for compatibility.

- Top or Bottom in **Appearance → General → Tab bar location** gives top + bottom.
- Left or Right gives left + right. Mixed horizontal/vertical pairs are not offered.
- Both bars select and close the same tabs and follow titles, status and selection. Each reserves its own space. The mirrored bar is navigation-only for dragging: reorder on the primary bar.
- Hidden/flashing bars do not reserve a second strip; very small windows clamp the secondary strip to keep terminal content space.
