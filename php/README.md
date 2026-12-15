# Rollout Lab example: PHP

The [example app](../SPEC.md) with the Rollout Lab PHP SDK (Composer package `rolloutlab/rolloutlab`, coming soon to
Packagist). The same SDK works in plain PHP, Laravel, Symfony and WordPress. Needs PHP 8.1 or later and Composer.

```sh
composer install
php demo.php                                    # offline, with the demo flags
ROLLOUTLAB_SERVER_KEY=rl_srv_… php demo.php     # live, against your project
```

To watch it change live without an account, run it against the shared demo, then sign in to
[demo.rolloutlab.dev](https://demo.rolloutlab.dev) as `php@rolloutlab.dev` with code `111111` and change a flag in
Development:

```sh
ROLLOUTLAB_URL=https://demo.rolloutlab.dev ROLLOUTLAB_SERVER_KEY=rl_srv_demo_php_development php demo.php
```

The demo is shared by everyone and resets every hour. See [Try it live on the demo](../README.md#try-it-live-on-the-demo).

To set up a project with the demo flags, run `node ../shared/seed.mjs demo` from this folder. See the
[main README](../README.md#run-it-against-your-own-project).

## The code

Everything is in [`demo.php`](demo.php). The parts you'd use in your own app:

```php
use RolloutLab\Client;

$flags = new Client(getenv('ROLLOUTLAB_SERVER_KEY'));

$user = ['key' => 'user-ben', 'plan' => 'pro', 'country' => 'DE', 'appVersion' => '2.5.1'];
$flags->isEnabled('beta.dashboard', $user);                        // true
$flags->string('checkout.layout', 'classic', $user);               // 'one-page'
(string) $flags->detail('checkout.layout', 'classic', $user)->reason; // 'RULE_MATCH paid-plans'
$flags->track('checkout.completed', 49, $user);                    // for experiments
```

In a web app, events are sent when the request ends, and the downloaded flags are cached between requests (a file by
default, or your framework's cache). Laravel and Symfony set this up for you. See the
[PHP docs](https://rolloutlab.dev/docs/php/).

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
