# EnglishHelper (ships publicly as **Gist It**)

Personal-use iPhone app for living in a studied language across six configurable languages (`ru`, `en`, `fr`, `es`, `de`, `it` — interface, studied, and native). Four tabs: **Study** (dashboard, Caught, FSRS flashcards, Fix cards, Find duplicates), **Say it** (Voice), **Get it** (unified text / clipboard / voice / photo Translate & Explain + Online live interpreter), **History**.

- **iOS stack:** iOS 26 deployment target · Xcode 27 (iOS 27 SDK) · Swift 6 (`SWIFT_STRICT_CONCURRENCY: complete`) · SwiftUI · SwiftData (schema V5) · async/await + actors · XcodeGen (`project.yml`).
- **AI & Realtime:** Claude (`claude-sonnet-5-5` standard / `claude-haiku-5-5` fast) via Anthropic Messages API with structured outputs; Soniox `stt-rt-v5` over WebSocket for live speech translation.
- **Backend (`Backend/`):** AWS SAM Node.js >=22 ESM Lambda proxy + DynamoDB + Secrets Manager behind Apple App Attest and StoreKit 2 JWS verification. See [Backend/GEMINI.md](Backend/GEMINI.md).

---

## Collaborative Development (Antigravity + Claude Code)

This repository is developed collaboratively by **Claude Code** and **Antigravity**. Keep both agents' context clean and synchronized:

1. **`CLAUDE.md` is the shared living feature & decision log.** Because `CLAUDE.md` exceeds Antigravity's 24 KB per-file rule cap, it is NOT auto-inlined here. Before modifying an existing feature, read the relevant section of `CLAUDE.md` (especially `## Current Status` and `## Notes / trade-offs`) so you respect prior user rules and bug-fix context.
2. **Keep `GEMINI.md` lean (<20 KB).** Put feature-level changelog details in `CLAUDE.md`, not here. Update `GEMINI.md` (and `Backend/GEMINI.md` or `.agents/skills/*`) only when core architecture, invariants, build/test commands, or cross-layer contracts change.
3. **Finish the job.** Carry every task end-to-end: code, unit/UI tests, docs (`CLAUDE.md` under `## Current Status` + user-facing `CHANGELOG.md`), a green test run, and commit when appropriate. Leave open only what genuinely requires the user (a product decision, credentials/account, or physical device check) and state it plainly.
4. **Refactor as you go.** When touching awkward or duplicated code, reshape it cleanly within the architecture below instead of working around it, keeping tests green.

---

## Architecture — Clean Architecture (Compiler-Enforced)

Each layer is a separate Swift framework module defined in `project.yml`, enforcing inward-only dependencies:

```text
            ┌───────────────┐
            │     App       │  composition root · DI (AppContainer) · @main · AppConfig
            └──────┬────────┘
        ┌──────────┼───────────┬──────────────┐
        ▼          ▼           ▼              ▼
   Presentation   Data    DesignSystem     (Domain)
        │          │           │
        ├──► Domain ◄──────────┘   (Presentation→Domain, Data→Domain)
        └──► DesignSystem
```

- **`Domain/` (`Domain` module):** Entities, Ports, Prompts (`PromptTemplate`, `Templates.swift`, `PlainText.swift`), Scheduling (`FSRS`), UseCases. **Foundation ONLY** — zero UI, platform, persistence, or transport imports (enforced by `Tests/ForbiddenImportTests.swift`).
- **`Data/` (`Adapters` module):** Live adapters (`Adapters/`), SwiftData persistence (`Persistence/`), `Mocks/`, `Stubs/`. Compiled as **`Adapters`** (`import Adapters`) so it never shadows `Foundation.Data`. Static SPM dependencies (`AmplitudeSwift`, `Sentry`) link here ONLY.
- **`DesignSystem/` (`DesignSystem` module):** `Tokens.swift` (single source of truth), `Loc.swift`/`LocCatalog.swift` (`DSLoc`), reusable components. No `Domain` dependency.
- **`Presentation/` (`Presentation` module):** SwiftUI views + MVVM view models. Consumes **UseCases** only; zero engine/transport imports (enforced by `Tests/ForbiddenImportTests.swift`).
- **`App/` (`EnglishHelper` target):** Composition root (`AppContainer.swift`), `AppConfig.swift`, `EnglishHelperApp.swift`, `LiveTranslationActivityController.swift`, `BackgroundTimeKeeper.swift`. The ONLY target that knows concrete adapters; links `AmplitudeCoreFramework` (dynamic xcframework) directly so Xcode embeds it for device builds.
- **`Shared/` + Extensions:** `ShareExtension` compiles `ShareExtension` + `Shared`; `LockWidgets` compiles `LockWidgets` + `Shared/LiveTranslationActivity.swift` ONLY (not all of `Shared/`). Keep notification names in `Shared/LiveTranslationActivity.swift` synchronized with the app.

