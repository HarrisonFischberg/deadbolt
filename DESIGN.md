---
name: DeadBolt
description: A calm, serious iPhone security walkthrough. Vault Indigo by default, Classic Blue as an option, each with light and dark modes.
colors:
  accent: "#3C7AF6"
  accent-fill: "#0A5FE0"
  accent-deep: "#073FAB"
  accent-light: "#76A7FF"
  paper-light: "#F2F6FC"
  card-light: "#FFFFFF"
  paper-dark: "#0B1220"
  card-dark: "#152036"
typography:
  display:
    fontFamily: "SF Pro"
    fontWeight: 900
    letterSpacing: "-0.04em"
  label:
    fontFamily: "SF Mono"
    fontWeight: 600
rounded:
  chip: "12px"
  card: "20px"
  button: "16px"
spacing:
  xs: "4px"
  s: "8px"
  m: "12px"
  l: "16px"
  xl: "24px"
  xxl: "32px"
---

# Design System: DeadBolt

## Overview
**Creative North Star: "The Quiet Vault"**

Calm and serious, like a well-made iPhone app. White and blue in light mode, deep navy in dark mode. Heavy tight headlines, mono labels for step counters and Settings paths, one shield-lock icon. It never claims your phone is safe; it shows you what to do.

## Themes
Two themes, picked in Settings (default **Vault Indigo**). Appearance is Match System (the default), Light or Dark. Tokens live in `Palette` in `Deadbolt/Design/Theme.swift`; views read them through `DB.*`, and RootView rebuilds the screen when the theme changes.

### Vault Indigo (default)
Built from one main colour: the accent is the main hue turned 137.5°, the supporting shade is the main at 40% saturation.
- **Indigo** (#2E4BA8): primary buttons, headers, selected states. White on it is 7.8:1. Icons in dark mode use #8EA2E6.
- **Brick** (#A8352E): needs-attention outlines only (iOS changed, guide cautions). Never decoration.
- **Slate** (#535E83): secondary text in light mode (5.9:1 on paper), dividers and swatches.
- **Paper** #F3F4FA / #12162B, **Card** #FFFFFF / #1D2342, accent text #2E4BA8 / #B9C6F2.

### Classic Blue (the original look, below)
- **Fill blue** (#0A5FE0): primary buttons and selected states. White text on it is 5.6:1.
- **Bright blue** (#3C7AF6): icons and large moments only.
- **Light blue** (#76A7FF): accent text on navy.
- **Paper** (#F2F6FC light, #0B1220 dark) and **Card** (#FFFFFF light, #152036 dark).
**The Text Contrast Rule.** Small accent text uses fill blue on light and light blue on dark. Never bright blue on white for small text.

## Typography
System SF Pro, black weight for display, SF Mono for labels. All sizes use system text styles so they follow Dynamic Type; no fixed point sizes.

## Layout
One column, 24pt gutters, one idea per screen. Primary actions pinned to the bottom. 44pt minimum touch targets.

## Elevation & Depth
Soft ambient shadows on cards in light mode; tonal layering (card over paper) in dark mode.

## Shapes
Rounded: chips 12, buttons 16, cards 20.

## Components
Button (primary, secondary; default, pressed, disabled, loading), Level card (selected/unselected), Breadcrumb (text only, never a link), Trade-off note, Bolt progress bar. Code: `Deadbolt/Design/Components.swift`.

## Do's and Don'ts
### Do:
- **Do** show Settings paths as plain breadcrumbs.
- **Do** respect Reduce Motion (springs become instant).
### Don't:
- **Don't** say the phone "is secure" or "unhackable".
- **Don't** add Settings buttons that pretend to deep-link.
