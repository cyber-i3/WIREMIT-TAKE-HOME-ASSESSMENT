import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/format/formatters.dart';
import '../../domain/models.dart';

class ActivityRow extends StatelessWidget {
  const ActivityRow({super.key, required this.activity, required this.now});

  final Activity activity;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final incoming = !activity.amount.isNegative;
    final amount = formatMoney(activity.amount);
    final shownAmount = incoming ? '+$amount' : amount;
    final date = formatActivityDate(activity.occurredAt, now: now);
    final status = chipStatusFor(activity.status);

    return WmListRow(
      leading: _leading(activity),
      title: activity.title,
      subtitle: date,
      semanticLabel:
          '${activity.title}, ${_kindLabel(activity.kind)}, '
          '${moneySemantics(activity.amount)}, ${status.name}, $date',
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          WmAmountDisplay(
            text: shownAmount,
            semanticLabel: '',
            style: WmTypography.body.copyWith(fontWeight: FontWeight.w500),
            color: incoming ? c.success : c.textPrimary,
          ),
          const SizedBox(height: WmSpacing.xs),
          WmStatusChip(status),
        ],
      ),
    );
  }

  Widget _leading(Activity activity) => switch (activity.kind) {
    ActivityKind.sent ||
    ActivityKind.received => WmAvatar(initials: initials(activity.title)),
    ActivityKind.airtime => const WmAvatar(glyph: WmIconGlyph.phone),
    ActivityKind.bill => const WmAvatar(glyph: WmIconGlyph.receipt),
    ActivityKind.cardPayment => const WmAvatar(glyph: WmIconGlyph.bag),
  };

  static String _kindLabel(ActivityKind kind) => switch (kind) {
    ActivityKind.sent => 'sent',
    ActivityKind.received => 'received',
    ActivityKind.airtime => 'airtime',
    ActivityKind.bill => 'bill payment',
    ActivityKind.cardPayment => 'card payment',
  };
}

WmChipStatus chipStatusFor(ActivityStatus status) => switch (status) {
  ActivityStatus.pending => WmChipStatus.pending,
  ActivityStatus.paid => WmChipStatus.paid,
  ActivityStatus.failed => WmChipStatus.failed,
  ActivityStatus.cancelled => WmChipStatus.cancelled,
};
