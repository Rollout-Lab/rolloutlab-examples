# Rollout Lab example: Kotlin (Android SDK)

The [example app](../SPEC.md) with the Rollout Lab Android SDK (`dev.rolloutlab:rolloutlab-android`, coming soon to
Maven Central). The SDK is built for native Android apps, and it also runs on any JVM, so this example is a small
command-line app you can run on your computer. Needs Java 17 or later.

```sh
./gradlew -q run                                    # offline, with the demo flags
ROLLOUTLAB_SERVER_KEY=rl_srv_… ./gradlew -q run     # live, against your project
```

To watch it change live without an account, run it against the shared demo, then sign in to
[demo.rolloutlab.dev](https://demo.rolloutlab.dev) as `kotlin@rolloutlab.dev` with code `111111` and change a flag in
Development:

```sh
ROLLOUTLAB_URL=https://demo.rolloutlab.dev ROLLOUTLAB_SERVER_KEY=rl_srv_demo_kotlin_development ./gradlew -q run
```

The demo is shared by everyone and resets every hour. See [Try it live on the demo](../README.md#try-it-live-on-the-demo).

To set up a project with the demo flags, run `node ../shared/seed.mjs demo` from this folder. See the
[main README](../README.md#run-it-against-your-own-project).

## The code

Everything is in [`src/main/kotlin/Demo.kt`](src/main/kotlin/Demo.kt). The parts you'd use in your own code:

```kotlin
import dev.rolloutlab.android.*

val flags = RolloutlabClient(sdkKey = System.getenv("ROLLOUTLAB_SERVER_KEY"))
flags.ready()

val user = context("user-ben", "plan" to "pro", "country" to "DE", "appVersion" to "2.5.1")
flags.isEnabled("beta.dashboard", user)                     // true
flags.string("checkout.layout", "classic", user)            // "one-page"
flags.detail("checkout.layout", "classic", user).reason     // RULE_MATCH paid-plans
flags.track("checkout.completed", 49, user)                 // for experiments

flags.close()
```

This example uses a server key, which evaluates flags in your process. An Android app uses a client key instead, so
your rules stay on the server, plus an offline cache and lifecycle binding:

```kotlin
class App : Application() {
    val flags by lazy {
        RolloutlabClient(
            sdkKey = BuildConfig.ROLLOUTLAB_CLIENT_KEY,
            context = context(installId()),
            cache = SharedPreferencesFlagCache(this),
        ).also { it.bindToLifecycle(this) }
    }
}

@Composable
fun Checkout(flags: RolloutlabClient) {
    val layout by flags.state("checkout.layout", "classic").collectAsState()
    Text("Checkout: $layout")
}
```

See the [Android docs](https://rolloutlab.dev/docs/android/).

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
