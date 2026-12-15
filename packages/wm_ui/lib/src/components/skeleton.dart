import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens.dart';

/// Loading placeholder. Pulses, or stays still with reduce motion on.
///
/// Slower than the 200 ms motion token on purpose, a 200 ms pulse flickers.
class WmSkeleton extends StatefulWidget {
  const WmSkeleton({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = WmRadius.input,
  });

  final double width;
  final double height;
  final double radius;

  @override
  State<WmSkeleton> createState() => _WmSkeletonState();
}

class _WmSkeletonState extends State<WmSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    // A slow, looping pulse. The 200 ms motion token is for transitions;
    // looping that fast would flicker.
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.55,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: _controller,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: context.wmColors.surfaceMuted,
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}
