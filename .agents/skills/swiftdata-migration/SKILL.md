---
name: swiftdata-migration
description: >-
  Safely evolve the SwiftData persistence schema in EnglishHelper (Gist It).
  Use whenever adding a new @Model, adding/renaming/removing stored properties
  on SwiftData models, or changing repository caching in Data/Persistence/.
---

# Safe SwiftData Schema Migration

## Critical Rule

**NEVER modify the model list or stored properties of an already-shipped `AppSchemaVn`.**
Any store whose on-disk schema fails to match a `VersionedSchema` in `AppMigrationPlan` fails to open (`unknownDataStoreSchema`), forcing the app onto the in-memory fallback ("Saved data is unavailable") and hiding all saved user phrases and flashcards.

Current schema version: **V5** (`Data/Persistence/PersistenceMigration.swift`).

## Steps

### 1. Inspect Current Persistence Layer

Read:
- `Data/Persistence/PersistenceModels.swift`
- `Data/Persistence/PersistenceMigration.swift`
- `Data/Persistence/SwiftDataRepositories.swift`
- `Tests/PersistenceMigrationTests.swift`

### 2. Append the Next Schema Version

- Keep `AppSchemaV1` through `AppSchemaV5` completely unchanged.
- Add `AppSchemaV6` (or the next sequential `Schema.Version(N, 0, 0)`) in `Data/Persistence/PersistenceMigration.swift`.
  - For additive changes (new `@Model` or optional/defaulted property), add a `.lightweight(fromVersion: AppSchemaV5.self, toVersion: AppSchemaV6.self)` stage in `AppMigrationPlan.stages`.
  - For destructive/transforming changes (renaming, splitting, non-optional without default), snapshot the old model class inside the previous schema enum and add a `.custom(...)` `MigrationStage`.
- Update `PersistenceSchema.current` to point to the new latest schema.

### 3. Preserve In-Memory Deck Cache & Footprint Reporting

- `SwiftDataExpressionRepository` and `SwiftDataReviewCardRepository` serve `all()` from an in-memory cache kept in sync after each successful SwiftData save. Ensure any new mutation updates the cache ONLY after `context.save()` succeeds.
- If the new model stores significant user data, check whether `Data/Persistence/StorageUsageReader.swift` should include it in Settings → "Disk and memory usage".
- Remember `ReviewLogModel` intentionally outlives deleted expressions/cards — do not cascade-delete review logs.

### 4. Update Tests & Verify

1. Add/update migration coverage in `Tests/PersistenceMigrationTests.swift` (it automatically checks `everySchemaVersionOpens` and `versionIdentifiersAreDistinctAndIncreasing`, plus add targeted assertions for migrated fields if custom).
2. Run migration and deck-cache tests (and full unit suite):
   ```sh
   xcodegen generate
   xcodebuild test -scheme EnglishHelper \
     -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0' \
     -only-testing:EnglishHelperTests/PersistenceMigrationTests \
     -only-testing:EnglishHelperTests/DeckCacheTests
   ```
3. Run the full `EnglishHelper` unit test scheme before committing.
