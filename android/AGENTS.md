# Agent instructions

This is the Rollout Lab example app for Kotlin (Android SDK). `./gradlew -q run` prints what every demo flag serves to each user in
`../shared/users.json`. The demo flags are in `../shared/flags.json`; `../SPEC.md` says what the app must do in every language.
If you change what the app prints, update `../shared/expected-output.txt` and every other example to match.

<!-- rolloutlab:start -->
## Feature flags (Rollout Lab)

This repo uses [Rollout Lab](https://rolloutlab.dev) for feature flags and experiments.
The `rolloutlab` MCP server is configured for coding agents; the `rolloutlab` CLI works too.

- Ship risky or user-facing changes behind a flag. Create it with the `create_flag` tool
  (or `npx rolloutlab flags create <key>`); it starts OFF everywhere.
- Flag keys: lowercase kebab-case, namespaced by area — `checkout.one-page`, `search.semantic`.
- Keep the old code path as the fallback. Read flags through the SDK, never hard-code values.
  SDKs: `@rolloutlab/js` (JavaScript/TypeScript), `rolloutlab` on pub.dev (Flutter/Dart),
  `rolloutlab.dev/go` (Go), `rolloutlab` gem (Ruby), `rolloutlab` on PyPI (Python),
  `RolloutLab` Swift package (iOS/macOS), `RolloutLab` on NuGet (C#/.NET),
  `dev.rolloutlab:rolloutlab-android` (Kotlin Android), `rolloutlab` on crates.io (Rust),
  `rolloutlab/rolloutlab` on Packagist (PHP).
  Java/Kotlin servers: `dev.rolloutlab:rolloutlab-java` (Spring Boot: `rolloutlab-spring-boot-starter`).
- Roll out: development 100% → int → production 1% → 10% → 50% → 100%. Always give a reason.
- Production is protected: agent changes there become change requests a human approves.
- When a flag has served one variation to everyone for two weeks, remove it from code, then archive it
  (`find_stale_flags` + `scan_code_references`).
<!-- rolloutlab:end -->
