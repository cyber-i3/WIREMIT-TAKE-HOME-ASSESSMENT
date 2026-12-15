import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

/// All wm_ui components and states, shown in both light and dark.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const WmScreenTitle('Component gallery')),
      body: ListView(
        children: const [
          _Section(title: 'Buttons', child: _Buttons()),
          _Section(title: 'Text field', child: _TextFields()),
          _Section(title: 'Status chips', child: _Chips()),
          _Section(title: 'Amount display', child: _Amounts()),
          _Section(title: 'Card tile', child: _Cards()),
          _Section(title: 'List row and avatar', child: _ListRows()),
          _Section(title: 'Icon buttons', child: _IconButtons()),
          _Section(title: 'Wallet button', child: _WalletButtons()),
          _Section(title: 'Code input', child: _CodeInputs()),
          _Section(title: 'Segmented control', child: _Segments()),
          _Section(title: 'Step indicator', child: _Steps()),
          _Section(title: 'Tags', child: _Tags()),
          _Section(title: 'Camera frames', child: _Frames()),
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
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WmCardTile(
          number: '•••• •••• •••• 4417',
          expiry: '08/29',
          holderName: 'Rudo Moyo',
          semanticLabel: 'Wiremit Visa card ending 4417',
        ),
        _gap,
        WmCardTile(
          number: '4000 1234 5678 4417',
          expiry: '08/29',
          cvv: '381',
          holderName: 'Rudo Moyo',
          semanticLabel: 'Wiremit Visa card, details shown',
          badge: 'In Google Wallet',
        ),
        _gap,
        Row(children: [WmCardThumbnail()]),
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
            leading: const WmAvatar(initials: 'TM'),
            title: 'Tariro M.',
            subtitle: 'Today, 08:12',
            trailing: trailing(
              'USD 100.00',
              WmChipStatus.pending,
              c.textPrimary,
            ),
            onTap: () {},
          ),
          WmListRow(
            leading: const WmAvatar(initials: 'CN'),
            title: 'Chipo N.',
            subtitle: 'Yesterday, 09:05',
            trailing: trailing('+USD 120.00', WmChipStatus.paid, c.success),
          ),
          WmListRow(
            leading: const WmAvatar(glyph: WmIconGlyph.receipt),
            title: 'Electricity token',
            subtitle: '9 Dec, 18:40',
            trailing: trailing('USD 25.50', WmChipStatus.failed, c.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _IconButtons extends StatelessWidget {
  const _IconButtons();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: WmSpacing.lg,
      children: [
        WmIconButton(
          glyph: WmIconGlyph.eye,
          semanticLabel: 'Show',
          onPressed: () {},
        ),
        WmIconButton(
          glyph: WmIconGlyph.snowflake,
          semanticLabel: 'Freeze',
          filled: true,
          onPressed: () {},
        ),
        const WmIconButton(
          glyph: WmIconGlyph.gauge,
          semanticLabel: 'Disabled',
          filled: true,
          onPressed: null,
        ),
      ],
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

class _WalletButtons extends StatelessWidget {
  const _WalletButtons();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        WmWalletButton(type: WmWalletType.google, onPressed: () {}),
        _gap,
        WmWalletButton(type: WmWalletType.apple, onPressed: () {}),
        _gap,
        const WmWalletButton(type: WmWalletType.google, onPressed: null),
      ],
    );
  }
}

class _CodeInputs extends StatefulWidget {
  const _CodeInputs();

  @override
  State<_CodeInputs> createState() => _CodeInputsState();
}

class _CodeInputsState extends State<_CodeInputs> {
  final _partial = TextEditingController(text: '481');
  final _wrong = TextEditingController(text: '000000');
  final _disabled = TextEditingController(text: '123456');

  @override
  void dispose() {
    _partial.dispose();
    _wrong.dispose();
    _disabled.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        WmCodeInput(controller: _partial),
        _gap,
        WmCodeInput(
          controller: _wrong,
          errorText: 'That code didn’t work. 2 tries left.',
        ),
        _gap,
        WmCodeInput(controller: _disabled, enabled: false),
      ],
    );
  }
}

class _Segments extends StatefulWidget {
  const _Segments();

  @override
  State<_Segments> createState() => _SegmentsState();
}

class _SegmentsState extends State<_Segments> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        WmSegmentedControl<int>(
          segments: const [(0, 'Passport'), (1, 'National ID'), (2, 'Licence')],
          selected: _selected,
          onChanged: (value) => setState(() => _selected = value),
        ),
        _gap,
        const WmSegmentedControl<int>(
          segments: [(0, 'Passport'), (1, 'National ID'), (2, 'Licence')],
          selected: 1,
          onChanged: null,
        ),
      ],
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        WmStepIndicator(current: 1, total: 3, label: 'Identity document'),
        _gap,
        WmStepIndicator(current: 2, total: 3, label: 'Liveness'),
        _gap,
        WmStepIndicator(current: 3, total: 3, label: 'Review'),
      ],
    );
  }
}

class _Tags extends StatelessWidget {
  const _Tags();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: WmSpacing.sm,
      runSpacing: WmSpacing.sm,
      children: [
        WmTag('Look straight', state: WmTagState.done),
        WmTag('Blink', state: WmTagState.active),
        WmTag('Turn left'),
        WmTag('No glare'),
      ],
    );
  }
}

class _Frames extends StatelessWidget {
  const _Frames();

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final placeholder = Center(
      child: Text(
        'Camera preview',
        style: WmTypography.caption.copyWith(color: c.textSecondary),
      ),
    );
    return Column(
      children: [
        WmDocumentFrame(child: placeholder),
        _gap,
        Row(
          children: [
            Expanded(child: WmFaceFrame(progress: 0, child: placeholder)),
            const SizedBox(width: WmSpacing.md),
            Expanded(child: WmFaceFrame(progress: 0.4, child: placeholder)),
            const SizedBox(width: WmSpacing.md),
            Expanded(child: WmFaceFrame(progress: 1, child: placeholder)),
          ],
        ),
      ],
    );
  }
}
