import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/core/format/formatters.dart';
import 'package:wiremit/domain/models.dart';

void main() {
  group('formatMoney', () {
    test('formats the sample balance', () {
      expect(formatMoney(const Money(124050, 'USD')), 'USD 1,240.50');
    });

    test('groups millions and pads cents', () {
      expect(formatMoney(const Money(123456705, 'USD')), 'USD 1,234,567.05');
    });

    test('drops the sign', () {
      expect(formatMoney(const Money(-3400, 'USD')), 'USD 34.00');
    });

    test('handles zero', () {
      expect(formatMoney(const Money(0, 'USD')), 'USD 0.00');
    });
  });

  group('moneySemantics', () {
    test('reads dollars and cents', () {
      expect(
        moneySemantics(const Money(124050, 'USD')),
        '1,240 US dollars and 50 cents',
      );
    });

    test('leaves out zero cents and says minus', () {
      expect(
        moneySemantics(const Money(-10000, 'USD')),
        'minus 100 US dollars',
      );
    });
  });

  group('formatActivityDate', () {
    final now = DateTime(2026, 12, 15, 11, 30);

    test('today', () {
      expect(
        formatActivityDate(DateTime(2026, 12, 15, 8, 12), now: now),
        'Today, 08:12',
      );
    });

    test('yesterday', () {
      expect(
        formatActivityDate(DateTime(2026, 12, 14, 18, 40), now: now),
        'Yesterday, 18:40',
      );
    });

    test('earlier this year shows the date and time', () {
      expect(
        formatActivityDate(DateTime(2026, 12, 9, 18, 40), now: now),
        '9 Dec, 18:40',
      );
    });

    test('last year shows the year instead of the time', () {
      expect(
        formatActivityDate(DateTime(2025, 12, 9, 18, 40), now: now),
        '9 Dec 2025',
      );
    });

    test('just after midnight is still yesterday', () {
      expect(
        formatActivityDate(
          DateTime(2026, 12, 14, 23, 59),
          now: DateTime(2026, 12, 15, 0, 1),
        ),
        'Yesterday, 23:59',
      );
    });
  });

  group('card', () {
    const card = PaymentCard(
      id: 'card_0001',
      brand: 'visa',
      last4: '4417',
      expiryMonth: 8,
      expiryYear: 2029,
      holderName: 'Rudo Moyo',
      status: CardStatus.active,
    );

    test('masks the number', () {
      expect(maskCardNumber('4417'), '•••• 4417');
      expect(maskCardNumber('4417', full: true), '•••• •••• •••• 4417');
    });

    test('formats the expiry as MM/YY', () {
      expect(formatExpiry(card), '08/29');
    });
  });

  group('initials', () {
    test('first and last name', () => expect(initials('Rudo Moyo'), 'RM'));
    test('short surname', () => expect(initials('Tariro M.'), 'TM'));
    test('one word', () => expect(initials('Internet'), 'I'));
    test('empty', () => expect(initials('  '), ''));
  });

  test('greeting changes at 12:00 and 17:00', () {
    expect(greeting(DateTime(2026, 12, 15, 11, 59)), 'Good morning');
    expect(greeting(DateTime(2026, 12, 15, 12)), 'Good afternoon');
    expect(greeting(DateTime(2026, 12, 15, 17)), 'Good evening');
  });
}
