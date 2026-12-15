# Rollout Lab example: C#/.NET

The [example app](../SPEC.md) with the Rollout Lab .NET SDK (package `RolloutLab`, coming soon to NuGet). The same SDK
works in ASP.NET Core, worker services, console apps, MAUI, WPF and Unity. Needs the .NET 8 SDK or later.

```sh
dotnet run                                   # offline, with the demo flags
ROLLOUTLAB_SERVER_KEY=rl_srv_… dotnet run    # live, against your project
```

To watch it change live without an account, run it against the shared demo, then sign in to
[demo.rolloutlab.dev](https://demo.rolloutlab.dev) as `csharp@rolloutlab.dev` with code `111111` and change a flag in
Development:

```sh
ROLLOUTLAB_URL=https://demo.rolloutlab.dev ROLLOUTLAB_SERVER_KEY=rl_srv_demo_csharp_development dotnet run
```

The demo is shared by everyone and resets every hour. See [Try it live on the demo](../README.md#try-it-live-on-the-demo).

To set up a project with the demo flags, run `node ../shared/seed.mjs demo` from this folder. See the
[main README](../README.md#run-it-against-your-own-project).

## The code

Everything is in [`Program.cs`](Program.cs). The parts you'd use in your own app:

```csharp
using RolloutLab;

await using var flags = new RolloutLabClient(Environment.GetEnvironmentVariable("ROLLOUTLAB_SERVER_KEY")!);
await flags.ReadyAsync();

var user = new EvalContext("user-ben") { ["plan"] = "pro", ["country"] = "DE", ["appVersion"] = "2.5.1" };
flags.IsEnabled("beta.dashboard", user);                   // true
flags.String("checkout.layout", "classic", user);          // "one-page"
flags.Detail("checkout.layout", "classic", user).Reason;   // RULE_MATCH paid-plans
flags.Track("checkout.completed", 49, user);               // for experiments
```

In ASP.NET Core, register the client once with `builder.Services.AddRolloutLab(...)` from the
`RolloutLab.Extensions.Hosting` package and inject `IRolloutLabClient`. See the
[.NET docs](https://rolloutlab.dev/docs/dotnet/).

This example uses a server key, which evaluates flags in your process. A MAUI, WPF or Unity app uses a client key
instead, so your rules stay on the server.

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
