// Rollout Lab example app for Java. See ../SPEC.md for what every example does.
//
//   mvn -q compile exec:java                                  offline, with the demo flags in ../shared/flags.json
//   ROLLOUTLAB_SERVER_KEY=rl_srv_… mvn -q compile exec:java   live, against your own project
package demo;

import dev.rolloutlab.EvalContext;
import dev.rolloutlab.RolloutlabClient;
import dev.rolloutlab.Transport;
import dev.rolloutlab.core.EvalReason;
import dev.rolloutlab.core.EvalResult;
import dev.rolloutlab.core.Json;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;

public final class Demo {
  static final List<String> FLAG_KEYS =
      List.of("banner.holiday", "maintenance.mode", "search.new-ranking", "checkout.layout", "beta.dashboard");

  static String shared(String file) {
    try {
      String dir = System.getProperty("shared.dir", "../shared");
      return new String(Files.readAllBytes(Paths.get(dir, file)), StandardCharsets.UTF_8);
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
  }

  // "RULE_MATCH paid-plans", "FALLTHROUGH rollout", "TARGET_MATCH", "OFF"…
  static String describe(EvalReason r) {
    List<String> parts = new ArrayList<>();
    parts.add(r.getKind().wire());
    if (r.getRuleId() != null) parts.add(r.getRuleId());
    if (r.isInRollout()) parts.add("rollout");
    return String.join(" ", parts);
  }

  @SuppressWarnings("unchecked")
  public static void main(String[] args) {
    List<Map<String, Object>> users = (List<Map<String, Object>>) Json.parse(shared("users.json"));
    String serverKey = System.getenv("ROLLOUTLAB_SERVER_KEY");
    boolean live = serverKey != null && !serverKey.isEmpty();
    String baseUrl = System.getenv("ROLLOUTLAB_URL");

    // Offline mode serves the demo ruleset in place of the API, so the example runs without an account.
    // Your app never needs this: pass your server key and the SDK fetches your flags.
    Transport offline =
        req ->
            req.getUrl().endsWith("/sdk/v1/flags")
                ? new Transport.Response(200, Collections.emptyMap(), shared("flags.json"))
                : new Transport.Response(202, Collections.emptyMap(), "");

    RolloutlabClient.Builder builder =
        RolloutlabClient.builder(live ? serverKey : "rl_srv_offline_demo").onError(e -> System.err.println(e));
    if (baseUrl != null && !baseUrl.isEmpty()) builder.baseUrl(baseUrl);
    if (!live) builder.transport(offline).pollInterval(Duration.ZERO);

    try (RolloutlabClient flags = builder.build()) { // close() sends queued events and stops the background thread
      flags.awaitReady(Duration.ofSeconds(10));

      System.out.println("Rollout Lab example app (" + (live ? "live" : "offline demo flags") + ")");
      for (Map<String, Object> user : users) {
        System.out.println();
        System.out.println(
            user.get("key") + "  plan=" + user.get("plan") + "  country=" + user.get("country") + "  appVersion="
                + user.get("appVersion") + "  email=" + user.get("email"));
        for (String key : FLAG_KEYS) {
          // Boolean flags read with isEnabled; detail() also tells you why.
          Object fallback = key.equals("checkout.layout") ? "classic" : false;
          EvalResult<Object> d = flags.detail(key, fallback, user);
          System.out.println(String.format("  %-20s%-10s%s", key, d.getValue(), describe(d.getReason())));
        }
      }

      // What the app does with those values, for one user. EvalContext builds a context in code.
      EvalContext ben =
          EvalContext.builder("user-ben")
              .set("plan", "pro")
              .set("country", "DE")
              .set("appVersion", "2.5.1")
              .set("email", "ben@example.com")
              .build();
      System.out.println();
      System.out.println("As " + ben.getKey() + ":");
      if (flags.isEnabled("maintenance.mode", ben)) System.out.println("  Down for maintenance");
      if (flags.isEnabled("banner.holiday", ben)) System.out.println("  Show the holiday banner");
      System.out.println("  Search ranking: " + (flags.isEnabled("search.new-ranking", ben) ? "new" : "current"));
      System.out.println("  Checkout: " + flags.stringVariation("checkout.layout", "classic", ben));
      System.out.println("  Dashboard: " + (flags.isEnabled("beta.dashboard", ben) ? "beta" : "current"));

      // A conversion event, used by experiments to compare variations.
      flags.track("checkout.completed", 49, ben);
      System.out.println("  Tracked checkout.completed (49)");
    }
  }
}
