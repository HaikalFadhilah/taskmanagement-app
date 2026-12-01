// FlowTask UI kit: every reusable piece of the design, with the exact
// measurements of FlowTask.figcraft / handoff/DESIGN.md.
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'motion.dart';

// ------------------------------------------------------------------ text
/// Text style helper. [ls] is letter-spacing as a fraction of the size
/// (-0.02 == "-2%"), [lh] is the line height in px.
TextStyle ts(double size, FontWeight weight,
    {Color? color, double ls = 0, double? lh, TextDecoration? deco}) {
  final c = color ?? AppColors.text;
  return TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: size,
    fontWeight: weight,
    color: c,
    letterSpacing: ls * size,
    height: lh == null ? null : lh / size,
    decoration: deco,
    decorationColor: c,
  );
}

const w500 = FontWeight.w500;
const w600 = FontWeight.w600;
const w700 = FontWeight.w700;
const w800 = FontWeight.w800;

class T extends StatelessWidget {
  final String text;
  final TextStyle style;
  final int? maxLines;
  final TextAlign? align;
  const T(this.text, this.style, {super.key, this.maxLines, this.align});

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: style,
        maxLines: maxLines,
        textAlign: align,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
      );
}

// ------------------------------------------------------------------ icons
/// Material Symbols Outlined icon from `assets/icons/<name>.svg`.
class AppIcon extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;
  const AppIcon(this.name, {super.key, this.size = 24, this.color});

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        'assets/icons/$name.svg',
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color ?? AppColors.text, BlendMode.srcIn),
      );
}

// ------------------------------------------------------------------ boxes
BoxDecoration cardDeco({Color? color, double radius = AppRadius.card, bool shadow = true}) =>
    BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: shadow ? AppShadow.card : null,
    );

/// Tappable wrapper: shrinks slightly while pressed.
class Tap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final double pressedScale;
  const Tap({super.key, required this.child, this.onTap, this.radius = 999, this.pressedScale = 0.96});

  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.pressedScale : 1,
        duration: motion(context, kFast),
        curve: kEase,
        child: widget.child,
      ),
    );
  }
}

/// Round icon button (44 px white + soft shadow by default).
class CircleBtn extends StatelessWidget {
  final String icon;
  final double size;
  final double iconSize;
  final Color? bg;
  final Color? fg;
  final bool shadow;
  final VoidCallback? onTap;
  final bool badge;
  final String? semantics;
  const CircleBtn(this.icon,
      {super.key,
      this.size = 44,
      this.iconSize = 22,
      this.bg,
      this.fg,
      this.shadow = true,
      this.onTap,
      this.badge = false,
      this.semantics});

