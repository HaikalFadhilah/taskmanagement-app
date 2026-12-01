import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'kit.dart';

/// Labelled input from the design: label row (+hint/link on the right),
/// 54 px lavender box with a leading icon and optional trailing icon.
class AppField extends StatefulWidget {
  final String label;
  final bool upperLabel;
  final String icon;
  final TextEditingController controller;
  final String? hintRight;
  final VoidCallback? onHintTap;
  final String? placeholder;
  final bool password;
  final TextInputType? keyboard;
  final String? error;
  final ValueChanged<String>? onChanged;
  final Widget? below;
  final TextInputAction? action;

  const AppField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    this.upperLabel = false,
    this.hintRight,
    this.onHintTap,
    this.placeholder,
    this.password = false,
    this.keyboard,
    this.error,
    this.onChanged,
    this.below,
    this.action,
  });

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  late bool _obscure = widget.password;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    final hasError = widget.error != null;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        widget.upperLabel ? Overline(widget.label) : FieldLabel(widget.label),
        const Spacer(),
        if (widget.hintRight != null)
          Tap(
            onTap: widget.onHintTap,
            child: T(
                widget.hintRight!,
                widget.onHintTap != null
                    ? ts(13, w600, color: AppColors.primary)
                    : ts(13, w500, color: AppColors.textSubtle)),
          ),
      ]),
      const SizedBox(height: 10),
      AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: AppColors.lavenderLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasError ? AppColors.danger : (focused ? AppColors.primary : Colors.transparent),
            width: 2,
          ),
        ),
        child: Row(children: [
          AppIcon(widget.icon, size: 22, color: AppColors.textMuted),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              obscureText: _obscure,
              obscuringCharacter: '•',
              keyboardType: widget.keyboard,
              textInputAction: widget.action,
              onChanged: widget.onChanged,
              style: ts(15, w500, ls: _obscure ? 0.04 : 0),
              cursorColor: AppColors.primary,
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: widget.placeholder,
                hintStyle: ts(15, w500, color: AppColors.textSubtle),
              ),
            ),
          ),
          if (widget.password) ...[
            const SizedBox(width: 12),
            Semantics(
              button: true,
              label: _obscure ? 'Tampilkan password' : 'Sembunyikan password',
              child: Tap(
                onTap: () => setState(() => _obscure = !_obscure),
                child: AppIcon(_obscure ? 'visibility_off' : 'visibility', size: 22, color: AppColors.textMuted),
              ),
            ),
          ],
        ]),
      ),
      if (widget.below != null) ...[const SizedBox(height: 10), widget.below!],
      if (hasError) ...[
        const SizedBox(height: 6),
        T(widget.error!, ts(12, w600, color: AppColors.danger)),
      ],
    ]);
  }
}
