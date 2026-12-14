import 'package:flutter/foundation.dart';

/// Amount in cents, to avoid floating point rounding.
@immutable
class Money {
  const Money(this.minorUnits, this.currency);

  final int minorUnits;
  final String currency;

  bool get isNegative => minorUnits < 0;

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.minorUnits == minorUnits &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(minorUnits, currency);

  @override
  String toString() => 'Money($minorUnits $currency)';
}

@immutable
class Customer {
  const Customer({
    required this.id,
    required this.firstName,
    required this.lastName,
  });

  final String id;
  final String firstName;
  final String lastName;

  String get fullName => '$firstName $lastName';
}

enum CardStatus { active, frozen }

enum WalletStatus { notAdded, appleWallet, googleWallet }

enum IdentityStatus { notStarted, inReview, verified }

@immutable
class PaymentCard {
  const PaymentCard({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expiryMonth,
    required this.expiryYear,
    required this.holderName,
    required this.status,
  });

  final String id;
  final String brand;
  final String last4;
  final int expiryMonth;
  final int expiryYear;
  final String holderName;
  final CardStatus status;
}

enum ActivityStatus { pending, paid, failed, cancelled }

enum ActivityKind { sent, received, airtime, bill, cardPayment }

@immutable
class Activity {
  const Activity({
    required this.id,
    required this.title,
    required this.kind,
    required this.amount,
    required this.status,
    required this.occurredAt,
  });

  final String id;
  final String title;
  final ActivityKind kind;

  /// Negative = money out.
  final Money amount;
  final ActivityStatus status;
  final DateTime occurredAt;
}

@immutable
class DashboardData {
  const DashboardData({
    required this.customer,
    required this.balance,
    required this.card,
    required this.activity,
  });

  final Customer customer;
  final Money balance;
  final PaymentCard card;
  final List<Activity> activity;
}

/// Full card details, only fetched after the customer authenticates.
@immutable
class CardSecrets {
  const CardSecrets({required this.number, required this.cvv});

  final String number;
  final String cvv;

  // Never print card data, even by accident in a log.
  @override
  String toString() => 'CardSecrets(hidden)';
}

enum WalletPlatform { apple, google }

enum DocumentType { passport, nationalId, licence }
