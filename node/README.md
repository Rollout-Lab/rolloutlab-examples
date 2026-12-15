# Rollout Lab example: Node.js

The [example app](../SPEC.md) with [`@rolloutlab/js`](https://rolloutlab.dev/docs/sdk/), the SDK for JavaScript and
TypeScript in Node, browsers, Deno, Bun and edge runtimes. Needs Node 20 or later.

```sh
npm install
npm start                                   # offline, with the demo flags
ROLLOUTLAB_SERVER_KEY=rl_srv_… npm start    # live, against your project
```

To watch it change live without an account, run it against the shared demo, then sign in to
[demo.rolloutlab.dev](https://demo.rolloutlab.dev) as `node@rolloutlab.dev` with code `111111` and change a flag in
Development:

```sh
ROLLOUTLAB_URL=https://demo.rolloutlab.dev ROLLOUTLAB_SERVER_KEY=rl_srv_demo_node_development npm start
```

The demo is shared by everyone and resets every hour. See [Try it live on the demo](../README.md#try-it-live-on-the-demo).

To set up a project with the demo flags, run `node ../shared/seed.mjs demo` from this folder. See the
[main README](../README.md#run-it-against-your-own-project).

## The code

Everything is in [`index.js`](index.js). The parts you'd use in your own app:

```js
import { createClient } from "@rolloutlab/js";

const flags = createClient({ sdkKey: process.env.ROLLOUTLAB_SERVER_KEY });
await flags.ready();

const user = { key: "user-ben", plan: "pro", country: "DE", appVersion: "2.5.1" };
flags.isEnabled("beta.dashboard", user);                 // true
flags.string("checkout.layout", "classic", user);        // "one-page"
flags.detail("checkout.layout", "classic", user).reason; // { kind: "RULE_MATCH", ruleId: "paid-plans" }
flags.track("checkout.completed", 49, user);             // for experiments

await flags.close();
```

A server key evaluates flags in your process, with no network call per flag. Keep it out of browser code; browsers use
a client key. See the [JavaScript SDK docs](https://rolloutlab.dev/docs/sdk/).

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
