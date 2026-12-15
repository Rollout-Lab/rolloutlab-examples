# Rollout Lab examples

The same small app, built with each [Rollout Lab](https://rolloutlab.dev) SDK. Pick your language, run it in a few
seconds without an account, then point it at your own project and change flags while you watch.

Each example shows:

- **Flags:** an on/off flag, a kill switch, a multivariate flag, a percentage rollout and targeting rules.
- **Why:** the reason each user got their value.
- **Experiments:** tracking a conversion event.
- **Agents:** the files `npx rolloutlab init` adds to a repo (`AGENTS.md` and the MCP config for Claude Code, Cursor,
  Codex and Grok Build), and prompts to try with your coding agent.

| Language | Folder | SDK | Status |
|---|---|---|---|
| JavaScript / Node.js | [`node`](node) | `@rolloutlab/js` | Ready |
| Dart | [`dart`](dart) | `rolloutlab` | Ready (package coming soon to pub.dev) |
| Go | [`go`](go) | `rolloutlab.dev/go` | Ready (module coming soon) |
| Ruby | [`ruby`](ruby) | `rolloutlab` gem | Ready (gem coming soon to RubyGems) |
| Python | [`python`](python) | `rolloutlab` | Ready (package coming soon to PyPI) |
| Swift | [`swift`](swift) | `RolloutLab` | Ready (package coming soon) |
| C#/.NET | [`csharp`](csharp) | `RolloutLab` | Ready (package coming soon to NuGet) |
| Java / Kotlin (JVM) | [`java`](java) | `dev.rolloutlab:rolloutlab-java` | Ready (package coming soon to Maven Central) |
| Kotlin (Android SDK) | [`android`](android) | `dev.rolloutlab:rolloutlab-android` | Ready (package coming soon to Maven Central) |
| Rust | [`rust`](rust) | `rolloutlab` | Ready (crate coming soon to crates.io) |
| PHP | [`php`](php) | `rolloutlab/rolloutlab` | Ready (package coming soon to Packagist) |

See the [roadmap](https://rolloutlab.dev/roadmap) for SDK progress.

## Try it

```sh
cd node
npm install
npm start
```

You'll see what each flag serves to six demo users, and why:

```text
user-ben  plan=pro  country=DE  appVersion=2.5.1  email=ben@example.com
  banner.holiday      true      FALLTHROUGH
  maintenance.mode    false     OFF
  search.new-ranking  true      FALLTHROUGH rollout
  checkout.layout     one-page  RULE_MATCH paid-plans
  beta.dashboard      true      RULE_MATCH eu-beta
```

The full output is in [`shared/expected-output.txt`](shared/expected-output.txt). Every language prints exactly the
same thing, because every SDK buckets and evaluates the same way.

## Try it live on the demo

[demo.rolloutlab.dev](https://demo.rolloutlab.dev) is a shared Rollout Lab dashboard with a demo account for each
language. No sign-up needed.

1. Run the example against the demo. For Node:

   ```sh
   cd node
   ROLLOUTLAB_URL=https://demo.rolloutlab.dev ROLLOUTLAB_SERVER_KEY=rl_srv_demo_node_development npm start
   ```

2. Open [demo.rolloutlab.dev](https://demo.rolloutlab.dev) and sign in as your language's account, such as
   `node@rolloutlab.dev` or `dart@rolloutlab.dev`. The sign-in code is always `111111`.
3. Change a flag in the Development environment: turn `banner.holiday` off, or roll `search.new-ranking` out to 100%.
4. Run the example again and watch the values change.

| Language | Demo account | Server key (Development) |
|---|---|---|
| Node.js | `node@rolloutlab.dev` | `rl_srv_demo_node_development` |
| Dart | `dart@rolloutlab.dev` | `rl_srv_demo_dart_development` |
| Go | `go@rolloutlab.dev` | `rl_srv_demo_go_development` |
| Ruby | `ruby@rolloutlab.dev` | `rl_srv_demo_ruby_development` |
| Python | `python@rolloutlab.dev` | `rl_srv_demo_python_development` |
| Swift | `swift@rolloutlab.dev` | `rl_srv_demo_swift_development` |
| C#/.NET | `csharp@rolloutlab.dev` | `rl_srv_demo_csharp_development` |
| Java | `java@rolloutlab.dev` | `rl_srv_demo_java_development` |
| Kotlin (Android SDK) | `kotlin@rolloutlab.dev` | `rl_srv_demo_kotlin_development` |
| Rust | `rust@rolloutlab.dev` | `rl_srv_demo_rust_development` |
| PHP | `php@rolloutlab.dev` | `rl_srv_demo_php_development` |

The demo is shared: everyone who signs in to an account sees and changes the same flags, so you may see other people's
changes. Everything resets to the starting flags every hour. Don't put anything private in it. For your own private
flags, run it against your own project instead.

## Run it against your own project

```sh
npx rolloutlab login             # once per machine
node shared/seed.mjs demo        # creates project "demo" with the demo flags, prints a server key
cd node
ROLLOUTLAB_SERVER_KEY=rl_srv_… npm start
```

Now change a flag in the [dashboard](https://app.rolloutlab.dev) or with the CLI and run the app again:

```sh
npx rolloutlab flags rollout search.new-ranking 100 --project demo
npx rolloutlab flags off banner.holiday --project demo
```

`checkout.layout` is a multivariate flag, which needs the Pro plan. On the free plan, the seed script skips it and the
app serves its fallback.

## Use it with a coding agent

Each example folder is already set up for agents, the same way `npx rolloutlab init --project demo` sets up your own
repo. Open the folder in Claude Code, Cursor, Codex or Grok Build and try:

- *"Roll search.new-ranking out to 50% in development, run the app and tell me which users got it."*
- *"Why does user-chen not get the beta dashboard? Use explain_flag."*
- *"Add a pricing.annual-first flag, wire it into the app for user-ben and turn it on in development."*

See [Connect agents](https://rolloutlab.dev/docs/agents/) for how the MCP server, tokens and production guardrails work.

## How this repo is organized

| Path | What |
|---|---|
| `shared/flags.json` | The demo flags, in the format the SDK downloads. |
| `shared/users.json` | The demo users. |
| `shared/expected-output.txt` | What every example prints offline. CI checks this. |
| `shared/seed.mjs` | Creates the demo flags in your project. |
| `SPEC.md` | What every example does, for adding a language. |

## License

MIT
