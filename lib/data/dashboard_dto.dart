import '../domain/models.dart';

/// DTOs mirror the JSON exactly. Mapping to domain models happens in one
/// place ([toDomain]), so a change in the API shape never leaks into the UI.
class DashboardDto {
  const DashboardDto({
    required this.customer,
    required this.balance,
    required this.card,
    required this.activity,
  });

  factory DashboardDto.fromJson(Map<String, Object?> json) => DashboardDto(
        customer: CustomerDto.fromJson(_map(json, 'customer')),
        balance: MoneyDto.fromJson(_map(json, 'balance')),
        card: CardDto.fromJson(_map(json, 'card')),
        activity: _list(json, 'activity')
            .map((item) => ActivityDto.fromJson(_asMap(item, 'activity[]')))
            .toList(growable: false),
      );

  final CustomerDto customer;
  final MoneyDto balance;
  final CardDto card;
  final List<ActivityDto> activity;

  DashboardData toDomain() => DashboardData(
        customer: customer.toDomain(),
        balance: balance.toDomain(),
        card: card.toDomain(),
        activity: activity.map((a) => a.toDomain()).toList(growable: false),
      );
}

class CustomerDto {
  const CustomerDto({required this.id, required this.firstName, required this.lastName});

  factory CustomerDto.fromJson(Map<String, Object?> json) => CustomerDto(
        id: _string(json, 'id'),
        firstName: _string(json, 'firstName'),
        lastName: _string(json, 'lastName'),
      );

  final String id;
  final String firstName;
  final String lastName;

  Customer toDomain() => Customer(id: id, firstName: firstName, lastName: lastName);
}

class MoneyDto {
  const MoneyDto({required this.amountMinor, required this.currency});

  factory MoneyDto.fromJson(Map<String, Object?> json) => MoneyDto(
        amountMinor: _int(json, 'amountMinor'),
        currency: _string(json, 'currency'),
      );

  final int amountMinor;
  final String currency;

  Money toDomain() => Money(amountMinor, currency);
}

class CardDto {
  const CardDto({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expiry,
    required this.holderName,
    required this.status,
  });

  factory CardDto.fromJson(Map<String, Object?> json) => CardDto(
        id: _string(json, 'id'),
        brand: _string(json, 'brand'),
        last4: _string(json, 'last4'),
        expiry: _string(json, 'expiry'),
        holderName: _string(json, 'holderName'),
        status: _string(json, 'status'),
      );

  final String id;
  final String brand;
  final String last4;

  /// "MM/YY", as printed on the card.
  final String expiry;
  final String holderName;
  final String status;

  PaymentCard toDomain() {
    final parts = expiry.split('/');
    final month = parts.length == 2 ? int.tryParse(parts[0]) : null;
    final year = parts.length == 2 ? int.tryParse(parts[1]) : null;
    if (month == null || year == null || month < 1 || month > 12) {
      throw FormatException('Invalid card expiry "$expiry"');
    }
    return PaymentCard(
      id: id,
      brand: brand,
      last4: last4,
      expiryMonth: month,
      expiryYear: 2000 + year,
      holderName: holderName,
      status: _enum(CardStatus.values, status, 'card.status'),
    );
  }
}

class ActivityDto {
  const ActivityDto({
    required this.id,
    required this.title,
    required this.kind,
    required this.amountMinor,
    required this.currency,
    required this.status,
    required this.occurredAt,
  });

  factory ActivityDto.fromJson(Map<String, Object?> json) => ActivityDto(
        id: _string(json, 'id'),
        title: _string(json, 'title'),
        kind: _string(json, 'kind'),
        amountMinor: _int(json, 'amountMinor'),
        currency: _string(json, 'currency'),
        status: _string(json, 'status'),
        occurredAt: _string(json, 'occurredAt'),
      );

  final String id;
  final String title;
  final String kind;
  final int amountMinor;
  final String currency;
  final String status;

  /// ISO 8601 in UTC.
  final String occurredAt;

  Activity toDomain() => Activity(
        id: id,
        title: title,
        kind: _enum(ActivityKind.values, kind, 'activity.kind'),
        amount: Money(amountMinor, currency),
        status: _enum(ActivityStatus.values, status, 'activity.status'),
        occurredAt: DateTime.parse(occurredAt),
      );
}

// Small typed readers: a missing or wrongly typed field fails loudly with a
// FormatException instead of a confusing cast error later in the UI.

Map<String, Object?> _map(Map<String, Object?> json, String key) =>
    _asMap(json[key], key);

Map<String, Object?> _asMap(Object? value, String key) {
  if (value is Map<String, Object?>) return value;
  throw FormatException('Expected an object for "$key"');
}

List<Object?> _list(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is List<Object?>) return value;
  throw FormatException('Expected a list for "$key"');
}

String _string(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('Expected a string for "$key"');
}

int _int(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value;
  throw FormatException('Expected an integer for "$key"');
}

T _enum<T extends Enum>(List<T> values, String name, String field) =>
    values.firstWhere(
      (value) => value.name == name,
      orElse: () => throw FormatException('Unknown $field "$name"'),
    );
