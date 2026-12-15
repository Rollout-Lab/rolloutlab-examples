# Rollout Lab example: Rust

The [example app](../SPEC.md) with the Rollout Lab Rust SDK (crate `rolloutlab`, coming soon to crates.io). Needs
Rust 1.80 or later.

```sh
cargo run                                  # offline, with the demo flags
ROLLOUTLAB_SERVER_KEY=rl_srv_… cargo run   # live, against your project
```

To watch it change live without an account, run it against the shared demo, then sign in to
[demo.rolloutlab.dev](https://demo.rolloutlab.dev) as `rust@rolloutlab.dev` with code `111111` and change a flag in
Development:

```sh
ROLLOUTLAB_URL=https://demo.rolloutlab.dev ROLLOUTLAB_SERVER_KEY=rl_srv_demo_rust_development cargo run
```

The demo is shared by everyone and resets every hour. See [Try it live on the demo](../README.md#try-it-live-on-the-demo).

To set up a project with the demo flags, run `node ../shared/seed.mjs demo` from this folder. See the
[main README](../README.md#run-it-against-your-own-project).

## The code

Everything is in [`src/main.rs`](src/main.rs). The parts you'd use in your own app:

```rust
use rolloutlab::{Client, Context};

let flags = Client::builder(std::env::var("ROLLOUTLAB_SERVER_KEY")?).build()?;
flags.ready().await;

let user = Context::new("user-ben").with("plan", "pro").with("country", "DE").with("appVersion", "2.5.1");
flags.is_enabled("beta.dashboard", &user);                      // true
flags.string("checkout.layout", "classic", &user);              // "one-page"
flags.detail("checkout.layout", "classic", &user).reason;       // RULE_MATCH paid-plans
flags.track("checkout.completed", Some(49.0), &user);           // for experiments

flags.close().await;
```

The client is cheap to clone and safe to share across tasks, so create one at startup and put it in your Axum or
Actix state. See the [Rust docs](https://rolloutlab.dev/docs/rust/).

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
