---
name: ios-build-and-test
description: >-
  Build and test the EnglishHelper (Gist It) iOS app and AWS backend. Use when
  regenerating the Xcode project with xcodegen, running unit tests, running
  targeted Swift Testing suites, executing XCUI tests with stub launch
  arguments, or running Backend tests.
---

# iOS & Backend Build and Test

## Prerequisites

- The Xcode project (`EnglishHelper.xcodeproj`) is gitignored and generated from `project.yml`.
- Always specify `OS=27.0` (or a specific simulator UDID) because simulator names are ambiguous across Xcode 27 runtimes.
- Default verified simulator destination:
  `platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0`

## Steps

### 1. Regenerate the Xcode Project (when files or `project.yml` changed)

```sh
xcodegen generate
```

`project.yml` runs a `postGenCommand` to pin `LastUpgradeCheck = 2700;`. Never edit `.xcodeproj` manually.

### 2. Fast Unit Test Suite (Default Verification)

```sh
xcodebuild test -scheme EnglishHelper \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0'
```

To run a single test suite or test case during iteration:

```sh
xcodebuild test -scheme EnglishHelper \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0' \
  -only-testing:EnglishHelperTests/ForbiddenImportTests
```

Key architectural guard suites to keep green:
- `ForbiddenImportTests` — enforces Domain = Foundation-only and Presentation = no engine frameworks.
- `DIBootTests` — verifies `AppContainer` graph wiring.
- `SubscriptionTierTests` — pins free-tier prompt openings against `Backend/src/validate.mjs`.
- `PersistenceMigrationTests` — verifies SwiftData migration from V1–V5 + dev variants.
- `DeckCacheTests` — compares in-memory deck cache against fresh SwiftData reads.

### 3. Build Only (without running tests)

```sh
xcodebuild -scheme EnglishHelper \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0' build
```

### 4. XCUI Test Suite (Slow — Full App Launches on Stubs)

```sh
xcodebuild test -scheme EnglishHelperUITests \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0'
```

Run a single XCUI class when iterating on UI flows:

```sh
xcodebuild test -scheme EnglishHelperUITests \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0' \
  -only-testing:EnglishHelperUITests/FlashcardsUITests
```

Known DEBUG launch arguments wired in `AppContainer.swift` / `EnglishHelperApp.swift`:
- `-uiTestStubs` — deterministic stub adapters + in-memory repositories.
- `-uiTestFreePlan` — `StubSubscriptionManaging(.free)` to test paywall/free gates.
- `-uiTestLimitReached` — `LimitReachedLLMClient` for free-limit error sheets.
- `-uiTestCatchPhotos` — supplies two synthetic photos for Caught-from-photos UI tests.
- `-uiTestPasteControlUnavailable` — forces fallback app `EHButton` Paste slot.
- `-simulateAppStore` — previews free-plan UI in local Xcode builds.

### 5. Backend Unit & Route Tests

```sh
cd Backend && npm test
```

Runs `node --test "test/*.test.mjs"` completely offline (no AWS access required).

## Validation

Confirm zero compilation errors, zero Swift 6 concurrency warnings on touched files, and `** TEST SUCCEEDED **` (iOS) / `fail 0` (Backend). If a simulator is unavailable, check available iOS 27 devices with:

```sh
xcrun simctl list devices available | grep -i iPhone
```
