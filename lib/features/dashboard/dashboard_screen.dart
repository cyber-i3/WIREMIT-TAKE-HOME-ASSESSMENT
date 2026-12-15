import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/routes.dart';
import '../../core/format/formatters.dart';
import '../../domain/models.dart';
import '../account/account_status_cubit.dart';
import '../activity/activity_row.dart';
import '../identity/identity_flow_cubit.dart';
import 'dashboard_cubit.dart';

/// Screen 1.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onSeeAllActivity,
    required this.onOpenProfile,
  });

  final VoidCallback onSeeAllActivity;
  final VoidCallback onOpenProfile;

  static const _recentCount = 5;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DashboardCubit, DashboardState>(
      listenWhen: (_, state) => state.refreshFailed,
      listener: (context, _) => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Couldn't refresh. Showing your last update."),
        ),
      ),
      builder: (context, state) {
        final data = state.data;
        if (state.status == LoadStatus.failure) {
          return _DashboardError(onRetry: context.read<DashboardCubit>().load);
        }
        if (data == null) return const _DashboardSkeleton();

        final account = context.watch<AccountStatusCubit>().state;
        final now = DateTime.now();
        return RefreshIndicator(
          onRefresh: context.read<DashboardCubit>().refresh,
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: WmSpacing.lg),
            children: [
              _Padded(
                child: _Header(
                  customer: data.customer,
                  now: now,
                  onProfile: onOpenProfile,
                ),
              ),
              const SizedBox(height: WmSpacing.xl),
              _Padded(
                child: _BalanceCard(
                  balance: data.balance,
                  hidden: state.balanceHidden,
                  loadedAt: state.loadedAt ?? now,
                  now: now,
                  onToggle: context.read<DashboardCubit>().toggleBalance,
                ),
              ),
              const SizedBox(height: WmSpacing.lg),
              _Padded(child: _IdentityPrompt(status: account.identity)),
              const SizedBox(height: WmSpacing.xl),
              _Padded(
                child: _SectionHeader(
                  title: 'Your card',
                  action: 'Manage',
                  onAction: () =>
                      Navigator.of(context).pushNamed(AppRoutes.cardDetails),
                ),
              ),
              _CardRow(card: data.card, wallet: account.wallet),
              const SizedBox(height: WmSpacing.lg),
              _Padded(
                child: _SectionHeader(
                  title: 'Recent activity',
                  action: 'See all',
                  onAction: onSeeAllActivity,
                ),
              ),
              if (data.activity.isEmpty)
                const _Padded(child: _EmptyActivity())
              else
                for (final activity in data.activity.take(_recentCount))
                  ActivityRow(activity: activity, now: now),
            ],
          ),
        );
      },
    );
  }
}

class _Padded extends StatelessWidget {
  const _Padded({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: WmSpacing.screen),
    child: child,
  );
}

class _Header extends StatelessWidget {
  const _Header({
    required this.customer,
    required this.now,
    required this.onProfile,
  });

  final Customer customer;
  final DateTime now;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return Row(
      children: [
        WmAvatar(initials: initials(customer.fullName)),
        const SizedBox(width: WmSpacing.md),
        Expanded(
          child: Semantics(
            header: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting(now),
                  style: WmTypography.caption.copyWith(color: c.textSecondary),
                ),
                Text(
                  customer.firstName,
                  style: WmTypography.heading.copyWith(color: c.textPrimary),
                ),
              ],
            ),
          ),
        ),
        WmIconButton(
          glyph: WmIconGlyph.settings,
          semanticLabel: 'Profile and settings',
          onPressed: onProfile,
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.balance,
    required this.hidden,
    required this.loadedAt,
    required this.now,
    required this.onToggle,
  });

  final Money balance;
  final bool hidden;
  final DateTime loadedAt;
  final DateTime now;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final minutes = now.difference(loadedAt).inMinutes;
    final updated = minutes < 1
        ? 'Updated just now'
        : 'Updated $minutes min ago';

    return Container(
      padding: const EdgeInsets.fromLTRB(
        WmSpacing.lg,
        WmSpacing.sm,
        WmSpacing.xs,
        WmSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: BorderRadius.circular(WmRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Available balance',
                  style: WmTypography.caption.copyWith(color: c.textSecondary),
                ),
              ),
              WmIconButton(
                glyph: hidden ? WmIconGlyph.eye : WmIconGlyph.eyeOff,
                semanticLabel: hidden ? 'Show balance' : 'Hide balance',
                onPressed: onToggle,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: WmSpacing.md),
            child: WmAmountDisplay(
              text: formatMoney(balance),
              semanticLabel: 'Available balance, ${moneySemantics(balance)}',
              hidden: hidden,
            ),
          ),
          const SizedBox(height: WmSpacing.xs),
          Text(
            updated,
            style: WmTypography.caption.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _IdentityPrompt extends StatelessWidget {
  const _IdentityPrompt({required this.status});

  final IdentityStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final (text, trailing) = switch (status) {
      IdentityStatus.notStarted => (
        'Verify your identity to unlock your card',
        WmButton(
          label: 'Start',
          variant: WmButtonVariant.text,
          expand: false,
          onPressed: () {
            context.read<IdentityFlowCubit>().start();
            Navigator.of(context).pushNamed(AppRoutes.identityDocument);
          },
        ),
      ),
      IdentityStatus.inReview => (
        "We're checking your documents",
        const WmStatusChip(WmChipStatus.pending, label: 'In review'),
      ),
      IdentityStatus.verified => (
        'Your identity is verified',
        const WmStatusChip(WmChipStatus.active, label: 'Verified'),
      ),
    };

    final stacked = MediaQuery.textScalerOf(context).scale(1) >= 1.4;
    final box = Container(
      padding: const EdgeInsets.only(left: WmSpacing.lg, right: WmSpacing.sm),
      constraints: const BoxConstraints(minHeight: 64),
      decoration: stacked
          ? null
          : BoxDecoration(
              border: Border.all(color: c.border),
              borderRadius: BorderRadius.circular(WmRadius.card),
            ),
      child: Row(
        children: [
          WmIcon(WmIconGlyph.lock, color: c.textPrimary),
          const SizedBox(width: WmSpacing.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: WmSpacing.md),
              child: Text(
                text,
                style: WmTypography.body.copyWith(color: c.textPrimary),
              ),
            ),
          ),
          if (!stacked) ...[const SizedBox(width: WmSpacing.sm), trailing],
        ],
      ),
    );
    if (!stacked) return box;
    // Large text: the action goes under the message instead of squeezing it.
    return Container(
      padding: const EdgeInsets.only(bottom: WmSpacing.sm),
      decoration: BoxDecoration(
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(WmRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          box,
          Padding(
            padding: const EdgeInsets.only(left: WmSpacing.lg),
            child: trailing,
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: WmTypography.heading.copyWith(
                color: context.wmColors.textPrimary,
              ),
            ),
          ),
        ),
        WmButton(
          label: action,
          variant: WmButtonVariant.text,
          expand: false,
          onPressed: onAction,
        ),
      ],
    );
  }
}

