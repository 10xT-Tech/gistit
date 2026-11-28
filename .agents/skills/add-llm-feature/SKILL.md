---
name: add-llm-feature
description: >-
  Add or modify an LLM prompt template, Domain use case, model routing, and
  backend validation contract in EnglishHelper (Gist It). Use when creating a
  new AI-powered feature or editing an existing PromptTemplate system prompt,
  schema, or tier classification.
---

# Add or Modify an LLM Feature

In EnglishHelper, adding an LLM capability means adding a `PromptTemplate` in `Domain` — the `ClaudeLLMClient` adapter should not need feature-specific changes.

## Steps

### 1. Define or Update the `PromptTemplate` in `Domain`

Edit `Domain/Prompts/Templates.swift` (check `Domain/Prompts/PromptTemplate.swift` for protocol requirements):
- Implement `id`, `systemPrompt`, `outputJSONSchema`, `userMessage(for:)`, and `decode(_:)`.
- Keep `Domain` **Foundation-only** (no UI/transport imports).
- Use `PlainText.clean` inside `decode(_:)` for any user-visible card/phrase text fields so markdown and emoji never leak into UI.
- Set `maxOutputTokens`, `prefersFastResponse`, and `modelTier` (`.standard` vs `.fast`) explicitly if non-default. Note these are protocol requirements (dynamic dispatch).
- For multimodal templates, implement `image(for:)` returning at most **one** image (`Backend/src/validate.mjs` enforces `images <= 1`).
- Keep `HealthCheckTemplate` untouched unless coordinating with `isHealthCheck` in `Backend/src/validate.mjs`.

### 2. Wire the Use Case & Composition Root

- Add or update the use case protocol and interactor in `Domain/UseCases/`.
- For multi-request batch runs, reuse `Domain/UseCases/RunRequest.swift` (`RunFailure` + `RunRequest.send`) so offline/limit/service-outage/rejected-request behavior stays consistent across the app.
- Wire the interactor in `App/AppContainer.swift` (and update `Data/Mocks/MockLLMClient.swift` / `Data/Stubs/Stubs.swift` if template IDs are switched on).
- Inject only the use case protocol into `Presentation`.

### 3. Synchronize Subscription Tier & Backend Contract

Check whether the feature is **free** or **metered/Pro** (user rule: on-device = free; plain translations / card enrichment / starter cards = free; explanations / generation / bulk fixes = metered on free plan; Online & duplicates model check = Pro):
- If the template is **free**, add its exact opening sentence to BOTH:
  1. `FREE_PROMPT_OPENINGS` in `Backend/src/validate.mjs`
  2. `freeOpenings` + test assertion in `Tests/SubscriptionTierTests.swift`
- If changing the opening sentence of an existing free template (`UnderstandTemplate`, `PhotoBlocksTemplate`, `EnrichCardTemplate`, `StarterCardsTemplate`), update both files in the same change.
- Verify `maxOutputTokens` does not exceed `maxTokensCap` (`MAX_TOKENS_CAP`, default `16384`) in `Backend/src/index.mjs`.
- If `AccessTier` gates change, update `docs/marketing/landing` and `support/index.html` as well.

### 4. Localize Any New UI Strings (6 Languages)

- Use `Loc.t(ru, en)` (or `DSLoc.t(ru, en)` in `DesignSystem`).
- Add matching `fr`, `es`, `de`, `it` entries in `DesignSystem/LocCatalog.swift` keyed by the exact English string (or use the 6-argument overload for interpolated strings).

### 5. Verify

1. Run `xcodegen generate` if any Swift files were added/moved.
2. Add or update unit tests in `Tests/` (`UseCaseContractTests`, `SubscriptionTierTests`, `ModelRoutingTests`, `ForbiddenImportTests`, `DIBootTests`, and feature VM/interactor tests).
3. Run iOS unit tests and Backend tests:
   ```sh
   xcodebuild test -scheme EnglishHelper -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0'
   cd Backend && npm test
   ```
