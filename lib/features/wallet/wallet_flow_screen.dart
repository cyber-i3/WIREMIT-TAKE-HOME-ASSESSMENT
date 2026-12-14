import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/dependencies.dart';
import '../../core/format/formatters.dart';
import '../../domain/models.dart';
import '../account/account_status_cubit.dart';
import '../dashboard/dashboard_cubit.dart';
import 'wallet_flow_cubit.dart';

/// Flow A after "Add to wallet": screen 3, adding, Card added, or failure.
class WalletFlowScreen extends StatelessWidget {
  const WalletFlowScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final deps = context.read<AppDependencies>();
    final card = context.read<DashboardCubit>().state.data!.card;
    final account = context.read<AccountStatusCubit>();
    return BlocProvider(
      create: (_) => WalletFlowCubit(
        provisioner: deps.walletProvisioner,
        cardId: card.id,
        onAdded: account.setWallet,
      )..start(),
      child: _WalletFlowView(
        card: card,
        wallet: walletName(deps.walletProvisioner.platform),
      ),
    );
  }
}

class _WalletFlowView extends StatefulWidget {
  const _WalletFlowView({required this.card, required this.wallet});

  final PaymentCard card;
  final String wallet;

  @override
  State<_WalletFlowView> createState() => _WalletFlowViewState();
}

