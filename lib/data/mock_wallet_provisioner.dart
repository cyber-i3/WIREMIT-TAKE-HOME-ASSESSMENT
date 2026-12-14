import 'package:flutter/foundation.dart';

import '../core/debug/debug_flags.dart';
import '../domain/models.dart';
import '../domain/repositories.dart';

/// Pretend provisioning: any 6-digit code works except 000000.
class MockWalletProvisioner implements WalletProvisioner {
  MockWalletProvisioner({
    required this.flags,
    this.delay = const Duration(milliseconds: 800),
  });

  final DebugFlags flags;
  final Duration delay;

  static const failingCode = '000000';

  @override
  WalletPlatform get platform => defaultTargetPlatform == TargetPlatform.iOS
      ? WalletPlatform.apple
      : WalletPlatform.google;

  @override
  Future<void> checkEligibility(String cardId) async {
    await Future<void>.delayed(delay);
    if (flags.cardNotEligible) {
      throw const WalletException(WalletError.notEligible);
    }
  }

  @override
  Future<String> sendCode() async {
    await Future<void>.delayed(delay);
    return '+263 77 *** 4567';
  }

  @override
  Future<void> verifyCode(String code) async {
    await Future<void>.delayed(delay);
    if (code == failingCode) throw const WalletException(WalletError.wrongCode);
  }

  @override
  Future<void> addCard(String cardId) async {
    // Adding to a wallet takes a moment on real devices too.
    await Future<void>.delayed(delay * 3);
  }
}
