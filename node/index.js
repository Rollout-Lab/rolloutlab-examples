// Rollout Lab example app for Node.js. See ../SPEC.md for what every example does.
//
//   npm start                                   offline, with the demo flags in ../shared/flags.json
//   ROLLOUTLAB_SERVER_KEY=rl_srv_… npm start    live, against your own project
import { readFileSync } from "node:fs";
import { createClient } from "@rolloutlab/js";

const shared = (file) => JSON.parse(readFileSync(new URL(`../shared/${file}`, import.meta.url), "utf8"));
const users = shared("users.json");
const FLAGS = ["banner.holiday", "maintenance.mode", "search.new-ranking", "checkout.layout", "beta.dashboard"];

const serverKey = process.env.ROLLOUTLAB_SERVER_KEY || undefined;
const live = Boolean(serverKey);

// Offline mode serves the demo ruleset in place of the API, so the example runs without an account.
// Your app never needs this: pass your server key and the SDK fetches your flags.
const offlineFetch = async (url) => {
  if (String(url).endsWith("/sdk/v1/flags")) return Response.json(shared("flags.json"));
  return new Response(null, { status: 202 }); // events
};

const flags = createClient({
  sdkKey: serverKey ?? "rl_srv_offline_demo",
  ...(process.env.ROLLOUTLAB_URL ? { baseUrl: process.env.ROLLOUTLAB_URL } : {}),
  ...(live ? {} : { fetch: offlineFetch, pollIntervalMs: 0 }),
  onError: (err) => console.error(String(err)),
});
await flags.ready();

// "RULE_MATCH paid-plans", "FALLTHROUGH rollout", "TARGET_MATCH", "OFF"…
const describe = ({ kind, ruleId, inRollout }) => [kind, ruleId, inRollout ? "rollout" : ""].filter(Boolean).join(" ");

console.log(`Rollout Lab example app (${live ? "live" : "offline demo flags"})`);
for (const user of users) {
  console.log("");
  console.log(`${user.key}  plan=${user.plan}  country=${user.country}  appVersion=${user.appVersion}  email=${user.email}`);
  for (const key of FLAGS) {
    // Boolean flags read with isEnabled; detail() also tells you why.
    const fallback = key === "checkout.layout" ? "classic" : false;
    const { value, reason } = flags.detail(key, fallback, user);
    console.log(`  ${key.padEnd(20)}${String(value).padEnd(10)}${describe(reason)}`);
  }
}

// What the app does with those values, for one user.
const ben = users.find((u) => u.key === "user-ben");
console.log("");
console.log(`As ${ben.key}:`);
if (flags.isEnabled("maintenance.mode", ben)) console.log("  Down for maintenance");
if (flags.isEnabled("banner.holiday", ben)) console.log("  Show the holiday banner");
console.log(`  Search ranking: ${flags.isEnabled("search.new-ranking", ben) ? "new" : "current"}`);
console.log(`  Checkout: ${flags.string("checkout.layout", "classic", ben)}`);
console.log(`  Dashboard: ${flags.isEnabled("beta.dashboard", ben) ? "beta" : "current"}`);

// A conversion event, used by experiments to compare variations.
flags.track("checkout.completed", 49, ben);
console.log("  Tracked checkout.completed (49)");

await flags.close(); // sends queued events
