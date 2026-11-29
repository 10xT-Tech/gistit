# Gist It Backend (`Backend/`)

AWS SAM Lambda proxy (Node.js >=22, ESM `.mjs`) that keeps Anthropic and Soniox API keys off user devices. Authenticates genuine iOS builds via Apple App Attest + HMAC session tokens (`1h`), verifies StoreKit 2 JWS transactions for subscription tiers, relays streaming Claude requests (`POST /v1/messages`), and mints single-use 60s Soniox temporary keys (`POST /v1/soniox/temporary-key`).

## Module Map

- `src/index.mjs` — Lambda handler, routing, Claude streaming relay, Soniox temp-key minting, DEBUG dev-token sessions.
- `src/appattest.mjs` — Apple App Attest attestation & assertion verification (`apple-app-attestation-root-ca.pem`).
- `src/cbor.mjs` — Minimal CBOR decoder for App Attest payloads.
- `src/storekit.mjs` — StoreKit 2 JWS verification (x5c → `apple-root-ca-g3.pem`, ES256, bundle ID, product ID, expiry/revocation).
- `src/token.mjs` — HMAC session token signing/verification carrying server-decided tier (`free` / `pro` / `beta`).
- `src/validate.mjs` — Strict Claude Messages API payload validation, `isHealthCheck`, and `FREE_PROMPT_OPENINGS`.
- `src/store.mjs` — DynamoDB access (challenges, attested keys + counters, per-device & per-subscription rate limits).
- `template.yaml` / `samconfig.toml` — SAM infrastructure definition (Lambda Function URL with response streaming, DynamoDB, Secrets Manager).
- `scripts/set-secrets.sh` — Interactive secret setter (never commit keys or tokens).

## Cross-Repo Contracts (iOS ↔ Backend)

1. **`FREE_PROMPT_OPENINGS` in `src/validate.mjs`** MUST stay identical to the opening sentences of the free templates in `Domain/Prompts/Templates.swift` and the pinned list in `Tests/SubscriptionTierTests.swift`:
   - `UnderstandTemplate`
   - `PhotoBlocksTemplate`
   - `EnrichCardTemplate`
   - `StarterCardsTemplate`
2. **`isHealthCheck` in `src/validate.mjs`** MUST match `HealthCheckTemplate` (`system === 'Reply with {"ok": true}.'`, `max_tokens <= 1024`, single text block `'ping'`).
3. **`AllowedModels` (`template.yaml`)** allows only `claude-sonnet-5-5` and `claude-haiku-5-5`. Update both `template.yaml`, `AppConfig.swift`, and `Config/Base.xcconfig` when changing default models.
4. **Payload shape (`validateMessagesRequest`)**: strictly single user turn, allowed top-level fields only, at most 1 base64 image block, `output_config.format.type === 'json_schema'`.
5. **Product ID (`ProProductIds` in `template.yaml`)** MUST match `AppConfig.subscriptionProductID` (`tech.10xt.englishhelper.pro.monthly`).
6. **Error contract:** Plan refusal returns HTTP `402` (`subscription_required` + `retry_after`); daily cap returns HTTP `429` (`daily_limit` + `retry-after`). Do not alter these error types without updating `Data/Adapters/ClaudeLLMClient.swift` and `SonioxClient.swift`.

## Testing & Verification

Run from `Backend/` (all tests mock DynamoDB, Secrets Manager, and upstream APIs; App Attest tests generate ephemeral cert chains with `openssl`; nothing touches AWS):

```sh
cd Backend && npm test
```

If adding dependencies, keep Lambda cold-start overhead minimal (the runtime relies primarily on Node built-ins and AWS SDK v3). Never commit `.aws-sam/` build artifacts or real secrets.
