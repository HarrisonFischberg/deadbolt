---
name: DeadBolt
description: A calm, serious iPhone security walkthrough. Vault Indigo with the Keyhole layout, light and dark modes.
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
  tile: "8px"
  chip: "12px"
  button: "16px"
  card: "20px"
  sheet: "28px"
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
**Creative North Star: "The Quiet Vault"**, in the **Keyhole** layout (chosen 2026-11-10).

Calm and serious, like a well-made iPhone app. Every main screen opens on an indigo header and carries its content on a paper sheet below it. The app icon's shield and keyhole are the one motif: the shield fills on Home as steps are handled, and marks the Settings destination on a step. Heavy tight headlines, mono labels for counters and Settings paths. It never claims your phone is safe; it shows you what to do.

## Themes
One theme, **Vault Indigo** (Classic Blue was removed 2026-11-09). Appearance is Match System (the default), Light or Dark. Tokens live in `Palette` and `DB` in `Deadbolt/Design/Theme.swift`; views read them through `DB.*` and never use raw values.

### Vault Indigo (default)
Built from one main colour: the accent is the main hue turned 137.5°, the supporting shade is the main at 40% saturation.
- **Indigo** (#2E4BA8): the header, primary buttons, selected states. White on it is 7.8:1. Icons and pips in dark mode use #8EA2E6 (6.2:1 on card).
- **Brick** (#A8352E): needs-attention outlines only (iOS changed, guide cautions). Never decoration.
- **Slate** (#535E83): secondary text in light mode (5.9:1 on paper), dividers.
- **Paper** #F3F4FA / #12162B, **Card** #FFFFFF / #1D2342, accent text #2E4BA8 / #B9C6F2.

### Header tokens
The header is the same indigo in light and dark.
- `DB.header` #2E4BA8: header ground and navigation bar.
- `DB.onHeader` white: titles, counts, the filled part of the shield and filled pips (7.8:1).
- `DB.onHeaderMuted` #B9C6F2: mono labels on the header (4.6:1). Not for body text.
- `DB.track`: unfilled pips and rails on paper and card (primary at 14%). Decorative: the written count beside it carries the meaning.

**The Text Contrast Rule.** Small accent text uses indigo #2E4BA8 on light and #B9C6F2 on dark. Never the dark-mode icon tint (#8EA2E6) for small text on light. On the header, text is white; only mono labels use the muted tint.

## Typography
System SF Pro, black weight for display, SF Mono for labels. All sizes use system text styles so they follow Dynamic Type; the one exception is Home's big count, a scaled metric tied to Large Title.
- `Font.dbDisplay(_:)`: screen titles (on the header) and the count.
- `Font.dbSection`: section headings on the sheet ("Chapters", "Situation guides"). Sentence case.
- `Font.dbLabel`: mono caps for counters, level and Settings paths only.
- Body, headline, footnote: system styles.

## Layout
One column, 24pt gutters, one idea per screen. 44pt minimum touch targets.
- **Header**: `dbHeader()` holds the mono label, the title and, where there is progress, pips. The navigation bar continues it with `dbHeaderBar()` (solid indigo, light text, at every scroll position).
- **Sheet**: `dbSheet()` carries the content on paper with 28pt top corners. Home is the exception: its header ends in a straight edge and the Next card sits half on it.
- **Home order**: count and shield, Next card, any notes (carry-over, iOS changed), situation guides as one sideways row, chapters in one grouped card.
- Primary actions are pinned to the bottom on Welcome, the level picker and Step. Home's primary action is the Next card.
- One filled button per screen.

## Elevation & Depth
Flat cards on paper. One raised surface per screen at most (`dbRaised()`): the Next card on Home and pop-ups. Tonal layering (card over paper) in dark mode. No coloured glows.

## Shapes
Rounded: tiles 8, chips and notes 12, buttons 16, cards 20, sheet 28. Rows inside a grouped card are split by hairlines, not given their own cards.

## Motif and icons
- `ShieldShape` and `KeyholeShape` are the app icon's shapes (ported from `store/make_icon.py`). Use them only as `ShieldGauge` (Home header, chapter pop-up) and `ShieldMark` (Settings destination, Welcome). Don't scatter them as decoration.
- **The Shield Rule.** The shield counts steps the user marked, nothing else. It always sits beside the words "steps handled", and a full shield comes with "This is your own record. DeadBolt can't see or confirm your settings." Never caption it with "protected", "safe" or "secure".
- Everything else is SF Symbols, one weight per context. No emoji.

## Components
Code: `Deadbolt/Design/Components.swift`.
- Button (primary, secondary; default, pressed, disabled).
- Press style (`DBPressStyle`): the pressed state for every card or row you tap to open or pick. Cards dip, rows in a grouped card tint.
- Level card (selected/unselected).
- Shield gauge and shield mark.
- Pips: one per step, filled when handled, taller for the step on screen; on header or on card. Always next to a written count.
- Breadcrumb: destination first. The path so far in mono, the last stop in bold. Text only, never a link.
- Trade-off note.
- Chapter row, situation guide chip, Next card (in `Features/`).

## Motion
Tokens in `DB.Motion`; all of it is skipped under Reduce Motion.
- `move` (spring, 0.3s): presses, pips filling.
- `fill` (spring, 0.7s): the shield rising to a new count on Home and in the chapter pop-up.
- `select` (ease-out, 0.18s): selection and fades, including one step fading into the next.
- `press` (ease-out, 0.1s) with `pressScale` 0.97: touch-down on buttons and cards. Rows and text fields don't scale.
- Haptics (`DB.Haptic`): success on Done and on finishing a chapter (one tap, never both), selection when the level changes, warning when everything is deleted. Nothing else.
- What each control does when touched is listed in `docs/interaction-matrix.md`.

## Do's and Don'ts
### Do:
- **Do** show Settings paths as plain breadcrumbs.
- **Do** respect Reduce Motion (springs become instant).
- **Do** keep a written count next to every shield and pip row.
### Don't:
- **Don't** say the phone "is secure" or "unhackable", in words or by captioning the shield.
- **Don't** add Settings buttons that pretend to deep-link.
- **Don't** add a second filled button or a second raised card to a screen.
