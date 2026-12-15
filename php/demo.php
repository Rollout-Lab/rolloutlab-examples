<?php

// Rollout Lab example app for PHP. See ../SPEC.md for what every example does.
//
//   php demo.php                                    offline, with the demo flags in ../shared/flags.json
//   ROLLOUTLAB_SERVER_KEY=rl_srv_… php demo.php     live, against your own project

declare(strict_types=1);

require __DIR__ . '/vendor/autoload.php';

use RolloutLab\Client;
use RolloutLab\Http\Response;

const FLAG_KEYS = ['banner.holiday', 'maintenance.mode', 'search.new-ranking', 'checkout.layout', 'beta.dashboard'];

function shared(string $file): string
{
    return file_get_contents(__DIR__ . '/../shared/' . $file);
}

// How JavaScript prints a value, so every language's output matches: true, false, one-page.
function show(mixed $v): string
{
    return is_bool($v) ? ($v ? 'true' : 'false') : (string) $v;
}

$users = json_decode(shared('users.json'), true);
$serverKey = getenv('ROLLOUTLAB_SERVER_KEY') ?: '';
$live = $serverKey !== '';

$flags = new Client(
    sdkKey: $live ? $serverKey : 'rl_srv_offline_demo',
    baseUrl: getenv('ROLLOUTLAB_URL') ?: 'https://api.rolloutlab.dev',
    // Offline mode serves the demo ruleset in place of the API, so the example runs without an account.
    // Your app never needs this: pass your server key and the SDK fetches your flags.
    transport: $live ? null : fn (string $method, string $url) => str_ends_with($url, '/sdk/v1/flags')
        ? new Response(200, shared('flags.json'))
        : new Response(202),
    pollInterval: $live ? 30 : 0,
    // A command-line script runs once, so there's nothing to share between requests. A web app keeps the default
    // file cache, or passes its framework's cache.
    cache: false,
    onError: fn (Throwable $e) => fwrite(STDERR, $e->getMessage() . PHP_EOL),
);
$flags->ready();

echo 'Rollout Lab example app (' . ($live ? 'live' : 'offline demo flags') . ")\n";
foreach ($users as $user) {
    echo "\n{$user['key']}  plan={$user['plan']}  country={$user['country']}  appVersion={$user['appVersion']}  email={$user['email']}\n";
    foreach (FLAG_KEYS as $key) {
        // Boolean flags read with isEnabled(); detail() also tells you why.
        $fallback = $key === 'checkout.layout' ? 'classic' : false;
        $d = $flags->detail($key, $fallback, $user);
        echo '  ' . str_pad($key, 20) . str_pad(show($d->value), 10) . $d->reason . "\n";
    }
}

// What the app does with those values, for one user.
$ben = array_values(array_filter($users, fn ($u) => $u['key'] === 'user-ben'))[0];
echo "\nAs {$ben['key']}:\n";
if ($flags->isEnabled('maintenance.mode', $ben)) {
    echo "  Down for maintenance\n";
}
if ($flags->isEnabled('banner.holiday', $ben)) {
    echo "  Show the holiday banner\n";
}
echo '  Search ranking: ' . ($flags->isEnabled('search.new-ranking', $ben) ? 'new' : 'current') . "\n";
echo '  Checkout: ' . $flags->string('checkout.layout', 'classic', $ben) . "\n";
echo '  Dashboard: ' . ($flags->isEnabled('beta.dashboard', $ben) ? 'beta' : 'current') . "\n";

// A conversion event, used by experiments to compare variations.
$flags->track('checkout.completed', 49, $ben);
echo "  Tracked checkout.completed (49)\n";

$flags->close(); // sends queued events
