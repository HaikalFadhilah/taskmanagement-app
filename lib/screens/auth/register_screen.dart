import 'package:flutter/material.dart';

import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../ui/field.dart';
import '../../ui/kit.dart';
import '../../ui/motion.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _agree = true;
  bool _loading = false;
  final Map<String, String?> _err = {};

  @override
  void dispose() {
    for (final c in [_name, _email, _pass, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  /// 0..4 filled bars.
  int get _strength {
    final p = _pass.text;
    if (p.isEmpty) return 0;
    var s = 0;
    if (p.length >= 8) s++;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[a-z]').hasMatch(p)) s++;
    if (RegExp(r'\d').hasMatch(p)) s++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(p) || p.length >= 12) s++;
    return s.clamp(1, 4);
  }

  String get _strengthLabel => const ['', 'Weak', 'Fair', 'Strong', 'Very Strong'][_strength];

  Future<void> _submit() async {
    final name = _name.text.trim(), email = _email.text.trim(), pass = _pass.text;
    setState(() {
      _err['name'] = name.isEmpty ? 'Nama wajib diisi.' : null;
      _err['email'] = email.isEmpty
          ? 'Email wajib diisi.'
          : (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email) ? 'Format email tidak valid.' : null);
      _err['pass'] = pass.length < 8 ? 'Password minimal 8 karakter.' : null;
      _err['confirm'] = _confirm.text != pass ? 'Konfirmasi password tidak sama.' : null;
      _err['agree'] = _agree ? null : 'Setujui syarat & kebijakan dulu.';
    });
    if (_err.values.any((e) => e != null)) return;
    setState(() => _loading = true);
    final err = await AppScope.read(context).register(name: name, email: email, password: pass);
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      setState(() => _err['email'] = err);
      return;
    }
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final strength = _strength;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          children: stagger([
            const TopBar('Register'),
            const SizedBox(height: 22),
            T('Create Account', ts(28, w800, ls: -0.03)),
            const SizedBox(height: 6),
            T('Start organizing your day with calm, focused momentum.', ts(15, w500, color: AppColors.textMuted, lh: 22)),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: cardDeco(radius: AppRadius.cardLg),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                AppField(
                    label: 'Full Name',
                    upperLabel: true,
                    icon: 'person',
                    controller: _name,
                    placeholder: 'e.g. Sarah Jenkins',
                    action: TextInputAction.next,
                    error: _err['name']),
                const SizedBox(height: 18),
                AppField(
                    label: 'Email Address',
                    upperLabel: true,
                    icon: 'mail',
                    controller: _email,
                    placeholder: 'name@example.com',
                    keyboard: TextInputType.emailAddress,
                    action: TextInputAction.next,
                    error: _err['email']),
                const SizedBox(height: 18),
                AppField(
                  label: 'Password',
                  upperLabel: true,
                  icon: 'lock',
                  controller: _pass,
                  password: true,
                  placeholder: '••••••••••••',
                  onChanged: (_) => setState(() {}),
                  error: _err['pass'],
                  below: Row(children: [
                    for (var i = 0; i < 4; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      Expanded(
                        child: Container(
                          height: 5,
                          decoration: BoxDecoration(
                            gradient: i < strength ? AppColors.gradientPrimary : null,
                            color: i < strength ? null : AppColors.lavenderStrong,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 76,
                      child: T(strength == 0 ? 'Strength' : _strengthLabel,
                          ts(13, w700, color: strength == 0 ? AppColors.textSubtle : AppColors.primary),
                          align: TextAlign.right),
                    ),
                  ]),
                ),
                const SizedBox(height: 18),
                AppField(
                    label: 'Confirm Password',
                    upperLabel: true,
                    icon: 'lock_reset',
                    controller: _confirm,
                    password: true,
                    placeholder: '••••••••••••',
                    error: _err['confirm']),
                const SizedBox(height: 18),
                Tap(
                  onTap: () => setState(() => _agree = !_agree),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: _agree ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: _agree ? null : Border.all(color: AppColors.outline, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: _agree ? const AppIcon('check', size: 16, color: Colors.white) : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text.rich(
                        TextSpan(style: ts(14, w500, color: AppColors.textMuted, lh: 20), children: [
                          const TextSpan(text: 'I agree to the '),
                          TextSpan(
                              text: 'Terms of Service',
                              style: ts(14, w700, color: AppColors.primary, deco: TextDecoration.underline)),
                          const TextSpan(text: ' and '),
                          TextSpan(
                              text: 'Privacy Policy',
                              style: ts(14, w700, color: AppColors.primary, deco: TextDecoration.underline)),
                          const TextSpan(text: '.'),
                        ]),
                      ),
                    ),
                  ]),
                ),
                if (_err['agree'] != null) ...[
                  const SizedBox(height: 6),
                  T(_err['agree']!, ts(12, w600, color: AppColors.danger)),
                ],
                const SizedBox(height: 18),
                PrimaryButton('Sign Up', onTap: _submit, loading: _loading),
              ]),
            ),
            const SizedBox(height: 22),
            const OrDivider(),
            const SizedBox(height: 22),
            SocialButtons(onTap: () => comingSoon(context, 'Daftar lewat akun sosial')),
            const SizedBox(height: 22),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              T('Already have an account?', ts(15, w500, color: AppColors.textMuted)),
              const SizedBox(width: 6),
              Tap(onTap: () => Navigator.of(context).maybePop(), child: T('Log In', ts(15, w800, color: AppColors.primary))),
            ]),
          ]),
        ),
      ),
    );
  }
}
