//! Rollout Lab example app for Rust. See ../SPEC.md for what every example does.
//!
//!   cargo run                                  offline, with the demo flags in ../shared/flags.json
//!   ROLLOUTLAB_SERVER_KEY=rl_srv_… cargo run   live, against your own project
use std::time::Duration;

use rolloutlab::{transport_fn, Client, Context, HttpResponse, Reason};
use serde_json::Value;

const FLAG_KEYS: [&str; 5] = ["banner.holiday", "maintenance.mode", "search.new-ranking", "checkout.layout", "beta.dashboard"];

fn shared(file: &str) -> String {
    let path = concat!(env!("CARGO_MANIFEST_DIR"), "/../shared/").to_owned() + file;
    std::fs::read_to_string(&path).unwrap_or_else(|e| panic!("read {path}: {e}"))
}

// "RULE_MATCH paid-plans", "FALLTHROUGH rollout", "TARGET_MATCH", "OFF"…
fn describe(r: &Reason) -> String {
    let mut parts = vec![r.kind.as_str().to_owned()];
    parts.extend(r.rule_id.clone());
    if r.in_rollout == Some(true) {
        parts.push("rollout".into());
    }
    parts.join(" ")
}

fn show(v: &Value) -> String {
    match v {
        Value::String(s) => s.clone(),
        other => other.to_string(),
    }
}

#[tokio::main]
async fn main() -> Result<(), rolloutlab::Error> {
    let users: Vec<Context> = serde_json::from_str(&shared("users.json")).expect("users.json");
    let server_key = std::env::var("ROLLOUTLAB_SERVER_KEY").ok().filter(|k| !k.is_empty());
    let live = server_key.is_some();

    let mut builder = Client::builder(server_key.unwrap_or_else(|| "rl_srv_offline_demo".into()))
        .on_error(|e| eprintln!("{e}"));
    if let Ok(url) = std::env::var("ROLLOUTLAB_URL") {
        builder = builder.base_url(url);
    }
    if !live {
        // Offline mode serves the demo ruleset in place of the API, so the example runs without an account.
        // Your app never needs this: pass your server key and the SDK fetches your flags.
        let flags_json = shared("flags.json");
        builder = builder.poll_interval(Duration::ZERO).transport(transport_fn(move |req| {
            let body = flags_json.clone();
            async move { Ok(if req.path().ends_with("/sdk/v1/flags") { HttpResponse::new(200, body) } else { HttpResponse::new(202, "") }) }
        }));
    }
    let flags = builder.build()?;
    flags.ready().await;

    println!("Rollout Lab example app ({})", if live { "live" } else { "offline demo flags" });
    for user in &users {
        let attr = |name: &str| user.get(name).map(show).unwrap_or_default();
        println!();
        println!(
            "{}  plan={}  country={}  appVersion={}  email={}",
            user.key(),
            attr("plan"),
            attr("country"),
            attr("appVersion"),
            attr("email")
        );
        for key in FLAG_KEYS {
            // Boolean flags read with is_enabled; detail() also tells you why.
            let fallback = if key == "checkout.layout" { Value::from("classic") } else { Value::from(false) };
            let d = flags.detail(key, fallback, user);
            println!("  {:<20}{:<10}{}", key, show(&d.value), describe(&d.reason));
        }
    }

    // What the app does with those values, for one user.
    let ben = users.iter().find(|u| u.key() == "user-ben").expect("user-ben");
    println!();
    println!("As {}:", ben.key());
    if flags.is_enabled("maintenance.mode", ben) {
        println!("  Down for maintenance");
    }
    if flags.is_enabled("banner.holiday", ben) {
        println!("  Show the holiday banner");
    }
    println!("  Search ranking: {}", if flags.is_enabled("search.new-ranking", ben) { "new" } else { "current" });
    println!("  Checkout: {}", flags.string("checkout.layout", "classic", ben));
    println!("  Dashboard: {}", if flags.is_enabled("beta.dashboard", ben) { "beta" } else { "current" });

    // A conversion event, used by experiments to compare variations.
    flags.track("checkout.completed", Some(49.0), ben);
    println!("  Tracked checkout.completed (49)");

    flags.close().await; // sends queued events and stops polling
    Ok(())
}
