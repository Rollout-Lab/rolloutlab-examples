# Example app spec

Every example in this repo is the same small command-line app, written with one Rollout Lab SDK. Following one spec
means you can compare languages side by side, and it lets CI check that every SDK gives the same answers.

## Demo flags

`shared/flags.json` holds five flags, in the same format the SDK downloads from the API. Each one shows a different
part of how flags work:

| Flag | Kind | Shows |
|---|---|---|
| `banner.holiday` | on/off | A flag that is on for everyone. |
| `maintenance.mode` | on/off | A kill switch that is turned off, so everyone gets the off value. |
| `search.new-ranking` | on/off | A percentage rollout: 30% of users get `true`, picked by a stable hash of the user key. |
| `checkout.layout` | string | A multivariate flag. Pro and Team plans get `one-page` (a targeting rule), `user-qa` gets `express` (an individual target) and everyone else gets `classic`. |
| `beta.dashboard` | on/off | Two targeting rules: staff by email domain, and users in Germany or the Netherlands on app version 2.5.0 or later (a semver check). |

## Demo users

`shared/users.json` holds six users with a `key`, `plan`, `country`, `appVersion` and `email`. These are the
evaluation contexts.

## What the app does

1. Create a client with a **server key** (local evaluation).
   - If `ROLLOUTLAB_SERVER_KEY` is set and not empty, use it, and use `ROLLOUTLAB_URL` as the API URL when it's set.
   - Otherwise run offline: give the SDK an HTTP client that answers `GET /sdk/v1/flags` with `shared/flags.json`
     and any other request with HTTP 202. Turn polling off.
2. Wait until the client is ready.
3. Print `Rollout Lab example app (offline demo flags)`, or `(live)` when using a real key.
4. For each user: print a blank line, then
   `<key>  plan=<plan>  country=<country>  appVersion=<appVersion>  email=<email>`, then one line per flag, in the order
   of the table above: two spaces, the flag key padded to 20 characters, the value padded to 10, then the reason.
   - The fallback is `"classic"` for `checkout.layout` and `false` for the others.
   - The reason is the reason kind, then the rule ID if there is one, then `rollout` if the value came from a percentage
     rollout, separated by single spaces: `RULE_MATCH paid-plans`, `FALLTHROUGH rollout`, `TARGET_MATCH`, `OFF`.
5. Show how an app uses the values, for `user-ben`: print a blank line, `As user-ben:`, then
   - `  Down for maintenance` if `maintenance.mode` is on,
   - `  Show the holiday banner` if `banner.holiday` is on,
   - `  Search ranking: new` or `current`,
   - `  Checkout: <layout>`,
   - `  Dashboard: beta` or `current`.
6. Track the conversion `checkout.completed` with value 49 for `user-ben`, and print `  Tracked checkout.completed (49)`.
7. Close the client so queued events are sent.

Offline, the output must match `shared/expected-output.txt` byte for byte. Live, against a project set up with
`shared/seed.mjs`, it must match too, apart from the first line.

## Agent setup

Each example folder also has the files `npx rolloutlab init --project demo` writes: `.rolloutlab.json`, `AGENTS.md` and
the MCP config for Claude Code (`.mcp.json`), Cursor (`.cursor/mcp.json`), Codex (`.codex/config.toml`) and Grok Build
(`.grok/config.toml`). Its README ends with prompts to try with a coding agent.

## The demo account

Every language has an account on the shared demo at `https://demo.rolloutlab.dev`: `<language>@rolloutlab.dev`
(sign-in code `111111`), with these flags in a project named `demo` and the server key
`rl_srv_demo_<language>_development`. Accounts exist for node, dart, python, csharp, go, java, kotlin, swift, ruby, php
and rust.

## Adding a language

1. Make a folder named after the language with the app, a README and the agent files above.
2. Use the published package, the way a customer would.
3. Add it to the CI workflow, to the table in `README.md` and to the demo table under "Try it live on the demo".
