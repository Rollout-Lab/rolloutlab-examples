// Rollout Lab example app for Kotlin, with the Android SDK. See ../SPEC.md for what every example does.
//
//   ./gradlew -q run                                  offline, with the demo flags in ../shared/flags.json
//   ROLLOUTLAB_SERVER_KEY=rl_srv_… ./gradlew -q run   live, against your own project
//
// The SDK is built for Android apps but runs on any JVM, which is how this example runs on your computer.
import dev.rolloutlab.android.EvalReason
import dev.rolloutlab.android.HttpResponse
import dev.rolloutlab.android.HttpTransport
import dev.rolloutlab.android.Json
import dev.rolloutlab.android.RolloutlabClient
import dev.rolloutlab.android.UrlConnectionTransport
import kotlinx.coroutines.runBlocking
import java.io.File
import kotlin.time.Duration
import kotlin.time.Duration.Companion.seconds

val flagKeys = listOf("banner.holiday", "maintenance.mode", "search.new-ranking", "checkout.layout", "beta.dashboard")

fun shared(file: String) = File("../shared/$file").readText()

// "RULE_MATCH paid-plans", "FALLTHROUGH rollout", "TARGET_MATCH", "OFF"…
fun describe(r: EvalReason) =
    listOfNotNull(r.kind.name, r.ruleId, if (r.inRollout == true) "rollout" else null).joinToString(" ")

fun main() = runBlocking {
    @Suppress("UNCHECKED_CAST")
    val users = Json.parse(shared("users.json")) as List<Map<String, Any?>>
    val serverKey = System.getenv("ROLLOUTLAB_SERVER_KEY")
    val live = !serverKey.isNullOrEmpty()

    // Offline mode serves the demo ruleset in place of the API, so the example runs without an account.
    // Your app never needs this: pass your key and the SDK fetches your flags.
    val offline = HttpTransport { req ->
        if (req.url.endsWith("/sdk/v1/flags")) HttpResponse(200, shared("flags.json")) else HttpResponse(202, "")
    }

    val flags = RolloutlabClient(
        sdkKey = if (live) serverKey!! else "rl_srv_offline_demo",
        baseUrl = System.getenv("ROLLOUTLAB_URL") ?: "https://api.rolloutlab.dev",
        http = if (live) UrlConnectionTransport() else offline,
        pollInterval = if (live) 30.seconds else Duration.ZERO,
        onError = { System.err.println(it.message) },
    )
    flags.ready()

    println("Rollout Lab example app (${if (live) "live" else "offline demo flags"})")
    for (user in users) {
        println()
        println("${user["key"]}  plan=${user["plan"]}  country=${user["country"]}  appVersion=${user["appVersion"]}  email=${user["email"]}")
        for (key in flagKeys) {
            // Boolean flags read with isEnabled; detail() also tells you why.
            val fallback: Any = if (key == "checkout.layout") "classic" else false
            val d = flags.detail(key, fallback, user)
            println("  ${key.padEnd(20)}${d.value.toString().padEnd(10)}${describe(d.reason)}")
        }
    }

    // What the app does with those values, for one user.
    val ben = users.first { it["key"] == "user-ben" }
    println()
    println("As ${ben["key"]}:")
    if (flags.isEnabled("maintenance.mode", ben)) println("  Down for maintenance")
    if (flags.isEnabled("banner.holiday", ben)) println("  Show the holiday banner")
    println("  Search ranking: ${if (flags.isEnabled("search.new-ranking", ben)) "new" else "current"}")
    println("  Checkout: ${flags.string("checkout.layout", "classic", ben)}")
    println("  Dashboard: ${if (flags.isEnabled("beta.dashboard", ben)) "beta" else "current"}")

    // A conversion event, used by experiments to compare variations.
    flags.track("checkout.completed", 49, ben)
    println("  Tracked checkout.completed (49)")

    flags.close() // sends queued events and stops timers
}
