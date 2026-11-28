---
name: release-and-collab-sync
description: >-
  Complete a task or prepare a build in EnglishHelper (Gist It) for seamless
  collaboration between Antigravity and Claude Code. Use before wrapping up a
  feature, cutting a TestFlight/App Store build, or handing off work across
  agents.
---

# Collaborative Handoff & Release Sync Checklist

Use this checklist before reporting a task complete or preparing a new build so that Claude Code, Antigravity, and the user stay completely aligned.

## 1. Documentation Sync (Required for Every Feature/Fix)

- **`CLAUDE.md` (`## Current Status`):** Record the technical summary, architectural rationale, new types/ports/templates, user rules, edge cases, and any simulator vs. device verification caveats. This is the shared memory Claude Code reads at session start.
- **`CHANGELOG.md`:** Add or update concise, user-facing release notes under the current version heading (written in plain language for Gist It users, matching existing style).
- **`GEMINI.md` / `Backend/GEMINI.md` / `.agents/skills/`:** Update ONLY if core architecture, module boundaries, invariants, build/test commands, or cross-layer contracts changed. Keep `GEMINI.md` under 20 KB (hard cap is 24 KB).
- **`docs/marketing/landing` & `support/index.html`:** Update if subscription gates (`AccessTier`) or major user-facing features changed.

## 2. Quality & Compliance Audit

- **6-language localization:** Verify every new `Loc.t(ru, en)` / `DSLoc.t(ru, en)` call has corresponding `fr`, `es`, `de`, `it` entries in `DesignSystem/LocCatalog.swift`.
- **UI conventions:** Confirm `ConfirmSheet` is used instead of `.confirmationDialog`, `Tokens.*` instead of raw colors, and `VerticalScrollView` is never nested inside cards.
- **Privacy manifests:** If a new required-reason API (UserDefaults, file timestamps, disk space, system boot time) was added to any target, declare it in that target's `PrivacyInfo.xcprivacy`.
- **XcodeGen:** If any files were added, removed, or moved, run `xcodegen generate`. Confirm `git status` shows no `*.xcodeproj` or `Secrets.xcconfig` staged.

## 3. Build Version Check (Release / TestFlight Builds Only)

In `project.yml`:
- `MARKETING_VERSION` — user-visible semantic version (e.g., `"2.0.2"`).
- `CURRENT_PROJECT_VERSION` — unique monotonically increasing build number per App Store / TestFlight upload.
- Re-run `xcodegen generate` after changing version/build numbers.

## 4. Verification Before Commit

Run all applicable suites:
```sh
xcodebuild test -scheme EnglishHelper -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0'
```
- Run `xcodebuild test -scheme EnglishHelperUITests -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0'` when navigation, tabs, paste, flashcards, or paywall flows changed.
- Run `cd Backend && npm test` when anything under `Backend/` or `FREE_PROMPT_OPENINGS` changed.
- State explicitly in your final response if anything requires physical-device verification (mic/STT, Soniox WebSocket, camera, App Attest, background Live Activity).
