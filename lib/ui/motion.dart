// Motion for FlowTask (DESIGN.md §11): 150–300 ms, ease-out, nothing bouncy,
// and everything is skipped when the system asks to reduce motion.
import 'dart:math' as math;

import 'package:flutter/material.dart';

const kFast = Duration(milliseconds: 160);
const kBase = Duration(milliseconds: 240);
const kSlow = Duration(milliseconds: 420);
const kEase = Curves.easeOutCubic;

bool reduceMotion(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

Duration motion(BuildContext context, Duration d) => reduceMotion(context) ? Duration.zero : d;

// ------------------------------------------------------------------ entrance
/// Fades and lifts its child in once, after [index] * [step].
class Reveal extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration step;
  final double offset;
  const Reveal({super.key, required this.child, this.index = 0, this.step = const Duration(milliseconds: 45), this.offset = 14});

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  // The stagger delay is part of the animation itself (an Interval), so it
  // starts on the first frame with no separate timer.
  late final Duration _delay = widget.step * math.min(widget.index, 12); // cap the stagger
  late final AnimationController _c = AnimationController(vsync: this, duration: _delay + kSlow);
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Interval(_delay.inMicroseconds / (_delay + kSlow).inMicroseconds, 1, curve: kEase),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.status != AnimationStatus.dismissed) return;
    if (reduceMotion(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _t,
        child: widget.child,
        builder: (context, child) => Opacity(
          opacity: _t.value,
          child: Transform.translate(offset: Offset(0, widget.offset * (1 - _t.value)), child: child),
        ),
      );
}

/// Wraps every child of a list in a staggered [Reveal].
List<Widget> stagger(List<Widget> children) {
  var i = 0;
  return [
    for (final c in children) c is SizedBox && c.child == null ? c : Reveal(index: i++, child: c),
  ];
}

/// Replays a short fade + lift whenever [active] turns true (tab switches).
class TabFade extends StatefulWidget {
  final bool active;
  final Widget child;
  const TabFade({super.key, required this.active, required this.child});

  @override
  State<TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<TabFade> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: kBase, value: 1);

  @override
  void didUpdateWidget(covariant TabFade old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active && !reduceMotion(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (context, child) {
          final t = kEase.transform(_c.value);
          return Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 10 * (1 - t)), child: child));
        },
      );
}

// ------------------------------------------------------------------ values
/// Animates a number from its previous value (count-up on first build).
class CountUp extends StatelessWidget {
  final int value;
  final TextStyle style;
  const CountUp(this.value, this.style, {super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.toDouble()),
        duration: motion(context, const Duration(milliseconds: 700)),
        curve: kEase,
        builder: (context, v, _) => Text('${v.round()}', style: style),
      );
}

/// Gentle floating loop (onboarding illustration).
class Floating extends StatefulWidget {
  final Widget child;
  final double amplitude;
  const Floating({super.key, required this.child, this.amplitude = 6});

  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, widget.amplitude * (Curves.easeInOut.transform(_c.value) * 2 - 1)),
          child: child,
        ),
      );
}

// ------------------------------------------------------------------ routes
/// Forward navigation: slide in from the right with a fade.
Route<T> slideRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (context, a, b, child) {
        if (reduceMotion(context)) return child;
        final t = CurvedAnimation(parent: a, curve: kEase, reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: t,
          child: SlideTransition(position: Tween(begin: const Offset(0.12, 0), end: Offset.zero).animate(t), child: child),
        );
      },
    );

/// Sheet-like navigation: slide up from the bottom (Add Task).
Route<T> sheetRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 360),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (context, a, b, child) {
        if (reduceMotion(context)) return child;
        final t = CurvedAnimation(parent: a, curve: kEase, reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: Tween(begin: 0.4, end: 1.0).animate(t),
          child: SlideTransition(position: Tween(begin: const Offset(0, 0.18), end: Offset.zero).animate(t), child: child),
        );
      },
    );

/// Default transition for any MaterialPageRoute (matches [slideRoute]).
class FlowPageTransitions extends PageTransitionsBuilder {
  const FlowPageTransitions();

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> a,
      Animation<double> secondary, Widget child) {
    if (reduceMotion(context)) return child;
    final t = CurvedAnimation(parent: a, curve: kEase, reverseCurve: Curves.easeInCubic);
    return FadeTransition(
      opacity: t,
      child: SlideTransition(position: Tween(begin: const Offset(0.12, 0), end: Offset.zero).animate(t), child: child),
    );
  }
}
