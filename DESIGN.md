---
name: DeadBolt
description: A calm, serious iPhone security walkthrough. Vault Indigo, with light and dark modes.
colors:
  accent-fill: "#2E4BA8"
  attention: "#A8352E"
  supporting: "#535E83"
  accent-text-dark: "#B9C6F2"
  paper-light: "#F3F4FA"
  card-light: "#FFFFFF"
  paper-dark: "#12162B"
  card-dark: "#1D2342"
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
One theme, **Vault Indigo** (Classic Blue was removed 2026-11-09). Appearance is Match System (the default), Light or Dark. Tokens live in `Palette` in `Deadbolt/Design/Theme.swift`; views read them through `DB.*`.

### Vault Indigo (default)
Built from one main colour: the accent is the main hue turned 137.5°, the supporting shade is the main at 40% saturation.
- **Indigo** (#2E4BA8): primary buttons, headers, selected states. White on it is 7.8:1. Icons in dark mode use #8EA2E6.
- **Brick** (#A8352E): needs-attention outlines only (iOS changed, guide cautions). Never decoration.
- **Slate** (#535E83): secondary text in light mode (5.9:1 on paper), dividers.
- **Paper** #F3F4FA / #12162B, **Card** #FFFFFF / #1D2342, accent text #2E4BA8 / #B9C6F2.

**The Text Contrast Rule.** Small accent text uses indigo #2E4BA8 on light and #B9C6F2 on dark. Never the dark-mode icon tint (#8EA2E6) for small text on light.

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
