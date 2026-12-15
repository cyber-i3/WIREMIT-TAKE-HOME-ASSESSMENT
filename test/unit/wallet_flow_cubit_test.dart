import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/core/debug/debug_flags.dart';
import 'package:wiremit/data/mock_wallet_provisioner.dart';
import 'package:wiremit/domain/models.dart';
import 'package:wiremit/features/wallet/wallet_flow_cubit.dart';

void main() {
  late DebugFlags flags;
  late WalletFlowCubit cubit;
  WalletStatus? saved;

  setUp(() {
    flags = DebugFlags();
    saved = null;
    cubit = WalletFlowCubit(
      provisioner: MockWalletProvisioner(flags: flags, delay: Duration.zero),
      cardId: 'card_0001',
      onAdded: (status) async => saved = status,
    );
  });

  tearDown(() => cubit.close());

  Future<void> enter(String code) async {
    cubit.codeChanged(code);
    await cubit.submit();
  }

  test('asks for a code once the card is eligible', () async {
    await cubit.start();
    expect(cubit.state.step, WalletStep.enterCode);
    expect(cubit.state.phone, '+263 77 *** 4567');
    expect(cubit.state.resendIn, WalletFlowCubit.resendSeconds);
  });

  test(
    'a card that is not eligible goes straight to the failure screen',
    () async {
      flags.cardNotEligible = true;
      await cubit.start();
      expect(cubit.state.step, WalletStep.failed);
      expect(cubit.state.failure, WalletFailure.notEligible);
    },
  );

  test('cannot submit until the terms are accepted', () async {
    await cubit.start();
    cubit.codeChanged('123456');
    expect(cubit.state.canSubmit, isFalse);
    cubit.termsChanged(true);
    expect(cubit.state.canSubmit, isTrue);
  });

  test('a good code adds the card and saves the wallet', () async {
    await cubit.start();
    cubit.termsChanged(true);
    await enter('123456');
    expect(cubit.state.step, WalletStep.added);
    // Tests run as Android, so the mock picks Google Wallet.
    expect(saved, WalletStatus.googleWallet);
  });

  test('000000 is rejected and counts down the tries', () async {
    await cubit.start();
    cubit.termsChanged(true);

    await enter('000000');
    expect(cubit.state.step, WalletStep.enterCode);
    expect(cubit.state.attemptsLeft, 2);
    expect(cubit.state.code, isEmpty);
    expect(cubit.state.codeError, 'That code didn’t work. 2 tries left.');

    await enter('000000');
    expect(cubit.state.codeError, 'That code didn’t work. 1 try left.');
  });

  test('three wrong codes lock the flow', () async {
    await cubit.start();
    cubit.termsChanged(true);
    for (var i = 0; i < WalletFlowCubit.maxAttempts; i++) {
      await enter('000000');
    }
    expect(cubit.state.step, WalletStep.failed);
    expect(cubit.state.failure, WalletFailure.tooManyAttempts);
    expect(cubit.state.attemptsLeft, 0);
    expect(saved, isNull);
  });

  test('resend is blocked while the timer runs', () async {
    await cubit.start();
    cubit.codeChanged('12');
    await cubit.resend();
    expect(cubit.state.code, '12');
  });
}
