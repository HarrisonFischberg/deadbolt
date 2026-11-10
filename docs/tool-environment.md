# Tool environment

Verified: 2026-11-02

| Tool | Available | Version | How verified |
| --- | --- | --- | --- |
| Replica | TODO | | |
| REA (MCP tools answer, not just skill installed) | TODO | | |
| Claude Code `/goal` | TODO | | |
| Ralph fresh-context shell loop | TODO | | |
| Impeccable (`/impeccable` listed in session) | TODO | | |

## Section F — design, accessibility, quality layer

| Skill | Available | Version / source | How verified |
| --- | --- | --- | --- |
| ui-ux-pro-max (design decisions) | TODO | | |
| fixing-accessibility (edit-time a11y) | TODO | | |
| web-quality-audit + siblings (evidence) | TODO | | |

Missing tool or credential = BLOCKED, never PASS.

Impeccable install: record the command, version, install location, and
whether a session restart was needed. Its SessionStart / PostToolUse
(Edit|Write) / Stop hooks in `.claude/settings.local.json`: record them here
and keep them unless the owner runs `/impeccable hooks off`.

## Run 2026-11-02 (lean mode)
- Platform: iPhone only, iOS 17+, native SwiftUI. Xcode 27.2 (27B52); simulator runtime iOS 27.0 only (no 17/18 runtimes to test per-version content; content is data-driven and unit-tested).
- Impeccable: already in the session skill list; not reinstalled.
- Not yet verified this run: Replica, REA, /goal, ralph quickstart (REA/Replica not needed: no references).
- 3B (2026-11-02): concepts built in worktrees ../deadbolt-ui-1..3, screenshots via xcrun simctl (iPhone 18 Pro, iOS 27). Impeccable shape/new-work playbooks NOT run in full: brief was settled by blueprint, so the three worlds were framed directly; no critique/audit run yet.
