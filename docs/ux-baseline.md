# Expected Behaviors Baseline

Item text: `~/.claude/skills/new-app/references/ux-baseline.md`.
One row per item. N/A needs a reason; silence is not N/A. Missing rows
without a reason block Gate A.

| Item | Status (present / missing / N/A) | Reason | Evidence (file:line or screenshot) |
| --- | --- | --- | --- |
| Drag-to-reorder lists | N/A | No user-orderable lists; step order is fixed. |  |
| Long-press context menu | present | Step rows: mark done, skip, doesn't apply, clear. | HomeView.swift ChapterView .contextMenu |
| Swipe actions on rows | present | Leading Done; trailing Skip and N/A. Buttons in the step screen are the non-gesture path. | HomeView.swift ChapterView .swipeActions |
| Pull-to-refresh | N/A | No remote data; content is bundled. |  |
| Pinch/double-tap zoom | N/A | No images, maps or canvases. |  |
| Text fields keyboard behaviour | present | Only the system search field. | HomeView.swift .searchable |
| Undo instead of confirm dialogs | present | Step answers and delete-all use an Undo toast. | StepView.swift, RootView.swift |
| Autosave drafts | N/A | No typed drafts; progress saves on every action. | ProgressStore.swift |
| Shake / Cmd-Z undo | N/A | No text editing; undo is the toast. |  |
| Loading state | N/A | Content is bundled and loads instantly. |  |
| Empty state with next action | present | No steps for level/iOS; no search results with a hint. | HomeView.swift SearchResults |
| Error state with retry | N/A | No network or user-recoverable errors; bundled content failure is a build defect caught by ContentValidationTests. |  |
| Offline state | N/A | App is fully offline by design. |  |
| Optimistic UI | N/A | All actions are local and instant. |  |
| Haptics on meaningful events | present | Success haptic on Done; not verified on a device. | StepView.swift .sensoryFeedback |
| Button pressed/disabled/in-progress states | present | DBButtonStyle has pressed, disabled, loading; no double-submit risk (local). | Components.swift |
| Search over ~15 items | present | Home search over 43 to 50 steps. | HomeView.swift |
| Sort and filter, remembered | missing | Deferred: chapters have a fixed order; a status filter would help. Not blocking. |  |
| Back gesture works | present | NavigationStack default. |  |
| Deep links | N/A | No URL scheme; avoids an input surface for a privacy app. |  |
| State restores after relaunch | present | Level and progress restore. The last open screen does not. | ProgressStore.swift |
| Keyboard shortcuts / menu bar | N/A | iPhone only. |  |
| Share / copy / export | present | Export my progress via share sheet. | SettingsView.swift |
| Dark mode | present | Light and dark checked in the simulator. | docs/design/screenshots |
| Dynamic Type | present | Checked at accessibility-extra-extra-extra-large; fixes applied. | docs/design/screenshots/a11y-xxxl-home.png |
| Reduce Motion | present | Springs and fades go instant (`dbAnimation`, `dbAnimate`). The delete toast fades instead of sliding. | Theme.swift dbSpring |
| High contrast | missing | Not tested. |  |
| VoiceOver labels and 44pt targets | present | Labels in code and 44pt minimums; not tested with VoiceOver. | Components.swift |
| Gestures have visible alternatives | present | Swipe actions have on-screen buttons in the step view. |  |
| Safe areas | present | Layout uses system insets. |  |
| Landscape / iPad / resizable | N/A | iPhone portrait only (Info.plist). | project.pbxproj |
| Locale / language | missing | English only; localization deferred. |  |
| Notifications opt-in | N/A | No notifications built. |  |
| Settings has export, deletion, privacy | present | All three. | SettingsView.swift |
| Animations 150-300ms, spring | present | 0.3s spring. | Theme.swift |
| Onboarding skippable and short | present | One welcome screen, one tap, then the level picker. | RootView.swift |
| Sensible defaults | present | Level remembered; Secure preselected. | RootView.swift |
