import 'models.dart';

abstract interface class DashboardRepository {
  /// Throws [DashboardLoadException] on failure.
  Future<DashboardData> load();
}

class DashboardLoadException implements Exception {
  const DashboardLoadException(this.message);

  final String message;

  @override
  String toString() => 'DashboardLoadException: $message';
}

abstract interface class CardRepository {
  Future<CardSecrets> revealDetails(String cardId);
}

/// Adds the card to Apple Wallet or Google Wallet. Mocked for now; a real
/// version would wrap PassKit / Google Pay push provisioning.
abstract interface class WalletProvisioner {
  WalletPlatform get platform;

  /// Throws [WalletException] with [WalletError.notEligible].
  Future<void> checkEligibility(String cardId);

  /// Sends a one-time code and returns the masked phone number it went to.
  Future<String> sendCode();

  /// Throws [WalletException] with [WalletError.wrongCode].
  Future<void> verifyCode(String code);

  Future<void> addCard(String cardId);
}

enum WalletError { notEligible, wrongCode }

class WalletException implements Exception {
  const WalletException(this.error);

  final WalletError error;

  @override
  String toString() => 'WalletException(${error.name})';
}

abstract interface class IdentityRepository {
  Future<void> submit({
    required DocumentType documentType,
    required List<int> document,
    required List<int> selfie,
  });
}
