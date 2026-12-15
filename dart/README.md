# Rollout Lab example: Dart

The [example app](../SPEC.md) with the Rollout Lab Dart SDK (package `rolloutlab`, coming soon to pub.dev). The same
SDK works in Dart servers and Flutter apps. Needs Dart 3.4 or later.

```sh
dart pub get
dart run bin/demo.dart                                  # offline, with the demo flags
ROLLOUTLAB_SERVER_KEY=rl_srv_… dart run bin/demo.dart   # live, against your project
```

To watch it change live without an account, run it against the shared demo, then sign in to
[demo.rolloutlab.dev](https://demo.rolloutlab.dev) as `dart@rolloutlab.dev` with code `111111` and change a flag in
Development:

```sh
ROLLOUTLAB_URL=https://demo.rolloutlab.dev ROLLOUTLAB_SERVER_KEY=rl_srv_demo_dart_development dart run bin/demo.dart
```

The demo is shared by everyone and resets every hour. See [Try it live on the demo](../README.md#try-it-live-on-the-demo).

To set up a project with the demo flags, run `node ../shared/seed.mjs demo` from this folder. See the
[main README](../README.md#run-it-against-your-own-project).

## The code

Everything is in [`bin/demo.dart`](bin/demo.dart). The parts you'd use in your own app:

```dart
import 'package:rolloutlab/rolloutlab.dart';

final flags = RolloutlabClient(sdkKey: Platform.environment['ROLLOUTLAB_SERVER_KEY']!);
await flags.ready();

final user = {'key': 'user-ben', 'plan': 'pro', 'country': 'DE', 'appVersion': '2.5.1'};
flags.isEnabled('beta.dashboard', context: user);                     // true
flags.stringVariation('checkout.layout', 'classic', context: user);   // 'one-page'
flags.detail('checkout.layout', 'classic', context: user).reason;     // RULE_MATCH paid-plans
flags.track('checkout.completed', value: 49, context: user);          // for experiments

await flags.close();
```

This example uses a server key, which evaluates flags in your process. A Flutter app uses a client key instead, so
your rules stay on the server. See the [Flutter docs](https://rolloutlab.dev/docs/flutter/).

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
