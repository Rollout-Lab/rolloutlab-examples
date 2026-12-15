# Rollout Lab example: Ruby

The [example app](../SPEC.md) with the Rollout Lab Ruby SDK (gem `rolloutlab`, coming soon to RubyGems). The same
SDK works in Rails, Sinatra, Sidekiq and plain Ruby. Needs Ruby 3.1 or later.

```sh
bundle install
bundle exec ruby demo.rb                                  # offline, with the demo flags
ROLLOUTLAB_SERVER_KEY=rl_srv_… bundle exec ruby demo.rb   # live, against your project
```

To watch it change live without an account, run it against the shared demo, then sign in to
[demo.rolloutlab.dev](https://demo.rolloutlab.dev) as `ruby@rolloutlab.dev` with code `111111` and change a flag in
Development:

```sh
ROLLOUTLAB_URL=https://demo.rolloutlab.dev ROLLOUTLAB_SERVER_KEY=rl_srv_demo_ruby_development bundle exec ruby demo.rb
```

The demo is shared by everyone and resets every hour. See [Try it live on the demo](../README.md#try-it-live-on-the-demo).

To set up a project with the demo flags, run `node ../shared/seed.mjs demo` from this folder. See the
[main README](../README.md#run-it-against-your-own-project).

## The code

Everything is in [`demo.rb`](demo.rb). The parts you'd use in your own app:

```ruby
require "rolloutlab"

flags = Rolloutlab::Client.new(sdk_key: ENV.fetch("ROLLOUTLAB_SERVER_KEY"))
flags.ready(timeout: 5)

user = { key: "user-ben", plan: "pro", country: "DE", appVersion: "2.5.1" }
flags.enabled?("beta.dashboard", context: user)                   # true
flags.string("checkout.layout", "classic", context: user)         # "one-page"
flags.detail("checkout.layout", "classic", context: user).reason  # RULE_MATCH paid-plans
flags.track("checkout.completed", 49, context: user)              # for experiments

flags.close
```

In Rails, configure one shared client in `config/initializers/rolloutlab.rb` instead. See the
[Ruby docs](https://rolloutlab.dev/docs/ruby/).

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
