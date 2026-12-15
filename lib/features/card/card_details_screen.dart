import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/dependencies.dart';
import '../../app/routes.dart';
import '../../core/format/formatters.dart';
import '../../domain/models.dart';
import '../account/account_status_cubit.dart';
import '../dashboard/dashboard_cubit.dart';
import 'card_details_cubit.dart';

/// Screen 2. Used as the Cards tab and as a pushed screen from the dashboard.
class CardDetailsScreen extends StatelessWidget {
  const CardDetailsScreen({super.key, this.isTab = false});

  final bool isTab;

  @override
  Widget build(BuildContext context) {
    final card = context.select((DashboardCubit c) => c.state.data?.card);
    if (card == null) {
      return Scaffold(
        appBar: AppBar(title: const WmScreenTitle('Your card')),
        body: const Padding(
          padding: EdgeInsets.all(WmSpacing.screen),
          child: WmSkeleton(height: 200, radius: WmRadius.card),
        ),
      );
    }
    final deps = context.read<AppDependencies>();
    return BlocProvider(
      create: (_) => CardDetailsCubit(
        repository: deps.cardRepository,
        authenticator: deps.authenticator,
        cardId: card.id,
      ),
      child: _CardDetailsView(card: card, isTab: isTab),
    );
  }
}

class _CardDetailsView extends StatefulWidget {
  const _CardDetailsView({required this.card, required this.isTab});

  final PaymentCard card;
  final bool isTab;

  @override
  State<_CardDetailsView> createState() => _CardDetailsViewState();
}

class _CardDetailsViewState extends State<_CardDetailsView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Hide the card number as soon as the app leaves the foreground, so it
    // isn't left showing in the app switcher.
    _lifecycle = AppLifecycleListener(onInactive: _hide, onHide: _hide);
  }

  void _hide() => context.read<CardDetailsCubit>().hide();

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final c = context.wmColors;
    final account = context.watch<AccountStatusCubit>().state;
    final wallet = context.read<AppDependencies>().walletProvisioner.platform;

    return BlocConsumer<CardDetailsCubit, CardDetailsState>(
      listenWhen: (_, state) => state.message != null,
      listener: (context, state) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.message!))),
      builder: (context, state) {
        final cubit = context.read<CardDetailsCubit>();
        final secrets = state.secrets;

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: !widget.isTab,
            title: const WmScreenTitle('Your card'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(WmSpacing.screen),
            children: [
              WmCardTile(
                number:
                    secrets?.number ?? maskCardNumber(card.last4, full: true),
                cvv: secrets?.cvv,
                expiry: formatExpiry(card),
                holderName: card.holderName,
                badge: account.isInWallet
                    ? walletStatusLabel(account.wallet)
                    : null,
                semanticLabel: secrets == null
                    ? 'Wiremit Visa card ending ${card.last4}, '
                          'expires ${formatExpiry(card)}'
                    : 'Card details shown. Number ${secrets.number}, '
                          'CVV ${secrets.cvv}, expires ${formatExpiry(card)}',
              ),
              if (state.isRevealed)
                Padding(
                  padding: const EdgeInsets.only(top: WmSpacing.sm),
                  child: Text(
                    'Hiding in ${state.secondsLeft}s',
                    textAlign: TextAlign.center,
                    style: WmTypography.caption.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ),
              const SizedBox(height: WmSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Action(
                    glyph: WmIconGlyph.snowflake,
                    label: state.frozen ? 'Unfreeze' : 'Freeze',
                    onPressed: cubit.toggleFrozen,
                  ),
                  _Action(
                    glyph: state.isRevealed
                        ? WmIconGlyph.eyeOff
                        : WmIconGlyph.eye,
                    label: state.isRevealed ? 'Hide details' : 'Show details',
                    onPressed: state.revealing
                        ? null
                        : state.isRevealed
                        ? cubit.hide
                        : cubit.reveal,
                  ),
                  _Action(
                    glyph: WmIconGlyph.gauge,
                    label: 'Limits',
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Card limits aren’t part of this demo.'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: WmSpacing.xl),
              if (account.isInWallet)
                _InWalletNote(label: walletStatusLabel(account.wallet))
              else
                WmWalletButton(
                  type: wallet == WalletPlatform.apple
                      ? WmWalletType.apple
                      : WmWalletType.google,
                  onPressed: state.frozen
                      ? null
                      : () => Navigator.of(
                          context,
                        ).pushNamed(AppRoutes.walletConfirm),
                ),
              const SizedBox(height: WmSpacing.xl),
              Text(
                'CARD',
                style: WmTypography.caption.copyWith(
                  color: c.textSecondary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
              _SettingRow(
                label: 'Status',
                trailing: state.frozen
                    ? const WmStatusChip(
                        WmChipStatus.cancelled,
                        label: 'Frozen',
                      )
                    : const WmStatusChip(WmChipStatus.active),
              ),
              _SwitchRow(
                label: 'Contactless payments',
                value: state.contactless,
                onChanged: cubit.setContactless,
              ),
              _SwitchRow(
                label: 'Online payments',
                value: state.online,
                onChanged: cubit.setOnline,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.glyph,
    required this.label,
    required this.onPressed,
  });

  final WmIconGlyph glyph;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MergeSemantics(
        child: Column(
          children: [
            WmIconButton(
              glyph: glyph,
              semanticLabel: label,
              filled: true,
              onPressed: onPressed,
            ),
            const SizedBox(height: WmSpacing.xs),
            ExcludeSemantics(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: WmTypography.caption.copyWith(
                  color: context.wmColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InWalletNote extends StatelessWidget {
  const _InWalletNote({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Container(
      padding: const EdgeInsets.all(WmSpacing.lg),
      decoration: BoxDecoration(
        color: c.successSurface,
        borderRadius: BorderRadius.circular(WmRadius.card),
      ),
      child: Row(
        children: [
          WmIcon(WmIconGlyph.check, color: c.success),
          const SizedBox(width: WmSpacing.md),
          Expanded(
            child: Text(
              '$label. You can pay with your phone.',
              style: WmTypography.body.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.label, required this.trailing});

  final String label;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: WmSizes.minTouchTarget),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: WmTypography.body.copyWith(
                color: context.wmColors.textPrimary,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: _SettingRow(
        label: label,
        trailing: Switch(value: value, onChanged: onChanged),
      ),
    );
  }
}
