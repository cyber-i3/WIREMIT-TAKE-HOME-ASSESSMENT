import '../../domain/models.dart';

/// "USD 1,240.50". Sign is dropped; callers decide how to show direction.
String formatMoney(Money money) {
  final cents = money.minorUnits.abs();
  final whole = _groupThousands(cents ~/ 100);
  final fraction = (cents % 100).toString().padLeft(2, '0');
  return '${money.currency} $whole.$fraction';
}

/// What a screen reader should say, e.g. "1,240 US dollars and 50 cents".
String moneySemantics(Money money) {
  final cents = money.minorUnits.abs();
  final dollars = cents ~/ 100;
  final rest = cents % 100;
  final unit = money.currency == 'USD' ? 'US dollars' : money.currency;
  final sign = money.isNegative ? 'minus ' : '';
  if (rest == 0) return '$sign${_groupThousands(dollars)} $unit';
  return '$sign${_groupThousands(dollars)} $unit and $rest cents';
}

String _groupThousands(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// "Today, 08:12", "Yesterday, 18:40", "9 Dec, 18:40" or "9 Dec 2025".
String formatActivityDate(DateTime when, {required DateTime now}) {
  final local = when.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  final time =
      '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  final difference = today.difference(day).inDays;
  if (difference == 0) return 'Today, $time';
  if (difference == 1) return 'Yesterday, $time';
  final date = '${local.day} ${_months[local.month - 1]}';
  if (local.year == now.year) return '$date, $time';
  return '$date ${local.year}';
}

/// "•••• 4417" or, with [full], "•••• •••• •••• 4417".
String maskCardNumber(String last4, {bool full = false}) =>
    full ? '•••• •••• •••• $last4' : '•••• $last4';

/// "08/29"
String formatExpiry(PaymentCard card) =>
    '${card.expiryMonth.toString().padLeft(2, '0')}/${(card.expiryYear % 100).toString().padLeft(2, '0')}';

/// "RM" for "Rudo Moyo", "TM" for "Tariro M."
String initials(String name) {
  final parts = name.split(' ').where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '';
  final first = parts.first[0];
  final last = parts.length > 1 ? parts.last[0] : '';
  return (first + last).toUpperCase();
}

/// "Good morning" / "Good afternoon" / "Good evening".
String greeting(DateTime now) {
  if (now.hour < 12) return 'Good morning';
  if (now.hour < 17) return 'Good afternoon';
  return 'Good evening';
}

String walletStatusLabel(WalletStatus wallet) => switch (wallet) {
  WalletStatus.notAdded => 'Not in wallet',
  WalletStatus.appleWallet => 'In Apple Wallet',
  WalletStatus.googleWallet => 'In Google Wallet',
};

String walletName(WalletPlatform platform) => switch (platform) {
  WalletPlatform.apple => 'Apple Wallet',
  WalletPlatform.google => 'Google Wallet',
};