---

## Hard Technical Invariants

### Project & Build (`project.yml` / XcodeGen)
- `project.yml` is the single source of truth; `*.xcodeproj` is gitignored. Run `xcodegen generate` whenever adding, moving, or deleting source files or modifying `project.yml`.
- iPhone-only: `TARGETED_DEVICE_FAMILY: "1"` MUST stay set per target in `project.yml` (XcodeGen's default `"1,2"` overrides project-level settings).
- Never commit `Secrets.xcconfig`. Release builds intentionally strip `CLAUDE_API_KEY`, `SONIOX_API_KEY`, and `BACKEND_DEV_TOKEN` in `Config/Base.xcconfig`.

### Swift 6 & Xcode 27 / iOS 27 SDK
- `SWIFT_VERSION: "6.0"` with `SWIFT_STRICT_CONCURRENCY: complete` — keep new code warning-free and `Sendable`-clean.
- For views that receive a view model in `init`, assign the `@State` wrapped property directly (`self.model = model`) with NO default value on the declaration. **Never** write `_model = State(initialValue:)`.
- `PrivacyInfo.xcprivacy` is required in every bundle touching required-reason APIs (`App`, `ShareExtension`, `Data`, `DesignSystem`, `Presentation`). Update the relevant manifest whenever introducing a new required-reason API (e.g., UserDefaults, file timestamps, disk space).
- Qualify SDK name collisions explicitly: `Domain.Expression` (vs `Foundation.Expression`), `Domain.RecognizedText` / `NormalizedRect` (vs Vision).

### Persistence & In-Memory Deck Cache
- **SwiftData schema versions are immutable once used by any build.** Current version is **V5** (`Data/Persistence/PersistenceMigration.swift`). NEVER edit `AppSchemaV1`–`AppSchemaV5`; always append a new `AppSchemaVn` + `MigrationStage` and verify via `PersistenceMigrationTests`. Use the `swiftdata-migration` skill.
- `SwiftDataExpressionRepository` and `SwiftDataReviewCardRepository` cache the deck in memory after first read and update the cache after every successful save. Create strictly ONE instance per store (`AppContainer.bootLive`) and verify write consistency with `DeckCacheTests`.
- `ReviewLogModel` intentionally outlives deleted/merged cards (preserves daily stats and FSRS fitting history); calendar-day queries use closed midnight-to-midnight bounds (`logs(in:)`).
- Never capture "today" once (GST-18): day-scoped numbers keep the day they were counted for (`FlashcardsUseCase.calendarDay(of:)`; the interactor's calendar defaults to `Calendar.autoupdatingCurrent`, not the launch-time `.current`), and `RootView.onDayMayHaveChanged` (foreground, `NSCalendarDayChanged`, significant time change) → `StudyDashboardViewModel.refreshIfDayChanged()` recounts on a new day (an open session too; a finished one closes).

### LLM Prompts, Routing & Subscription Contract
- Every LLM capability is a `PromptTemplate` in `Domain/Prompts/Templates.swift` (system prompt + structured output JSON schema + typed decoder using `PlainText.clean`). Remember: `maxOutputTokens`, `prefersFastResponse`, and `modelTier` are protocol requirements (dynamic dispatch) — keep them on the protocol.
- **Free vs Pro is by scenario, not model:**
  - Free & unlimited: everything on-device (flashcards, lists, local search, exact duplicate merges, card files/exports) + translations (`UnderstandTemplate`, `PhotoBlocksTemplate`, `EnrichCardTemplate`, `StarterCardsTemplate`).
  - Free metered (1 req / 5 min shared): explanations, Say it, Fix cards, cards from photos.
  - Pro only: Online live translation (`canUseLiveTranslation`) and model-backed duplicates Check (`canCheckDuplicates`).
- **Backend sync contract:** Changing the opening sentence of any free template MUST be mirrored in `FREE_PROMPT_OPENINGS` in `Backend/src/validate.mjs` (pinned by `Tests/SubscriptionTierTests.swift`). `HealthCheckTemplate` must retain its exact shape (`isHealthCheck` in `validate.mjs`).
- If `AccessTier` gates change, keep `docs/marketing/landing` and `support/index.html` in sync.

### Design System, Navigation & Localization
- **Design System (`DesignSystem/Tokens.swift`):** Monochrome "Liquid Glass". Reference `Tokens.*` — never hardcode hex colors or arbitrary spacing. System colors (`Tokens.Signal.*`) are functional signals only. Route glass through `glassPanel` (handles Reduce Transparency).
- **No pop-up dialogs:** Always use `ConfirmSheet` (DesignSystem), NEVER `.confirmationDialog` (renders popover bubbles on iOS 26).
- **Scrolling & Tab Bar:** `VerticalScrollView` is page-level ONLY — never nest it inside a card. Root navigation uses standalone `GlassTabBar` (not system `TabView`) with mount-on-demand screens and `TabSwipeGesture`; keep `TabSwipe` tab order aligned with `RootView.tabItems`.
- **Six-Language Localization:** Every user-facing string must support `ru`, `en`, `fr`, `es`, `de`, `it`. Use `Loc.t(ru, en)` (or `DSLoc.t(ru, en)` in `DesignSystem`) and add `fr`, `es`, `de`, `it` entries keyed by the exact English string in `DesignSystem/LocCatalog.swift` (use the 6-argument overload for interpolated strings).

### Simulator vs Physical Device Limitations
- Live mic/STT (`NativeSpeechRecognizer`), live WebSocket audio (`SonioxLiveTranslator`), camera capture, App Attest, background `LiveActivity` / `BackgroundTimeHolding`, and iOS `SecureControlService` paste behavior cannot be fully verified on the Simulator. State clearly what requires on-device verification.

---

## Quick Build & Test Commands

```sh
# Regenerate Xcode project after file/project.yml changes
xcodegen generate

# Fast unit tests (default verification loop)
xcodebuild test -scheme EnglishHelper \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0'

# Slow XCUI suite (stubbed real app)
xcodebuild test -scheme EnglishHelperUITests \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0'

# Backend tests (no AWS credentials needed)
cd Backend && npm test
```

App Store screenshots: `tools/appstore/make.sh` (real Claude answers — needs `CLAUDE_API_KEY` and the
network) → `docs/marketing/appstore/screenshots-6.9` / `-6.3`; captions in `tools/appstore/captions.tsv`,
`make.sh frame` re-frames without reshooting.

## Workspace Skills (`.agents/skills/`)

Activate these skills for structured project procedures:
- `ios-build-and-test` — XcodeGen, unit tests, single-suite runs, XCUI launch arguments, and backend tests.
- `add-llm-feature` — End-to-end checklist for adding/changing a `PromptTemplate`, use case, backend validation, tier tests, and 6-language UI.
- `swiftdata-migration` — Safe SwiftData schema versioning (`AppSchemaV5` → next), migration testing, and deck-cache checks.
- `release-and-collab-sync` — Collaborative handoff (`CLAUDE.md` + `CHANGELOG.md`), localization/privacy audit, and release version checks.