class _CardRow extends StatelessWidget {
  const _CardRow({required this.card, required this.wallet});

  final PaymentCard card;
  final WalletStatus wallet;

  @override
  Widget build(BuildContext context) {
    final walletLabel = walletStatusLabel(wallet);
    return WmListRow(
      leading: const WmCardThumbnail(),
      title: 'Wiremit Visa',
      subtitle: maskCardNumber(card.last4),
      semanticLabel: 'Wiremit Visa card ending ${card.last4}, $walletLabel',
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.cardDetails),
      trailing: WmStatusChip(
        wallet == WalletStatus.notAdded
            ? WmChipStatus.cancelled
            : WmChipStatus.active,
        label: walletLabel,
      ),
    );
  }
}

class _EmptyActivity extends StatelessWidget {
  const _EmptyActivity();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WmSpacing.xl),
      child: Text(
        'No activity yet. Money you send and receive will show here.',
        style: WmTypography.body.copyWith(
          color: context.wmColors.textSecondary,
        ),
      ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading your account',
      liveRegion: true,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(WmSpacing.screen),
        children: const [
          Row(
            children: [
              WmSkeleton(width: 40, height: 40, radius: WmRadius.pill),
              SizedBox(width: WmSpacing.md),
              Align(
                alignment: Alignment.centerLeft,
                child: WmSkeleton(width: 120, height: 32),
              ),
            ],
          ),
          SizedBox(height: WmSpacing.xl),
          WmSkeleton(height: 132, radius: WmRadius.card),
          SizedBox(height: WmSpacing.lg),
          WmSkeleton(height: 64, radius: WmRadius.card),
          SizedBox(height: WmSpacing.xl),
          Align(
            alignment: Alignment.centerLeft,
            child: WmSkeleton(width: 100, height: 20),
          ),
          SizedBox(height: WmSpacing.md),
          WmSkeleton(height: 48),
          SizedBox(height: WmSpacing.xl),
          Align(
            alignment: Alignment.centerLeft,
            child: WmSkeleton(width: 140, height: 20),
          ),
          SizedBox(height: WmSpacing.md),
          WmSkeleton(height: 48),
          SizedBox(height: WmSpacing.md),
          WmSkeleton(height: 48),
          SizedBox(height: WmSpacing.md),
          WmSkeleton(height: 48),
        ],
      ),
    );
  }
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    return ListView(
      padding: const EdgeInsets.all(WmSpacing.screen),
      children: [
        const SizedBox(height: WmSpacing.xxl * 2),
        Center(
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.errorSurface,
              shape: BoxShape.circle,
            ),
            child: WmIcon(WmIconGlyph.alert, color: c.error, size: 32),
          ),
        ),
        const SizedBox(height: WmSpacing.xl),
        Semantics(
          liveRegion: true,
          child: Text(
            "We couldn't load your account",
            textAlign: TextAlign.center,
            style: WmTypography.title.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: WmSpacing.sm),
        Text(
          'Your money is safe. Check your connection and try again.',
          textAlign: TextAlign.center,
          style: WmTypography.body.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: WmSpacing.xl),
        WmButton(
          label: 'Try again',
          icon: WmIconGlyph.refresh,
          onPressed: onRetry,
        ),
      ],
    );
  }
}
