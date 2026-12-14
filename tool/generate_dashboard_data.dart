// Writes assets/data/dashboard.json (sample data + 1,000 activity items).
// Seeded, so it gives the same output every time.
//
//   dart run tool/generate_dashboard_data.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';

const _seed = 4417;
const _count = 1000;
final _now = DateTime.utc(2026, 12, 12, 9);

const _people = [
  'Tariro M.',
  'Tendai M.',
  'Chipo N.',
  'Farai D.',
  'Nyasha S.',
  'Tatenda N.',
  'Kudzai M.',
];
const _bills = ['Electricity token', 'Water bill', 'School fees', 'Internet'];
const _networks = ['Mobile airtime', 'Data bundle'];
const _merchants = ['Grocery store', 'Pharmacy', 'Fuel station', 'Online shop'];

void main() {
  final random = Random(_seed);
  var time = _now;
  final activity = <Map<String, Object>>[];

  // Newest item matches the wireframe: USD 100.00 to Tariro M., pending.
  activity.add({
    'id': 'act_0001',
    'title': 'Tariro M.',
    'kind': 'sent',
    'amountMinor': -10000,
    'currency': 'USD',
    'status': 'pending',
    'occurredAt': time.toIso8601String(),
  });

  for (var i = 1; i < _count; i++) {
    time = time.subtract(Duration(minutes: 30 + random.nextInt(20 * 60)));
    final kind = _pick(random, {
      'sent': 40,
      'received': 15,
      'airtime': 15,
      'bill': 15,
      'cardPayment': 15,
    });
    final (title, amount) = switch (kind) {
      'sent' => (_any(random, _people), -_cents(random, 20, 500)),
      'received' => (_any(random, _people), _cents(random, 10, 300)),
      'airtime' => (_any(random, _networks), -_cents(random, 1, 20)),
      'bill' => (_any(random, _bills), -_cents(random, 10, 150)),
      _ => (_any(random, _merchants), -_cents(random, 3, 120)),
    };
    // only recent items can be pending
    final status = i < 6
        ? _pick(random, {'pending': 50, 'paid': 50})
        : _pick(random, {'paid': 86, 'failed': 8, 'cancelled': 6});

    activity.add({
      'id': 'act_${(i + 1).toString().padLeft(4, '0')}',
      'title': title,
      'kind': kind,
      'amountMinor': amount,
      'currency': 'USD',
      'status': status,
      'occurredAt': time.toIso8601String(),
    });
  }

  final data = {
    'customer': {'id': 'cus_0001', 'firstName': 'Rudo', 'lastName': 'Moyo'},
    'balance': {'amountMinor': 124050, 'currency': 'USD'},
    'card': {
      'id': 'card_0001',
      'brand': 'visa',
      'last4': '4417',
      'expiry': '08/29',
      'holderName': 'Rudo Moyo',
      'status': 'active',
    },
    'activity': activity,
  };

  final file = File('assets/data/dashboard.json')..createSync(recursive: true);
  file.writeAsStringSync(const JsonEncoder.withIndent(' ').convert(data));
  stdout.writeln('Wrote ${activity.length} activity items to ${file.path}');
}

String _any(Random random, List<String> values) =>
    values[random.nextInt(values.length)];

// random amount in cents, rounded to 50c
int _cents(Random random, int min, int max) =>
    (min * 2 + random.nextInt((max - min) * 2 + 1)) * 50;

String _pick(Random random, Map<String, int> weights) {
  final total = weights.values.reduce((a, b) => a + b);
  var roll = random.nextInt(total);
  for (final MapEntry(:key, :value) in weights.entries) {
    if (roll < value) return key;
    roll -= value;
  }
  return weights.keys.last;
}
