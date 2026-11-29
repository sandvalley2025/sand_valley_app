import 'package:flutter/material.dart';

/// True when the OS asks to reduce motion; animations then jump to their end state.
bool _reduceMotion(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Fades a child in while sliding it a few pixels. Plays once when first built.
/// [index] staggers siblings (capped, so long lists don't wait for the last item).
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.dx = 0,
    this.dy = 24,
  });

  final Widget child;
  final int index;

  /// Start offset in logical pixels (positive dx slides in from the right).
  final double dx;
  final double dy;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn> with SingleTickerProviderStateMixin {
  static const _step = 70; // ms between siblings
  static const _base = 420; // ms for the animation itself

  late final AnimationController _controller;
  late final Animation<double> _curve;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final delay = widget.index.clamp(0, 8) * _step;
    _controller = AnimationController(vsync: this, duration: Duration(milliseconds: _base + delay));
    _curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(delay / (_base + delay), 1, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (_reduceMotion(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) {
        final t = _curve.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(widget.dx * (1 - t), widget.dy * (1 - t)),
            child: child,
          ),
        );
      },
    );
  }
}

/// Tap target that eases down slightly while pressed.
class PressableScale extends StatefulWidget {
  const PressableScale({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _down && !_reduceMotion(context) ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// `Image.network(frameBuilder: fadeInFrameBuilder)` fades the picture in once it has loaded.
Widget fadeInFrameBuilder(BuildContext context, Widget child, int? frame, bool wasSynchronouslyLoaded) {
  if (wasSynchronouslyLoaded) return child;
  return AnimatedOpacity(
    opacity: frame == null ? 0 : 1,
    duration: const Duration(milliseconds: 350),
    curve: Curves.easeOut,
    child: child,
  );
}