  @override
  Widget build(BuildContext context) {
    final bgColor = bg ?? AppColors.surface;
    final fgColor = fg ?? AppColors.text;
    return Semantics(
      button: true,
      label: semantics ?? icon,
      child: Tap(
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            children: [
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle, boxShadow: shadow ? AppShadow.soft : null),
                alignment: Alignment.center,
                child: AppIcon(icon, size: iconSize, color: fgColor),
              ),
              if (badge)
                Positioned(
                  left: 26,
                  top: 10,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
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

/// Icon inside a lavender tile (round, or rounded square with [radius]).
class IconTile extends StatelessWidget {
  final String icon;
  final double size;
  final double iconSize;
  final Color? bg;
  final Color? fg;
  final double? radius;
  const IconTile(this.icon,
      {super.key,
      this.size = 44,
      this.iconSize = 22,
      this.bg,
      this.fg,
      this.radius});

  @override
  Widget build(BuildContext context) {
    final bgColor = bg ?? AppColors.lavender;
    final fgColor = fg ?? AppColors.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        shape: radius == null ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: radius == null ? null : BorderRadius.circular(radius!),
      ),
      alignment: Alignment.center,
      child: AppIcon(icon, size: iconSize, color: fgColor),
    );
  }
}

/// Chip / pill with optional leading dot or icon.
class Pill extends StatelessWidget {
  final String text;
  final Color? bg;
  final Color? fg;
  final double size;
  final FontWeight weight;
  final String? icon;
  final Color? dot;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final List<BoxShadow>? shadow;
  const Pill(this.text,
      {super.key,
      this.bg,
      this.fg,
      this.size = 12,
      this.weight = w700,
      this.icon,
      this.dot,
      this.padding = const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
      this.onTap,
      this.shadow});

  @override
  Widget build(BuildContext context) {
    final bgColor = bg ?? AppColors.lavender;
    final fgColor = fg ?? AppColors.primary;
    return Tap(
      onTap: onTap,
      child: AnimatedContainer(
        duration: motion(context, kBase),
        curve: kEase,
        padding: padding,
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(999), boxShadow: shadow),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dot != null) ...[
              Container(width: 7, height: 7, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
              const SizedBox(width: 6),
            ],
            if (icon != null) ...[
              AppIcon(icon!, size: size + 4, color: fgColor),
              const SizedBox(width: 6),
            ],
            AnimatedDefaultTextStyle(
              duration: motion(context, kBase),
              style: ts(size, weight, color: fgColor),
              child: Text(text),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ avatars
ImageProvider avatarImage(String path) =>
    path.startsWith('assets/') ? AssetImage(path) : AssetImage('assets/images/$path');

class Avatar extends StatelessWidget {
  final String image;
  final double size;
  final bool ring;
  const Avatar(this.image, {super.key, this.size = 28, this.ring = true});

  @override
  Widget build(BuildContext context) => Container(
        width: size + (ring ? 4 : 0),
        height: size + (ring ? 4 : 0),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.lavenderStrong,
          border: ring ? Border.all(color: Colors.white, width: 2) : null,
          image: DecorationImage(image: avatarImage(image), fit: BoxFit.cover),
        ),
      );
}

/// Overlapping avatars + "+N" bubble.
class AvatarStack extends StatelessWidget {
  final List<String> images;
  final double size;
  final String? extra;
  final double overlap;
  final Color? extraBg;
  const AvatarStack(this.images,
      {super.key, this.size = 28, this.extra, this.overlap = 10, this.extraBg});

  @override
  Widget build(BuildContext context) {
    final bgColor = extraBg ?? AppColors.surface;
    final items = <Widget>[for (final i in images) Avatar(i, size: size)];
    if (extra != null) {
      items.add(Container(
        width: size + 4,
        height: size + 4,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: bgColor == AppColors.surface ? AppShadow.soft : null,
        ),
        alignment: Alignment.center,
        child: T(extra!, ts(size < 36 ? 11 : 13, w700, color: AppColors.primary)),
      ));
    }
    final step = size + 4 - overlap;
    return SizedBox(
      width: step * (items.length - 1) + size + 4,
      height: size + 4,
      child: Stack(children: [
        for (var i = 0; i < items.length; i++) Positioned(left: step * i, child: items[i]),
      ]),
    );
  }
}

// ------------------------------------------------------------------ progress
class ProgressTrack extends StatelessWidget {
  final double value;
  final double height;
  final Color? track;
  final Gradient? gradient;
  final Color? color;
  const ProgressTrack(this.value,
      {super.key, this.height = 8, this.track, this.gradient, this.color});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
      duration: motion(context, const Duration(milliseconds: 650)),
      curve: kEase,
      builder: (context, v, _) => _track(v),
    );
  }

  Widget _track(double v) {
    return LayoutBuilder(builder: (context, c) {
      final w = v <= 0.001 ? 0.0 : (c.maxWidth * v).clamp(height, c.maxWidth);
      return Container(
        height: height,
        decoration: BoxDecoration(color: track ?? AppColors.lavender, borderRadius: BorderRadius.circular(999)),
        alignment: Alignment.centerLeft,
        child: Container(
          width: w.toDouble(),
          height: height,
          decoration: BoxDecoration(
            color: color,
            gradient: color == null ? (gradient ?? AppColors.gradientPrimary) : null,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      );
    });
  }
}

// ------------------------------------------------------------------ layout bits
class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final String? badge;
  final Widget? trailing;
  const SectionHeader(this.title, {super.key, this.action, this.onAction, this.badge, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        T(title, ts(20, w800, ls: -0.02)),
        if (badge != null) ...[
          const SizedBox(width: 8),
          Pill(badge!, size: 11, padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 9)),
        ],
        const Spacer(),
        ?trailing,
        if (action != null) Tap(onTap: onAction, child: T(action!, ts(14, w600, color: AppColors.primary))),
      ],
    );
  }
}

/// Top bar: round button, centred title (+subtitle), round button / spacer.
class TopBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? left;
  final String? right;
  final VoidCallback? onLeft;
  final VoidCallback? onRight;
  const TopBar(this.title, {super.key, this.subtitle, this.left = 'arrow_back', this.right, this.onLeft, this.onRight});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        left == null
            ? const SizedBox(width: 44, height: 44)
            : CircleBtn(left!, onTap: onLeft ?? () => Navigator.of(context).maybePop(), semantics: 'Kembali'),
        Expanded(
          child: Column(
            children: [
              T(title, ts(18, w800, ls: -0.02), align: TextAlign.center),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                T(subtitle!, ts(13, w500, color: AppColors.textMuted)),
              ],
            ],
          ),
        ),
        right == null ? const SizedBox(width: 44, height: 44) : CircleBtn(right!, onTap: onRight),
      ],
    );
  }
}

class Overline extends StatelessWidget {
  final String text;
  const Overline(this.text, {super.key});
  @override
  Widget build(BuildContext context) => T(text.toUpperCase(), ts(11, w700, color: AppColors.textMuted, ls: 0.06));
}

class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => T(text, ts(14, w600, color: AppColors.textMuted));
}

