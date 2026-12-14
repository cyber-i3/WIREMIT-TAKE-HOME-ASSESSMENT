import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/storage/key_value_store.dart';
import '../../domain/models.dart';

@immutable
class AccountStatus {
  const AccountStatus({required this.wallet, required this.identity});

  final WalletStatus wallet;
  final IdentityStatus identity;

  bool get isInWallet => wallet != WalletStatus.notAdded;

  AccountStatus copyWith({WalletStatus? wallet, IdentityStatus? identity}) =>
      AccountStatus(
        wallet: wallet ?? this.wallet,
        identity: identity ?? this.identity,
      );
}

/// Wallet and identity status. Flows A and B update it, the dashboard and
/// card screens read it. Saved so it survives a restart.
class AccountStatusCubit extends Cubit<AccountStatus> {
  AccountStatusCubit(this._store)
    : super(
        AccountStatus(
          wallet:
              _decode(WalletStatus.values, _store.read(_walletKey)) ??
              WalletStatus.notAdded,
          identity:
              _decode(IdentityStatus.values, _store.read(_identityKey)) ??
              IdentityStatus.notStarted,
        ),
      );

  static const _walletKey = 'wallet_status';
  static const _identityKey = 'identity_status';

  final KeyValueStore _store;

  Future<void> setWallet(WalletStatus wallet) async {
    emit(state.copyWith(wallet: wallet));
    await _store.write(_walletKey, wallet.name);
  }

  Future<void> setIdentity(IdentityStatus identity) async {
    emit(state.copyWith(identity: identity));
    await _store.write(_identityKey, identity.name);
  }

  static T? _decode<T extends Enum>(List<T> values, String? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