class _WalletFlowViewState extends State<_WalletFlowView> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WalletFlowCubit, WalletFlowState>(
      listenWhen: (before, after) =>
          before.step != after.step || before.code != after.code,
      listener: (context, state) {
        // Keep the boxes in sync when the cubit clears a wrong code.
        if (state.code.isEmpty && _code.text.isNotEmpty) _code.clear();
        if (state.step == WalletStep.added) {
          HapticFeedback.mediumImpact();
          SemanticsService.sendAnnouncement(
            View.of(context),
            'Card added to ${widget.wallet}',
            TextDirection.ltr,
          );
        }
      },
      builder: (context, state) {
        final body = switch (state.step) {
          WalletStep.checking => const _Busy(text: 'Checking your card…'),
          WalletStep.enterCode || WalletStep.verifying => _ConfirmBody(
            card: widget.card,
            wallet: widget.wallet,
            controller: _code,
            state: state,
          ),
          WalletStep.adding => _Busy(
            text: 'Adding your card to ${widget.wallet}…',
          ),
          WalletStep.added => _AddedBody(
            card: widget.card,
            wallet: widget.wallet,
          ),
          WalletStep.failed => _FailedBody(
            failure: state.failure!,
            wallet: widget.wallet,
          ),
        };
        final busy =
            state.step == WalletStep.adding ||
            state.step == WalletStep.verifying;
        return PopScope(
          // Don't let the customer back out half way through adding.
          canPop: !busy,
          child: Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading:
                  state.step != WalletStep.added && !busy,
              title: Text('Add to ${widget.wallet}'),
            ),
            body: SafeArea(
              child: AnimatedSwitcher(
                duration: WmMotion.of(context),
                switchInCurve: WmMotion.curve,
                child: KeyedSubtree(
                  key: ValueKey(
                    state.step == WalletStep.verifying
                        ? WalletStep.enterCode
                        : state.step,
                  ),
                  child: body,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CardSummary extends StatelessWidget {
  const _CardSummary({required this.card});

  final PaymentCard card;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: BorderRadius.circular(WmRadius.card),
      ),
      child: WmListRow(
        horizontalPadding: WmSpacing.lg,
        leading: const WmCardThumbnail(),
        title: 'Wiremit Visa ${maskCardNumber(card.last4)}',
        subtitle: '${card.holderName} · Expires ${formatExpiry(card)}',
      ),
    );
  }
}

/// Screen 3: "Confirm it's you".
class _ConfirmBody extends StatelessWidget {
  const _ConfirmBody({
    required this.card,
    required this.wallet,
    required this.controller,
    required this.state,
  });

  final PaymentCard card;
  final String wallet;
  final TextEditingController controller;
  final WalletFlowState state;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final cubit = context.read<WalletFlowCubit>();
    final verifying = state.step == WalletStep.verifying;
    final resend = state.resendIn;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(WmSpacing.screen),
            children: [
              _CardSummary(card: card),
              const SizedBox(height: WmSpacing.xl),
              Semantics(
                header: true,
                child: Text(
                  'Confirm it’s you',
                  style: WmTypography.title.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: WmSpacing.xs),
              Text(
                'We sent a 6-digit code to ${state.phone}.',
                style: WmTypography.body.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: WmSpacing.xl),
              WmCodeInput(
                controller: controller,
                autofocus: true,
                enabled: !verifying,
                onChanged: cubit.codeChanged,
                errorText: state.codeError,
                semanticLabel: 'Code we sent to ${state.phone}',
              ),
              const SizedBox(height: WmSpacing.sm),
              Center(
                child: resend > 0
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: WmSpacing.md,
                        ),
                        child: Text(
                          'Resend code in 0:${resend.toString().padLeft(2, '0')}',
                          style: WmTypography.caption.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      )
                    : WmButton(
                        label: 'Resend code',
                        variant: WmButtonVariant.text,
                        expand: false,
                        onPressed: cubit.resend,
                      ),
              ),
              const SizedBox(height: WmSpacing.md),
              MergeSemantics(
                child: Row(
                  children: [
                    Checkbox(
                      value: state.termsAccepted,
                      onChanged: verifying
                          ? null
                          : (value) => cubit.termsChanged(value ?? false),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: verifying
                            ? null
                            : () => cubit.termsChanged(!state.termsAccepted),
                        child: Text.rich(
                          TextSpan(
                            text: 'I agree to the ',
                            children: [
                              TextSpan(
                                text: 'card terms for digital wallets',
                                style: TextStyle(
                                  color: c.primaryText,
                                  decoration: TextDecoration.underline,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          style: WmTypography.caption.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            WmSpacing.screen,
            0,
            WmSpacing.screen,
            WmSpacing.lg,
          ),
          child: Column(
            children: [
              WmButton(
                label: 'Verify and add card',
                isLoading: verifying,
                onPressed: state.canSubmit ? cubit.submit : null,
              ),
              const SizedBox(height: WmSpacing.xs),
              WmButton(
                label: 'Cancel',
                variant: WmButtonVariant.text,
                onPressed: verifying ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Busy extends StatelessWidget {
  const _Busy({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(WmSpacing.screen),
        child: Semantics(
          liveRegion: true,
          label: text,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox.square(
                dimension: 40,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(height: WmSpacing.xl),
              ExcludeSemantics(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: WmTypography.heading.copyWith(
                    color: context.wmColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Outcome layout shared by "Card added" and the failures: a big round
/// icon, a title, a short explanation and one clear next step.
class _Outcome extends StatelessWidget {
  const _Outcome({
    required this.glyph,
    required this.positive,
    required this.title,
    required this.message,
    required this.action,
    this.extra,
  });

  final WmIconGlyph glyph;
  final bool positive;
  final String title;
  final String message;
  final Widget action;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(WmSpacing.screen),
            children: [
              const SizedBox(height: WmSpacing.xl),
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: positive ? c.successSurface : c.errorSurface,
                    shape: BoxShape.circle,
                  ),
                  child: WmIcon(
                    glyph,
                    size: 36,
                    color: positive ? c.success : c.error,
                  ),
                ),
              ),
              const SizedBox(height: WmSpacing.xl),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: WmTypography.title.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: WmSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: WmTypography.body.copyWith(color: c.textSecondary),
              ),
              if (extra != null) ...[
                const SizedBox(height: WmSpacing.xl),
                extra!,
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            WmSpacing.screen,
            0,
            WmSpacing.screen,
            WmSpacing.lg,
          ),
          child: action,
        ),
      ],
    );
  }
}

/// "Card added" (not in the wireframes).
class _AddedBody extends StatelessWidget {
  const _AddedBody({required this.card, required this.wallet});

  final PaymentCard card;
  final String wallet;

  @override
  Widget build(BuildContext context) {
    return _Outcome(
      glyph: WmIconGlyph.check,
      positive: true,
      title: 'Card added to $wallet',
      message:
          'You can now pay with your phone wherever contactless payments '
          'are accepted. Your card number on the phone is different from '
          'the one on your card, so your real number is never shared.',
      extra: WmCardTile(
        number: maskCardNumber(card.last4, full: true),
        expiry: formatExpiry(card),
        holderName: card.holderName,
        badge: 'In $wallet',
        semanticLabel: 'Wiremit Visa card ending ${card.last4}',
      ),
      action: WmButton(
        label: 'Done',
        onPressed: () =>
            Navigator.of(context).popUntil((route) => route.isFirst),
      ),
    );
  }
}

class _FailedBody extends StatelessWidget {
  const _FailedBody({required this.failure, required this.wallet});

  final WalletFailure failure;
  final String wallet;

  @override
  Widget build(BuildContext context) {
    final (title, message) = switch (failure) {
      WalletFailure.notEligible => (
        'This card can’t be added yet',
        'Your card isn’t eligible for $wallet right now. You can still use '
            'it for online payments. Contact us if you think this is wrong.',
      ),
      WalletFailure.tooManyAttempts => (
        'Too many incorrect codes',
        'To keep your card safe we’ve stopped adding it for now. Wait 30 '
            'minutes and try again, or contact us for help.',
      ),
    };
    return _Outcome(
      glyph: WmIconGlyph.alert,
      positive: false,
      title: title,
      message: message,
      action: WmButton(
        label: 'Back to card',
        onPressed: () => Navigator.of(context).pop(),
      ),
    );
  }
}
