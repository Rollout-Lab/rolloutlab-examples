# Rollout Lab example: Java

The [example app](../SPEC.md) with the Rollout Lab Java SDK (`dev.rolloutlab:rolloutlab-java`, coming soon to Maven
Central). The same SDK works in Kotlin and in Spring Boot, Ktor, Micronaut and Quarkus apps. Needs Java 11 or later and
Maven.

```sh
mvn -q compile exec:java                                  # offline, with the demo flags
ROLLOUTLAB_SERVER_KEY=rl_srv_… mvn -q compile exec:java   # live, against your project
```

To watch it change live without an account, run it against the shared demo, then sign in to
[demo.rolloutlab.dev](https://demo.rolloutlab.dev) as `java@rolloutlab.dev` with code `111111` and change a flag in
Development:

```sh
ROLLOUTLAB_URL=https://demo.rolloutlab.dev ROLLOUTLAB_SERVER_KEY=rl_srv_demo_java_development mvn -q compile exec:java
```

The demo is shared by everyone and resets every hour. See [Try it live on the demo](../README.md#try-it-live-on-the-demo).

To set up a project with the demo flags, run `node ../shared/seed.mjs demo` from this folder. See the
[main README](../README.md#run-it-against-your-own-project).

## The code

Everything is in [`src/main/java/demo/Demo.java`](src/main/java/demo/Demo.java). The parts you'd use in your own app:

```java
import dev.rolloutlab.EvalContext;
import dev.rolloutlab.RolloutlabClient;

RolloutlabClient flags = new RolloutlabClient(System.getenv("ROLLOUTLAB_SERVER_KEY"));
flags.awaitReady(Duration.ofSeconds(2));

EvalContext user = EvalContext.builder("user-ben").set("plan", "pro").set("country", "DE").set("appVersion", "2.5.1").build();
flags.isEnabled("beta.dashboard", user);                          // true
flags.stringVariation("checkout.layout", "classic", user);        // "one-page"
flags.detail("checkout.layout", "classic", user).getReason();     // RULE_MATCH paid-plans
flags.track("checkout.completed", 49, user);                      // for experiments

flags.close(); // sends queued events
```

With Gradle, add `implementation("dev.rolloutlab:rolloutlab-java:0.1.0")`. In Spring Boot, use
`dev.rolloutlab:rolloutlab-spring-boot-starter` and set `rolloutlab.sdk-key` instead. See the
[Java and Kotlin docs](https://rolloutlab.dev/docs/java/).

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
