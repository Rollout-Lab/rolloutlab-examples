// Rollout Lab example app for C#/.NET. See ../SPEC.md for what every example does.
//
//   dotnet run                                   offline, with the demo flags in ../shared/flags.json
//   ROLLOUTLAB_SERVER_KEY=rl_srv_… dotnet run    live, against your own project
using System.Net;
using System.Text;
using System.Text.Json;
using RolloutLab;

string[] flagKeys = ["banner.holiday", "maintenance.mode", "search.new-ranking", "checkout.layout", "beta.dashboard"];
var sharedDir = Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "..", "shared");
if (!Directory.Exists(sharedDir)) sharedDir = Path.Combine(Directory.GetCurrentDirectory(), "..", "shared");
string Shared(string file) => File.ReadAllText(Path.Combine(sharedDir, file));

var users = JsonDocument.Parse(Shared("users.json")).RootElement.EnumerateArray().Select(u => u.Clone()).ToList();
var serverKey = Environment.GetEnvironmentVariable("ROLLOUTLAB_SERVER_KEY");
var live = !string.IsNullOrEmpty(serverKey);
var baseUrl = Environment.GetEnvironmentVariable("ROLLOUTLAB_URL");

var options = new RolloutLabOptions
{
    SdkKey = live ? serverKey! : "rl_srv_offline_demo",
    OnError = e => Console.Error.WriteLine(e.Message),
};
if (!string.IsNullOrEmpty(baseUrl)) options.BaseUrl = baseUrl;
if (!live) options.PollInterval = TimeSpan.Zero;

// Offline mode serves the demo ruleset in place of the API, so the example runs without an account.
// Your app never needs this: pass your server key and the SDK fetches your flags.
await using var flags = live
    ? new RolloutLabClient(options)
    : new RolloutLabClient(options, new HttpClient(new OfflineApi(Shared("flags.json"))));
await flags.ReadyAsync();

// "RULE_MATCH paid-plans", "FALLTHROUGH rollout", "TARGET_MATCH", "OFF"…
static string Describe(EvalReason r) =>
    string.Join(" ", new[] { EvalReason.Wire(r.Kind), r.RuleId ?? "", r.InRollout == true ? "rollout" : "" }.Where(s => s != ""));

Console.WriteLine($"Rollout Lab example app ({(live ? "live" : "offline demo flags")})");
foreach (var u in users)
{
    string Attr(string name) => u.GetProperty(name).GetString()!;
    var user = EvalContext.From(u);
    Console.WriteLine();
    Console.WriteLine($"{Attr("key")}  plan={Attr("plan")}  country={Attr("country")}  appVersion={Attr("appVersion")}  email={Attr("email")}");
    foreach (var key in flagKeys)
    {
        // Detail() returns the value and also tells you why.
        string value;
        EvalReason reason;
        if (key == "checkout.layout")
        {
            var d = flags.Detail(key, "classic", user);
            (value, reason) = (d.Value, d.Reason);
        }
        else
        {
            var d = flags.Detail(key, false, user);
            (value, reason) = (d.Value ? "true" : "false", d.Reason);
        }
        Console.WriteLine($"  {key,-20}{value,-10}{Describe(reason)}");
    }
}

// What the app does with those values, for one user.
var ben = new EvalContext("user-ben") { ["plan"] = "pro", ["country"] = "DE", ["appVersion"] = "2.5.1", ["email"] = "ben@example.com" };
Console.WriteLine();
Console.WriteLine($"As {ben.Key}:");
if (flags.IsEnabled("maintenance.mode", ben)) Console.WriteLine("  Down for maintenance");
if (flags.IsEnabled("banner.holiday", ben)) Console.WriteLine("  Show the holiday banner");
Console.WriteLine($"  Search ranking: {(flags.IsEnabled("search.new-ranking", ben) ? "new" : "current")}");
Console.WriteLine($"  Checkout: {flags.String("checkout.layout", "classic", ben)}");
Console.WriteLine($"  Dashboard: {(flags.IsEnabled("beta.dashboard", ben) ? "beta" : "current")}");

// A conversion event, used by experiments to compare variations.
flags.Track("checkout.completed", 49, ben);
Console.WriteLine("  Tracked checkout.completed (49)");

await flags.CloseAsync(); // sends queued events

/// <summary>Answers GET /sdk/v1/flags with the demo flags and everything else with 202.</summary>
sealed class OfflineApi(string flagsJson) : HttpMessageHandler
{
    protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken) =>
        Task.FromResult(request.RequestUri!.AbsolutePath.EndsWith("/sdk/v1/flags")
            ? new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent(flagsJson, Encoding.UTF8, "application/json") }
            : new HttpResponseMessage(HttpStatusCode.Accepted));
}
