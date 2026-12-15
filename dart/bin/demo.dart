// Rollout Lab example app for Dart. See ../SPEC.md for what every example does.
//
//   dart run bin/demo.dart                                  offline, with the demo flags in ../shared/flags.json
//   ROLLOUTLAB_SERVER_KEY=rl_srv_… dart run bin/demo.dart   live, against your own project
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rolloutlab/rolloutlab.dart';

const flagKeys = ['banner.holiday', 'maintenance.mode', 'search.new-ranking', 'checkout.layout', 'beta.dashboard'];

String shared(String file) => File.fromUri(Platform.script.resolve('../../shared/$file')).readAsStringSync();

// "RULE_MATCH paid-plans", "FALLTHROUGH rollout", "TARGET_MATCH", "OFF"…
String describe(EvalReason r) =>
    [r.kind.wire, r.ruleId ?? '', r.inRollout == true ? 'rollout' : ''].where((s) => s.isNotEmpty).join(' ');

Future<void> main() async {
  final users = (jsonDecode(shared('users.json')) as List).cast<Map<String, Object?>>();
  final serverKey = Platform.environment['ROLLOUTLAB_SERVER_KEY'];
  final live = serverKey != null && serverKey.isNotEmpty;
  final baseUrl = Platform.environment['ROLLOUTLAB_URL'];

  // Offline mode serves the demo ruleset in place of the API, so the example runs without an account.
  // Your app never needs this: pass your server key and the SDK fetches your flags.
  final offline = MockClient((req) async => req.url.path.endsWith('/sdk/v1/flags')
      ? http.Response(shared('flags.json'), 200, headers: {'content-type': 'application/json'})
      : http.Response('', 202));

  final flags = RolloutlabClient(
    sdkKey: live ? serverKey : 'rl_srv_offline_demo',
    baseUrl: baseUrl ?? 'https://api.rolloutlab.dev',
    httpClient: live ? null : offline,
    pollInterval: live ? const Duration(seconds: 30) : Duration.zero,
    onError: (e) => stderr.writeln(e),
  );
  await flags.ready();

  print('Rollout Lab example app (${live ? 'live' : 'offline demo flags'})');
  for (final user in users) {
    print('');
    print('${user['key']}  plan=${user['plan']}  country=${user['country']}  '
        'appVersion=${user['appVersion']}  email=${user['email']}');
    for (final key in flagKeys) {
      // Boolean flags read with isEnabled; detail() also tells you why.
      final fallback = key == 'checkout.layout' ? 'classic' : false;
      final d = flags.detail(key, fallback, context: user);
      print('  ${key.padRight(20)}${'${d.value}'.padRight(10)}${describe(d.reason)}');
    }
  }

  // What the app does with those values, for one user.
  final ben = users.firstWhere((u) => u['key'] == 'user-ben');
  print('');
  print('As ${ben['key']}:');
  if (flags.isEnabled('maintenance.mode', context: ben)) print('  Down for maintenance');
  if (flags.isEnabled('banner.holiday', context: ben)) print('  Show the holiday banner');
  print('  Search ranking: ${flags.isEnabled('search.new-ranking', context: ben) ? 'new' : 'current'}');
  print('  Checkout: ${flags.stringVariation('checkout.layout', 'classic', context: ben)}');
  print('  Dashboard: ${flags.isEnabled('beta.dashboard', context: ben) ? 'beta' : 'current'}');

  // A conversion event, used by experiments to compare variations.
  flags.track('checkout.completed', value: 49, context: ben);
  print('  Tracked checkout.completed (49)');

  await flags.close(); // sends queued events and stops timers
}
