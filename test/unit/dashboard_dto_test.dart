import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/data/dashboard_dto.dart';
import 'package:wiremit/domain/models.dart';

Map<String, Object?> _json() => {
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
  'activity': [
    {
      'id': 'act_0001',
      'title': 'Tariro M.',
      'kind': 'sent',
      'amountMinor': -10000,
      'currency': 'USD',
      'status': 'pending',
      'occurredAt': '2026-12-12T09:00:00.000Z',
    },
  ],
};

void main() {
  test('maps JSON to domain models', () {
    final data = DashboardDto.fromJson(_json()).toDomain();

    expect(data.customer.firstName, 'Rudo');
    expect(data.balance.minorUnits, 124050);
    expect(data.balance.currency, 'USD');
    expect(data.card.last4, '4417');
    expect(data.card.expiryMonth, 8);
    expect(data.card.expiryYear, 2029);
    expect(data.card.status, CardStatus.active);

    final item = data.activity.single;
    expect(item.title, 'Tariro M.');
    expect(item.kind, ActivityKind.sent);
    expect(item.amount.minorUnits, -10000);
    expect(item.status, ActivityStatus.pending);
    expect(item.occurredAt, DateTime.utc(2026, 12, 12, 9));
  });

  test('a missing field throws a FormatException naming it', () {
    final json = _json();
    (json['balance']! as Map<String, Object?>).remove('currency');
    expect(
      () => DashboardDto.fromJson(json),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('currency'),
        ),
      ),
    );
  });

  test('an amount sent as a string is rejected', () {
    final json = _json();
    (json['balance']! as Map<String, Object?>)['amountMinor'] = '1240.50';
    expect(() => DashboardDto.fromJson(json), throwsFormatException);
  });

  test('an unknown status is rejected', () {
    final json = _json();
    ((json['activity']! as List).single as Map<String, Object?>)['status'] =
        'refunded';
    expect(() => DashboardDto.fromJson(json).toDomain(), throwsFormatException);
  });

  test('a bad expiry is rejected', () {
    final json = _json();
    (json['card']! as Map<String, Object?>)['expiry'] = '13/29';
    expect(() => DashboardDto.fromJson(json).toDomain(), throwsFormatException);
  });

  test('the bundled data matches the brief', () {
    final raw = File('assets/data/dashboard.json').readAsStringSync();
    final data = DashboardDto.fromJson(
      jsonDecode(raw) as Map<String, Object?>,
    ).toDomain();

    expect(data.customer.firstName, 'Rudo');
    expect(data.customer.lastName, 'Moyo');
    expect(data.balance, const Money(124050, 'USD'));
    expect(data.card.last4, '4417');
    expect(data.card.expiryMonth, 8);
    expect(data.card.expiryYear, 2029);
    expect(data.activity.length, 1000);
  });
}
