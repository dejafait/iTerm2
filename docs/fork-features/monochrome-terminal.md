# Live monochrome terminal rendering

[Back to the feature index](../../README.md) · [Internal feature PR #5](https://github.com/dejafait/iTerm2/pull/5)

## Why this feature exists

Colored terminal programs can choose faint foregrounds and backgrounds that become unreadable on monochrome displays. Rendering-time black/white conversion preserves contrast and inverted selections without replacing stored colors.

## Behavior and setup

The fifth feature overrides terminal text colors at rendering time, including ANSI 16/256-color, RGB, dual-mode and faint text. Unlike a theme, programs cannot bypass it by choosing gray text or their own backgrounds. It does not recolor tab bars or window controls.

Open **Settings → Advanced**, search **Monochrome terminal rendering**, and set:

- **0** — original profile colors (default).
- **1** — contrast-preserving monochrome, preferring black on white for equal colors.
- **2** — contrast-preserving monochrome, preferring white on black for equal colors.

For each cell, the renderer compares the original foreground and background using linear-light sRGB luminance (0.2126 red + 0.7152 green + 0.0722 blue). The lighter color becomes white and the darker color becomes black. Equal luminance uses the preferred polarity above. Application inversions and explicit colored backgrounds therefore remain distinguishable, including highlighted rows in terminal tools such as ncdu. Foreground-dependent background runs are kept separate in both CPU and Metal rendering.

Changes apply immediately to existing sessions and scrollback, without restarting the app or its jobs. Selection, search results and the cursor use inverted black/white contrast. Fonts, bold and italic remain unchanged. Dimming, faint alpha, background images and transparency cannot wash out terminal text while this mode is active. Turning it off restores the stored profile/application colors; it does not overwrite the palette or terminal cells. Inline images and color-font emoji keep their intrinsic artwork; this is a text-color mode, not a whole-window grayscale filter.

![Profile gray and colored text compared with monochrome text](../screenshots/monochrome-terminal.png)

Offscreen native text-color processing fixture with generic sample text; no personal terminal contents.
