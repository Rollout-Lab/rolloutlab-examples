# Rollout Lab example: Python

The [example app](../SPEC.md) with [`rolloutlab`](https://rolloutlab.dev/docs/python/), the Python SDK for Django,
FastAPI, Flask, workers and scripts. Needs Python 3.9 or later.

```sh
pip install -r requirements.txt
python main.py                                   # offline, with the demo flags
ROLLOUTLAB_SERVER_KEY=rl_srv_… python main.py    # live, against your project
```

To watch it change live without an account, run it against the shared demo, then sign in to
[demo.rolloutlab.dev](https://demo.rolloutlab.dev) as `python@rolloutlab.dev` with code `111111` and change a flag in
Development:

```sh
ROLLOUTLAB_URL=https://demo.rolloutlab.dev ROLLOUTLAB_SERVER_KEY=rl_srv_demo_python_development python main.py
```

The demo is shared by everyone and resets every hour. See [Try it live on the demo](../README.md#try-it-live-on-the-demo).

To set up a project with the demo flags, run `node ../shared/seed.mjs demo` from this folder. See the
[main README](../README.md#run-it-against-your-own-project).

## The code

Everything is in [`main.py`](main.py). The parts you'd use in your own app:

```python
import os
from rolloutlab import RolloutlabClient

flags = RolloutlabClient(os.environ["ROLLOUTLAB_SERVER_KEY"])
flags.ready()

user = {"key": "user-ben", "plan": "pro", "country": "DE", "appVersion": "2.5.1"}
flags.is_enabled("beta.dashboard", user)                         # True
flags.string_variation("checkout.layout", "classic", user)       # "one-page"
flags.detail("checkout.layout", "classic", user).reason.rule_id  # "paid-plans"
flags.track("checkout.completed", 49, user)                      # for experiments

flags.close()  # sends queued events (also happens at exit)
```

A server key evaluates flags in your process, with no network call per flag. Keep it out of code that users can
inspect. asyncio apps such as FastAPI use `AsyncRolloutlabClient` instead. See the
[Python SDK docs](https://rolloutlab.dev/docs/python/).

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
