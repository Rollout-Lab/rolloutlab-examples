# frozen_string_literal: true

# Rollout Lab example app for Ruby. See ../SPEC.md for what every example does.
#
#   bundle exec ruby demo.rb                                  offline, with the demo flags in ../shared/flags.json
#   ROLLOUTLAB_SERVER_KEY=rl_srv_… bundle exec ruby demo.rb   live, against your own project
require "json"
require "rolloutlab"

FLAG_KEYS = %w[banner.holiday maintenance.mode search.new-ranking checkout.layout beta.dashboard].freeze

def shared(file) = File.read(File.expand_path("../shared/#{file}", __dir__))

# "RULE_MATCH paid-plans", "FALLTHROUGH rollout", "TARGET_MATCH", "OFF"…
def describe(reason) = [reason.kind, reason.rule_id, reason.in_rollout ? "rollout" : nil].compact.join(" ")

users = JSON.parse(shared("users.json"))
server_key = ENV.fetch("ROLLOUTLAB_SERVER_KEY", "")
live = !server_key.empty?

# Offline mode serves the demo ruleset in place of the API, so the example runs without an account.
# Your app never needs this: pass your server key and the SDK fetches your flags.
offline = lambda do |request|
  if request.url.end_with?("/sdk/v1/flags")
    [200, { "content-type" => "application/json" }, shared("flags.json")]
  else
    [202, {}, ""]
  end
end

flags = Rolloutlab::Client.new(
  sdk_key: live ? server_key : "rl_srv_offline_demo",
  base_url: ENV.fetch("ROLLOUTLAB_URL", "https://api.rolloutlab.dev"),
  http: live ? nil : offline,
  poll_interval: live ? 30 : 0,
  on_error: ->(e) { warn e.message }
)
flags.ready(timeout: 10)

puts "Rollout Lab example app (#{live ? "live" : "offline demo flags"})"
users.each do |user|
  puts
  puts "#{user["key"]}  plan=#{user["plan"]}  country=#{user["country"]}  " \
       "appVersion=#{user["appVersion"]}  email=#{user["email"]}"
  FLAG_KEYS.each do |key|
    # Boolean flags read with enabled?; detail also tells you why.
    fallback = key == "checkout.layout" ? "classic" : false
    d = flags.detail(key, fallback, context: user)
    puts "  #{key.ljust(20)}#{d.value.to_s.ljust(10)}#{describe(d.reason)}"
  end
end

# What the app does with those values, for one user.
ben = users.find { |u| u["key"] == "user-ben" }
puts
puts "As #{ben["key"]}:"
puts "  Down for maintenance" if flags.enabled?("maintenance.mode", context: ben)
puts "  Show the holiday banner" if flags.enabled?("banner.holiday", context: ben)
puts "  Search ranking: #{flags.enabled?("search.new-ranking", context: ben) ? "new" : "current"}"
puts "  Checkout: #{flags.string("checkout.layout", "classic", context: ben)}"
puts "  Dashboard: #{flags.enabled?("beta.dashboard", context: ben) ? "beta" : "current"}"

# A conversion event, used by experiments to compare variations.
flags.track("checkout.completed", 49, context: ben)
puts "  Tracked checkout.completed (49)"

flags.close # sends queued events and stops the poller
