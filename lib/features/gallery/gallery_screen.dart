import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

/// All wm_ui components and states, shown in both light and dark.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Component gallery')),
      body: ListView(
        children: const [
          _Section(title: 'Buttons', child: _Buttons()),
          _Section(title: 'Text field', child: _TextFields()),
          _Section(title: 'Status chips', child: _Chips()),
          _Section(title: 'Amount display', child: _Amounts()),
          _Section(title: 'Card tile', child: _Cards()),
          _Section(title: 'List row', child: _ListRows()),
          _Section(title: 'Skeleton', child: _Skeletons()),
          _Section(title: 'Icons', child: _Icons()),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: WmSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: WmSpacing.screen),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          const SizedBox(height: WmSpacing.sm),
          _Themed(theme: WmTheme.light(), label: 'Light', child: child),
          _Themed(theme: WmTheme.dark(), label: 'Dark', child: child),
        ],
      ),
    );
  }
}

class _Themed extends StatelessWidget {
  const _Themed({
    required this.theme,
    required this.label,
    required this.child,
  });

  final ThemeData theme;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: theme,
      child: Builder(
        builder: (context) => ColoredBox(
          color: context.wmColors.background,
          child: Padding(
            padding: const EdgeInsets.all(WmSpacing.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: WmSpacing.sm),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _gap = SizedBox(height: WmSpacing.md);

class _Buttons extends StatelessWidget {
  const _Buttons();

  @override
  Widget build(BuildContext context) {
    void tap() {}
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WmButton(label: 'Primary', onPressed: tap),
        _gap,
        WmButton(
          label: 'Primary with icon',
          icon: WmIconGlyph.card,
          onPressed: tap,
        ),
        _gap,
        const WmButton(
          label: 'Primary loading',
          isLoading: true,
          onPressed: null,
        ),
        _gap,
        const WmButton(label: 'Primary disabled', onPressed: null),
        _gap,
        WmButton(
          label: 'Secondary',
          variant: WmButtonVariant.secondary,
          onPressed: tap,
        ),
        _gap,
        const WmButton(
          label: 'Secondary disabled',
          variant: WmButtonVariant.secondary,
          onPressed: null,
        ),
        _gap,
        WmButton(
          label: 'Text button',
          variant: WmButtonVariant.text,
          onPressed: tap,
        ),
        _gap,
        const WmButton(
          label: 'Text disabled',
          variant: WmButtonVariant.text,
          onPressed: null,
        ),
      ],
    );
  }
}

class _TextFields extends StatelessWidget {
  const _TextFields();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WmTextField(label: 'Document number', hint: 'e.g. 63-123456 A 63'),
        _gap,
        WmTextField(
          label: 'Document number',
          hint: 'e.g. 63-123456 A 63',
          errorText: 'Enter the number exactly as it appears on the document',
        ),
      ],
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: WmSpacing.sm,
      runSpacing: WmSpacing.sm,
      children: [
        for (final status in WmChipStatus.values) WmStatusChip(status),
      ],
    );
  }
}

class _Amounts extends StatelessWidget {
  const _Amounts();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WmAmountDisplay(
          text: r'$1,240.50',
          semanticLabel: '1,240 dollars 50 cents',
        ),
        WmAmountDisplay(
          text: r'$1,111.11',
          semanticLabel: '1,111 dollars 11 cents',
        ),
        WmAmountDisplay(
          text: r'$1,240.50',
          semanticLabel: 'hidden',
          hidden: true,
        ),
        _gap,
        WmAmountDisplay(
          text: r'-$50.00',
          semanticLabel: 'minus 50 dollars',
          style: WmTypography.body,
        ),
      ],
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WmCardTile(
          name: 'Wiremit Visa',
          number: '•••• •••• •••• 4417',
          expiry: '08/29',
          holderName: 'Rudo Moyo',
          semanticLabel: 'Wiremit Visa card ending 4417',
          onTap: () {},
        ),
        _gap,
        const WmCardTile(
          name: 'Wiremit Visa',
          number: '•••• •••• •••• 4417',
          expiry: '08/29',
          holderName: 'Rudo Moyo',
          semanticLabel: 'Wiremit Visa card ending 4417',
          badge: 'In Google Wallet',
        ),
      ],
    );
  }
}

class _ListRows extends StatelessWidget {
  const _ListRows();

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    Widget trailing(String amount, WmChipStatus status, Color color) => Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        WmAmountDisplay(
          text: amount,
          semanticLabel: amount,
          style: WmTypography.body,
          color: color,
        ),
        const SizedBox(height: WmSpacing.xs),
        WmStatusChip(status),
      ],
    );
    return ColoredBox(
      color: c.surface,
      child: Column(
        children: [
          WmListRow(
            leading: WmIconGlyph.arrowUpRight,
            title: 'Sent to Tendai Moyo',
            subtitle: '11 Dec, 14:22',
            trailing: trailing(r'-$50.00', WmChipStatus.paid, c.textPrimary),
            onTap: () {},
          ),
          WmListRow(
            leading: WmIconGlyph.arrowDownLeft,
            title: 'From Chipo Ndlovu',
            subtitle: '10 Dec, 09:05',
            trailing: trailing(r'+$120.00', WmChipStatus.pending, c.success),
          ),
          WmListRow(
            leading: WmIconGlyph.receipt,
            title: 'Electricity token',
            subtitle: '9 Dec, 18:40',
            trailing: trailing(r'-$25.50', WmChipStatus.failed, c.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _Skeletons extends StatelessWidget {
  const _Skeletons();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WmSkeleton(width: 160, height: 40),
        _gap,
        WmSkeleton(height: 120, radius: WmRadius.card),
      ],
    );
  }
}

class _Icons extends StatelessWidget {
  const _Icons();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: WmSpacing.lg,
      runSpacing: WmSpacing.lg,
      children: [
        for (final glyph in WmIconGlyph.values)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              WmIcon(glyph, semanticLabel: glyph.name),
              Text(glyph.name, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
      ],
    );
  }
}