// ------------------------------------------------------------------ buttons
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool icon;
  final bool loading;
  const PrimaryButton(this.label, {super.key, this.onTap, this.icon = true, this.loading = false});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !loading;
    return Semantics(
      button: true,
      label: label,
      child: Tap(
        onTap: enabled ? onTap : null,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            gradient: AppColors.gradientPrimary,
            borderRadius: BorderRadius.circular(999),
            boxShadow: AppShadow.fab,
          ),
          alignment: Alignment.center,
          child: loading
              ? const SizedBox(
                  width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    T(label, ts(16, w700, color: Colors.white)),
                    if (icon) ...[
                      const SizedBox(width: 8),
                      const AppIcon('arrow_forward', size: 20, color: Colors.white),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class OutlineButtonX extends StatelessWidget {
  final String label;
  final String? icon;
  final VoidCallback? onTap;
  const OutlineButtonX(this.label, {super.key, this.icon, this.onTap});

  @override
  Widget build(BuildContext context) => Tap(
        onTap: onTap,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.lavenderStrong, width: 1.5),
          ),
          alignment: Alignment.center,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[AppIcon(icon!, size: 20, color: AppColors.primary), const SizedBox(width: 8)],
            T(label, ts(16, w700, color: AppColors.primary)),
          ]),
        ),
      );
}

class Fab extends StatelessWidget {
  final VoidCallback onTap;
  const Fab({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Tambah task',
        child: Tap(
          onTap: onTap,
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              gradient: AppColors.gradientPrimary,
              shape: BoxShape.circle,
              boxShadow: AppShadow.fab,
            ),
            alignment: Alignment.center,
            child: const AppIcon('add', size: 30, color: Colors.white),
          ),
        ),
      );
}

// ------------------------------------------------------------------ controls
class Toggle extends StatelessWidget {
  final bool on;
  final ValueChanged<bool>? onChanged;
  const Toggle(this.on, {super.key, this.onChanged});

  @override
  Widget build(BuildContext context) => Tap(
        onTap: onChanged == null ? null : () => onChanged!(!on),
        child: AnimatedContainer(
          duration: motion(context, kBase),
          curve: kEase,
          width: 50,
          height: 30,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: on ? AppColors.primary : AppColors.lavenderStrong,
            borderRadius: BorderRadius.circular(999),
          ),
          alignment: on ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: AppShadow.soft),
          ),
        ),
      );
}

/// Round checkbox: lavender when open, green with a check when done.
class RoundCheck extends StatelessWidget {
  final bool done;
  final double size;
  final VoidCallback? onTap;
  final bool outlined;
  final Color? doneColor;
  const RoundCheck(this.done,
      {super.key, this.size = 26, this.onTap, this.outlined = false, this.doneColor});

  @override
  Widget build(BuildContext context) => Semantics(
        checked: done,
        button: true,
        label: done ? 'Tandai belum selesai' : 'Tandai selesai',
        child: Tap(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(4), // larger hit area
            child: AnimatedContainer(
              duration: motion(context, kBase),
              curve: kEase,
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: done ? (doneColor ?? AppColors.success) : (outlined ? Colors.transparent : AppColors.lavender),
                shape: BoxShape.circle,
                border: !done && outlined
                    ? Border.all(color: AppColors.lavenderStrong, width: 3)
                    : (!done ? Border.all(color: AppColors.lavenderStrong, width: 1.5) : null),
              ),
              alignment: Alignment.center,
              child: AnimatedScale(
                scale: done ? 1 : 0,
                duration: motion(context, kBase),
                curve: Curves.easeOutBack,
                child: AppIcon('check', size: size * 0.66, color: Colors.white),
              ),
            ),
          ),
        ),
      );
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});
  @override
  Widget build(BuildContext context) {
    final line = Expanded(child: Container(height: 1, color: AppColors.outline.withValues(alpha: 0.5)));
    return Row(children: [
      line,
      const SizedBox(width: 14),
      T('OR CONTINUE WITH', ts(12, w700, color: AppColors.textMuted, ls: 0.08)),
      const SizedBox(width: 14),
      line,
    ]);
  }
}

class SocialButtons extends StatelessWidget {
  final VoidCallback? onTap;
  const SocialButtons({super.key, this.onTap});

  Widget _btn(String brand, String label, Color color) => Expanded(
        child: Tap(
          onTap: onTap,
          child: Container(
            height: 54,
            decoration: cardDeco(radius: 20),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              SvgPicture.asset('assets/brand/$brand.svg',
                  width: 20, height: 20, colorFilter: ColorFilter.mode(color, BlendMode.srcIn)),
              const SizedBox(width: 10),
              T(label, ts(15, w700)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Row(children: [
        _btn('google', 'Google', const Color(0xFF4285F4)),
        const SizedBox(width: 14),
        _btn('apple', 'Apple', AppColors.text),
      ]);
}

/// Gradient square with the 4-point spark (FlowTask logo).
class LogoMark extends StatelessWidget {
  final double size;
  const LogoMark({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: AppColors.gradientPrimary,
          borderRadius: BorderRadius.circular(size * 0.34),
          boxShadow: AppShadow.soft,
        ),
        alignment: Alignment.center,
        child: SvgPicture.asset('assets/icons/spark.svg', width: size / 2, height: size / 2),
      );
}

void comingSoon(BuildContext context, [String what = 'Fitur ini']) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$what segera hadir')));
}
