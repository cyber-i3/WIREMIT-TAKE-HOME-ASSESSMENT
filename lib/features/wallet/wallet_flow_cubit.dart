import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/validation/validators.dart';
import '../../domain/models.dart';
import '../../domain/repositories.dart';

enum WalletStep { checking, enterCode, verifying, adding, added, failed }

enum WalletFailure { notEligible, tooManyAttempts }

@immutable
class WalletFlowState {
  const WalletFlowState({
    this.step = WalletStep.checking,
    this.phone = '',
    this.code = '',
    this.termsAccepted = false,
    this.attemptsLeft = WalletFlowCubit.maxAttempts,
    this.resendIn = 0,
    this.codeError,
    this.failure,
  });

  final WalletStep step;
  final String phone;
  final String code;
  final bool termsAccepted;
  final int attemptsLeft;

  /// Seconds until "Resend code" is allowed.
  final int resendIn;
  final String? codeError;
  final WalletFailure? failure;

  bool get canSubmit =>
      step == WalletStep.enterCode && termsAccepted && isValidOneTimeCode(code);

  WalletFlowState copyWith({
    WalletStep? step,
    String? phone,
    String? code,
    bool? termsAccepted,
    int? attemptsLeft,
    int? resendIn,
    String? codeError,
    WalletFailure? failure,
  }) => WalletFlowState(
    step: step ?? this.step,
    phone: phone ?? this.phone,
    code: code ?? this.code,
    termsAccepted: termsAccepted ?? this.termsAccepted,
    attemptsLeft: attemptsLeft ?? this.attemptsLeft,
    resendIn: resendIn ?? this.resendIn,
    codeError: codeError,
    failure: failure ?? this.failure,
  );
}

/// Flow A from "Add to wallet" to "Card added".
class WalletFlowCubit extends Cubit<WalletFlowState> {
  WalletFlowCubit({
    required this.provisioner,
    required this.cardId,
    required this.onAdded,
  }) : super(const WalletFlowState());

  static const maxAttempts = 3;
  static const resendSeconds = 45;

  final WalletProvisioner provisioner;
  final String cardId;

  /// Updates the saved wallet status once the card is in the wallet.
  final Future<void> Function(WalletStatus status) onAdded;
  Timer? _timer;

  Future<void> start() async {
    try {
      await provisioner.checkEligibility(cardId);
    } on WalletException {
      emit(
        state.copyWith(
          step: WalletStep.failed,
          failure: WalletFailure.notEligible,
        ),
      );
      return;
    }
    final phone = await provisioner.sendCode();
    emit(state.copyWith(step: WalletStep.enterCode, phone: phone));
    _startResendTimer();
  }

  void codeChanged(String code) => emit(state.copyWith(code: code));

  void termsChanged(bool accepted) =>
      emit(state.copyWith(termsAccepted: accepted, codeError: state.codeError));

  Future<void> resend() async {
    if (state.resendIn > 0) return;
    await provisioner.sendCode();
    emit(state.copyWith(code: ''));
    _startResendTimer();
  }

  Future<void> submit() async {
    if (!state.canSubmit) return;
    emit(state.copyWith(step: WalletStep.verifying));
    try {
      await provisioner.verifyCode(state.code);
    } on WalletException {
      final left = state.attemptsLeft - 1;
      if (left == 0) {
        _timer?.cancel();
        emit(
          state.copyWith(
            step: WalletStep.failed,
            attemptsLeft: 0,
            failure: WalletFailure.tooManyAttempts,
          ),
        );
      } else {
        emit(
          state.copyWith(
            step: WalletStep.enterCode,
            attemptsLeft: left,
            code: '',
            codeError:
                'That code didn’t work. $left ${left == 1 ? 'try' : 'tries'} left.',
          ),
        );
      }
      return;
    }
    _timer?.cancel();
    emit(state.copyWith(step: WalletStep.adding));
    await provisioner.addCard(cardId);
    await onAdded(
      provisioner.platform == WalletPlatform.apple
          ? WalletStatus.appleWallet
          : WalletStatus.googleWallet,
    );
    emit(state.copyWith(step: WalletStep.added));
  }

  void _startResendTimer() {
    _timer?.cancel();
    emit(state.copyWith(resendIn: resendSeconds, codeError: state.codeError));
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = state.resendIn - 1;
      if (left <= 0) timer.cancel();
      emit(
        state.copyWith(
          resendIn: left < 0 ? 0 : left,
          codeError: state.codeError,
        ),
      );
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
