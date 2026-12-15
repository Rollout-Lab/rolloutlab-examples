# Rollout Lab example: Swift

The [example app](../SPEC.md) with the Rollout Lab Swift SDK (Swift package `RolloutLab`, coming soon). The same SDK
works in iOS, iPadOS, macOS, tvOS and watchOS apps and in server-side Swift. Needs Swift 5.9 or later, on macOS or
Linux.

```sh
swift run Demo                                  # offline, with the demo flags
ROLLOUTLAB_SERVER_KEY=rl_srv_… swift run Demo   # live, against your project
```

To watch it change live without an account, run it against the shared demo, then sign in to
[demo.rolloutlab.dev](https://demo.rolloutlab.dev) as `swift@rolloutlab.dev` with code `111111` and change a flag in
Development:

```sh
ROLLOUTLAB_URL=https://demo.rolloutlab.dev ROLLOUTLAB_SERVER_KEY=rl_srv_demo_swift_development swift run Demo
```

The demo is shared by everyone and resets every hour. See [Try it live on the demo](../README.md#try-it-live-on-the-demo).

To set up a project with the demo flags, run `node ../shared/seed.mjs demo` from this folder. See the
[main README](../README.md#run-it-against-your-own-project).

## The code

Everything is in [`Sources/Demo/main.swift`](Sources/Demo/main.swift). The parts you'd use in your own app:

```swift
import RolloutLab

let flags = RolloutLabClient(sdkKey: ProcessInfo.processInfo.environment["ROLLOUTLAB_SERVER_KEY"]!)
await flags.ready()

let user: EvalContext = ["key": "user-ben", "plan": "pro", "country": "DE", "appVersion": "2.5.1"]
flags.isEnabled("beta.dashboard", context: user)                            // true
flags.string("checkout.layout", default: "classic", context: user)          // "one-page"
flags.detail("checkout.layout", default: "classic", context: user).reason   // RULE_MATCH paid-plans
flags.track("checkout.completed", value: 49, context: user)                 // for experiments

await flags.close()
```

This example uses a server key, which evaluates flags in your process. An iOS or macOS app uses a client key instead,
so your rules stay on the server. See the [Swift docs](https://rolloutlab.dev/docs/swift/).

## Agent files

`npx rolloutlab init --project demo` wrote these, and you can commit the same files in your own repo. None of them hold
a secret.

| File | For |
|---|---|
| `AGENTS.md` | How this repo uses flags. Read by every agent below. |
| `.rolloutlab.json` | The project and environment the CLI and MCP server use. |
| `.mcp.json` | Claude Code |
| `.cursor/mcp.json` | Cursor |
| `.codex/config.toml` | Codex |
| `.grok/config.toml` | Grok Build |

Prompts to try are in the [main README](../README.md#use-it-with-a-coding-agent).
