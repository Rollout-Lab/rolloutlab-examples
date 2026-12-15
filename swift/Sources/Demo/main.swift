// Rollout Lab example app for Swift. See ../../../SPEC.md for what every example does.
//
//   swift run Demo                                  offline, with the demo flags in ../shared/flags.json
//   ROLLOUTLAB_SERVER_KEY=rl_srv_… swift run Demo   live, against your own project
import Foundation
import RolloutLab

let flagKeys = ["banner.holiday", "maintenance.mode", "search.new-ranking", "checkout.layout", "beta.dashboard"]

func shared(_ file: String) -> Data {
    let dir = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../../../shared")
    return try! Data(contentsOf: dir.appendingPathComponent(file))
}

func pad(_ s: String, _ width: Int) -> String { s + String(repeating: " ", count: max(0, width - s.count)) }

// "RULE_MATCH paid-plans", "FALLTHROUGH rollout", "TARGET_MATCH", "OFF"…
func describe(_ r: EvalReason) -> String {
    [r.kind.rawValue, r.ruleId ?? "", r.inRollout == true ? "rollout" : ""].filter { !$0.isEmpty }.joined(separator: " ")
}

// Offline mode serves the demo ruleset in place of the API, so the example runs without an account.
// Your app never needs this: pass your key and the SDK fetches your flags.
struct OfflineAPI: HTTPTransport {
    func send(_ request: HTTPRequest) async throws -> HTTPResponse {
        request.url.path.hasSuffix("/sdk/v1/flags")
            ? HTTPResponse(status: 200, headers: ["content-type": "application/json"], body: shared("flags.json"))
            : HTTPResponse(status: 202)
    }
}

let users = try JSON.parse(shared("users.json")).arrayValue!.map { $0.objectValue!.dictionary }
let env = ProcessInfo.processInfo.environment
let serverKey = env["ROLLOUTLAB_SERVER_KEY"] ?? ""
let live = !serverKey.isEmpty

let flags = RolloutLabClient(
    sdkKey: live ? serverKey : "rl_srv_offline_demo",
    baseURL: env["ROLLOUTLAB_URL"] ?? "https://api.rolloutlab.dev",
    pollInterval: live ? 30 : 0,
    transport: live ? URLSessionTransport() : OfflineAPI(),
    onError: { FileHandle.standardError.write(Data("\($0)\n".utf8)) }
)
await flags.ready()

print("Rollout Lab example app (\(live ? "live" : "offline demo flags"))")
for user in users {
    print("")
    print("\(user["key"]!)  plan=\(user["plan"]!)  country=\(user["country"]!)  appVersion=\(user["appVersion"]!)  email=\(user["email"]!)")
    for key in flagKeys {
        // Boolean flags read with isEnabled; detail() also tells you why.
        let fallback: JSONValue = key == "checkout.layout" ? "classic" : false
        let d = flags.detail(key, default: fallback, context: user)
        print("  \(pad(key, 20))\(pad(d.value.description, 10))\(describe(d.reason))")
    }
}

// What the app does with those values, for one user.
let ben = users.first { $0["key"] == "user-ben" }!
print("")
print("As \(ben["key"]!):")
if flags.isEnabled("maintenance.mode", context: ben) { print("  Down for maintenance") }
if flags.isEnabled("banner.holiday", context: ben) { print("  Show the holiday banner") }
print("  Search ranking: \(flags.isEnabled("search.new-ranking", context: ben) ? "new" : "current")")
print("  Checkout: \(flags.string("checkout.layout", default: "classic", context: ben))")
print("  Dashboard: \(flags.isEnabled("beta.dashboard", context: ben) ? "beta" : "current")")

// A conversion event, used by experiments to compare variations.
flags.track("checkout.completed", value: 49, context: ben)
print("  Tracked checkout.completed (49)")

await flags.close() // sends queued events and stops timers
