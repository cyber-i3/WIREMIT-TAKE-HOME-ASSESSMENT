import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/auth/authenticator.dart';
import '../../domain/models.dart';
import '../../domain/repositories.dart';

@immutable
class CardDetailsState {
  const CardDetailsState({
    this.secrets,
    this.secondsLeft = 0,
    this.revealing = false,
    this.message,
    this.frozen = false,
    this.contactless = true,
    this.online = true,
  });

  /// Only set while details are showing.
  final CardSecrets? secrets;
  final int secondsLeft;
  final bool revealing;

  /// One-off message for a snack bar, e.g. when authentication fails.
  final String? message;
  final bool frozen;
  final bool contactless;
  final bool online;

  bool get isRevealed => secrets != null;

  CardDetailsState copyWith({
    CardSecrets? Function()? secrets,
    int? secondsLeft,
    bool? revealing,
    String? message,
    bool? frozen,
    bool? contactless,
    bool? online,
  }) => CardDetailsState(
    secrets: secrets != null ? secrets() : this.secrets,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    revealing: revealing ?? this.revealing,
    message: message,
    frozen: frozen ?? this.frozen,
    contactless: contactless ?? this.contactless,
    online: online ?? this.online,
  );
}

class CardDetailsCubit extends Cubit<CardDetailsState> {
  CardDetailsCubit({
    required this.repository,
    required this.authenticator,
    required this.cardId,
  }) : super(const CardDetailsState());

  static const revealDuration = 30;

  final CardRepository repository;
  final Authenticator authenticator;
  final String cardId;
  Timer? _timer;

  Future<void> reveal() async {
    if (state.revealing || state.isRevealed) return;
    emit(state.copyWith(revealing: true));
    final result = await authenticator.authenticate(
      'Confirm it’s you to see your card details',
    );
    if (result != AuthResult.success) {
      emit(state.copyWith(revealing: false, message: _messageFor(result)));
      return;
    }
    final secrets = await repository.revealDetails(cardId);
    emit(
      state.copyWith(
        secrets: () => secrets,
        secondsLeft: revealDuration,
        revealing: false,
      ),
    );
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final left = state.secondsLeft - 1;
    if (left <= 0) {
      hide();
    } else {
      emit(state.copyWith(secondsLeft: left));
    }
  }

  /// Also called when the app goes to the background.
  void hide() {
    _timer?.cancel();
    if (state.isRevealed) {
      emit(state.copyWith(secrets: () => null, secondsLeft: 0));
    }
  }

  void toggleFrozen() => emit(state.copyWith(frozen: !state.frozen));

  void setContactless(bool value) => emit(state.copyWith(contactless: value));

  void setOnline(bool value) => emit(state.copyWith(online: value));

  static String? _messageFor(AuthResult result) => switch (result) {
    AuthResult.success || AuthResult.cancelled => null,
    AuthResult.unavailable =>
      'Set up a screen lock (PIN or fingerprint) to see card details.',
    AuthResult.lockedOut =>
      'Too many attempts. Unlock your phone, then try again.',
  };

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
