import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';

/// One-time code boxes. A single invisible TextField sits on top and does
/// the real work, so paste, SMS autofill, backspace and screen readers all
/// work like a normal field. The boxes just draw its value.
class WmCodeInput extends StatefulWidget {
  const WmCodeInput({
    super.key,
    this.length = 6,
    this.controller,
    this.onChanged,
    this.errorText,
    this.enabled = true,
    this.autofocus = false,
    this.semanticLabel = 'One-time code',
  });

  final int length;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final bool enabled;
  final bool autofocus;
  final String semanticLabel;

  @override
  State<WmCodeInput> createState() => _WmCodeInputState();
}

class _WmCodeInputState extends State<WmCodeInput> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.wmColors;
    final error = widget.errorText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          children: [
            ExcludeSemantics(
              child: ListenableBuilder(
                listenable: Listenable.merge([_controller, _focusNode]),
                builder: (context, _) => Row(
                  children: [
                    for (var i = 0; i < widget.length; i++) ...[
                      if (i > 0) const SizedBox(width: WmSpacing.sm),
                      Expanded(child: _box(c, i, error != null)),
                    ],
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: Semantics(
                label: '${widget.semanticLabel}, ${widget.length} digits',
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    enabled: widget.enabled,
                    autofocus: widget.autofocus,
                    onChanged: widget.onChanged,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.length),
                    ],
                    showCursor: false,
                    enableInteractiveSelection: false,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      counterText: '',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: WmSpacing.sm),
            child: Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WmIcon(WmIconGlyph.alert, color: c.error, size: 18),
                  const SizedBox(width: WmSpacing.xs),
                  Expanded(
                    child: Text(
                      error,
                      style: WmTypography.caption.copyWith(color: c.error),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _box(WmColors c, int index, bool hasError) {
    final text = _controller.text;
    final isCurrent =
        _focusNode.hasFocus &&
        (index == text.length ||
            (index == widget.length - 1 && text.length == widget.length));
    final borderColor = hasError
        ? c.error
        : isCurrent
        ? c.primaryText
        : c.borderStrong;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: widget.enabled ? c.surface : c.surfaceMuted,
          borderRadius: BorderRadius.circular(WmRadius.input),
          border: Border.all(color: borderColor, width: isCurrent ? 2 : 1),
        ),
        child: Center(
          child: FittedBox(
            child: Padding(
              padding: const EdgeInsets.all(WmSpacing.xs),
              child: Text(
                index < text.length ? text[index] : '',
                style: WmTypography.title.copyWith(color: c.textPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
