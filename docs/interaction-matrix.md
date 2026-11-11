# Interaction matrix

How DeadBolt responds to touch: motion, gestures, haptics and states. Written 2026-11-11 on the Keyhole layout.
Tokens are in `Deadbolt/Design/Theme.swift` (`DB.Motion`, `DB.Haptic`); rules are in `DESIGN.md`.

Status: **done** (this pass), **there** (already in the app), **n/a** (with the reason), **device** (built, but only a real iPhone can confirm the feel).
Under Reduce Motion every animation below is instant unless the row says otherwise.

## Journeys and components

| Component or journey | Trigger and intent | Visual response | Gesture + other way in | Haptic | States, Reduce Motion | Pri | Status |
|---|---|---|---|---|---|---|---|
| Filled and tinted buttons (`DBButtonStyle`) | Tap: act | Dips to 0.97 and dims at touch-down, springs back; 0.4 opacity when disabled | Tap; VoiceOver button | none | default, pressed, disabled | P1 | there (dip now uses the shared `pressScale`) |
| Cards you open or pick: level cards, guide chips, guide step rows, search results (`DBPressStyle`) | Tap: open or select | Dips to 0.97 and dims in 0.1 s, no layout shift; cancels when the finger slides off or a scroll starts | Tap | none | pressed; dim only under Reduce Motion | P1 | done (had no pressed state) |
| Chapter rows in Home's grouped card (`DBPressStyle(row:)`) | Tap: open chapter | Row tints like a system row; no scale inside a grouped card | Tap | none | pressed | P1 | done |
| Level picker | Tap a card: pick a level | Ring, tick and shadow cross-fade (0.18 s, no bounce); button title follows | Tap; VoiceOver "selected" trait | selection, when the level changes | selected, pressed | P2 | done (haptic, press); selection fade was there |
| Step: Done / Skip / Doesn't apply | Tap: record an answer and move on | Sheet content cross-fades to the next step (0.18 s), page returns to the title, current pip slides along, "Saved · Undo" row fades in for 8 s | Tap; toolbar up/down arrows and "Previous step" to move without answering | success on Done only | pressed; a second tap within 0.4 s is ignored so the next step isn't answered unread; VoiceOver focus moves to the new title and hears "Saved. Undo is available." | P1 | done (cross-fade, pip slide, double-tap guard); undo, focus, announcement were there |
| Step: Undo | Tap Undo in the Saved row | Returns to the step with its earlier answer | Tap, 44 pt target | none | row disappears after 8 s or on going back | P1 | there (target widened to 44 pt) |
| Chapter list rows | Open a step, or mark it without opening | Status icon swaps with a symbol replace; header pips and count update | Swipe right = Done (full swipe), swipe left = Skip / N/A; long press = menu with Mark done, Skip, Doesn't apply, Clear; all also reachable by opening the step, and VoiceOver gets them as actions | success on Done | marked states carry a spoken label | P1 | done (icon transition, haptic); swipes and menu were there |
| Finishing a chapter | Last step of a chapter handled | Jumps to Home, pop-up fades in (0.18 s), card springs from 0.9, rings and sparks once, shield rises to the new count; fades out on Continue | Continue button; modal for VoiceOver, announced | success, once (the step's own Done haptic is suppressed) | Reduce Motion: no rings, sparks, spring or fade; shield shows the new count | P1 | done (fade in/out, single haptic); the rest was there |
| Home shield and count | Return to Home after handling steps | Shield fill rises (0.7 s spring); pips spring | none (read-only) | none | hidden from VoiceOver, count is spoken | P2 | there |
| Home notes (carried-over, iOS changed) | Tap Got it / Dismiss / Re-check | Note fades out and the list closes the gap (0.18 s) | Tap | none | n/a | P3 | done (used to vanish in one frame) |
| Delete all my data | Tap in Settings | Sheet closes, toast "All data deleted · Undo" slides up; fades instead under Reduce Motion | Tap Undo (44 pt); VoiceOver hears it and gets 10 s | warning | undo restores everything; toast lasts 2 s by an earlier decision (see below) | P1 | done (haptic, target, Reduce Motion); undo was there |
| Search on Home | Type in the search field | Header swaps to "N STEPS FOUND", results list or empty state | Dragging the list lowers the keyboard; Cancel clears | none | empty state with a hint | P2 | done (keyboard dismiss); the rest was there |
| Send Debug Logs | Type a note, tap Send | Button reads "Gathering logs…" and is disabled while it works; footer explains a failure | Dragging the list lowers the keyboard | none | disabled when empty or sending; draft is kept | P2 | done (keyboard dismiss); the rest was there |
| Navigation | Push, pop, edge-swipe back, sheet | System transitions; edge-swipe back kept on Home's custom bar; Settings sheet drags to dismiss | Back button, house button, Done | none | system handles Reduce Motion | P1 | there |
| Appearance picker, Export, Privacy policy | Tap | Native list controls and share sheet | native | system | native | P3 | there |

## The 20 motion ideas

| # | Idea | Status |
|---|---|---|
| 1 | Ease-out entrances | done: `select` and `press` are ease-out |
| 2 | Menus 150–250 ms | there: only system context menus |
| 3 | Stagger rows | n/a: content must not wait; lists are short and already on screen |
| 4 | 0.97 press | done: `DB.Motion.pressScale` on buttons and cards, not on rows or fields |
| 5 | Knob stretch | n/a: no custom sliders or switches |
| 6 | Stagger secondary detail | there: pop-up rings and sparks trail the card by 0.1–0.3 s |
| 7 | Arcs | n/a: nothing travels from a source to a destination |
| 8 | Success pulse | there: chapter pop-up, once, with text and count |
| 9 | Ease-in-out for programmatic moves | n/a: the only programmatic move is the scroll back to a step's title, which is instant by design |
| 10–12 | Popovers from and to their trigger | n/a: no custom popovers; system menus do this |
| 13 | No bounce in everyday UI | partly: new press and fades have none; buttons, pips and the shield keep the house spring (owner decision) |
| 14 | No tween while held | there: only system scrolling and swipes track the finger |
| 15 | Shorter exits | n/a: fades are already 0.18 s |
| 16 | Overlap outgoing and incoming | done: step cross-fade |
| 17 | Masks | there: the shield fills through a mask |
| 18 | Cross-fade icons | done: chapter list status icons; level tick was there |
| 19 | Rubber-banding | there: system only; the header colour extends under the pull |
| 20 | Shared-element identity | n/a: no element appears on both sides of a push |

## Not applicable

| Behaviour | Why |
|---|---|
| Drag to reorder | Step order is the guide's order, not the user's |
| Pull to refresh, pagination, offline, slow or stale requests, optimistic rollback | No network and no remote data, by rule |
| Skeletons and progress bars | Everything loads from the bundle before the first frame |
| Pinch, pan, scrubbing | No images, maps or media |
| Unsaved-work prompts | Every answer saves at once; the support note is kept as a draft |
| Sound | The app has none |
| Shake to undo | No text editing beyond the support note, which the system handles |

## Needs a real iPhone

- All four haptics (Done, level pick, chapter finished, delete) and that a chapter's last step gives one tap, not two.
- Pressed states while scrolling Home and the guide strip (the system delays them slightly so a scroll doesn't flash).
- Swipe and long-press feel on the chapter list; VoiceOver focus after a step changes.
