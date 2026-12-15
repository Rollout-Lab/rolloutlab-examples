# Rollout Lab example: Go

The [example app](../SPEC.md) with the Rollout Lab Go SDK (module `rolloutlab.dev/go`,
coming soon). Needs Go 1.21 or later.

```sh
go run .                                  # offline, with the demo flags
ROLLOUTLAB_SERVER_KEY=rl_srv_… go run .   # live, against your project
```

To watch it change live without an account, run it against the shared demo, then sign in to
[demo.rolloutlab.dev](https://demo.rolloutlab.dev) as `go@rolloutlab.dev` with code `111111` and change a flag in
Development:

```sh
ROLLOUTLAB_URL=https://demo.rolloutlab.dev ROLLOUTLAB_SERVER_KEY=rl_srv_demo_go_development go run .
```

The demo is shared by everyone and resets every hour. See [Try it live on the demo](../README.md#try-it-live-on-the-demo).

To set up a project with the demo flags, run `node ../shared/seed.mjs demo` from this folder. See the
[main README](../README.md#run-it-against-your-own-project).

## The code

Everything is in [`main.go`](main.go). The parts you'd use in your own app:

```go
import rolloutlab "rolloutlab.dev/go"

flags, err := rolloutlab.New(ctx, rolloutlab.Options{SDKKey: os.Getenv("ROLLOUTLAB_SERVER_KEY")})
if err != nil {
	log.Fatal(err)
}
defer flags.Close() // sends queued events
_ = flags.Ready(ctx)

user := rolloutlab.EvalContext{"key": "user-ben", "plan": "pro", "country": "DE", "appVersion": "2.5.1"}
flags.IsEnabled("beta.dashboard", user)                       // true
flags.String("checkout.layout", "classic", user)              // "one-page"
flags.Detail("checkout.layout", "classic", user).Reason       // RULE_MATCH paid-plans
flags.TrackValue("checkout.completed", 49, user)              // for experiments
```

Create one client when your server starts and share it between goroutines. See the
[Go docs](https://rolloutlab.dev/docs/go/) for HTTP middleware and typed JSON flags.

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
