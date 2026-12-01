import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscurePw = true;
  bool _obscureConfirm = true;
  bool _agreed = false;
  bool _loading = false;
  final Map<String, String> _errors = {};

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  int get _strength {
    final p = _password.text;
    int s = 0;
    if (p.length >= 8) s++;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[a-z]').hasMatch(p)) s++;
    if (RegExp(r'\d').hasMatch(p)) s++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(p)) s++;
    return s;
  }

  String get _strengthLabel {
    switch (_strength) {
      case 0:
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      default:
        return 'Strong';
    }
  }

  Color get _strengthColor {
    switch (_strength) {
      case 0:
      case 1:
        return AppColors.danger;
      case 2:
        return AppColors.warning;
      case 3:
        return AppColors.primarySoft;
      default:
        return AppColors.success;
    }
  }

  Future<void> _submit() async {
    final errs = <String, String>{};
    if (_name.text.trim().isEmpty) errs['name'] = 'Nama wajib diisi';
    final email = _email.text.trim();
    if (email.isEmpty || !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)) {
      errs['email'] = 'Format email tidak valid';
    }
    if (_password.text.length < 8) errs['password'] = 'Password minimal 8 karakter';
    if (_confirm.text != _password.text) errs['confirm'] = 'Konfirmasi password tidak sama';
    if (!_agreed) errs['terms'] = 'Kamu harus menyetujui syarat & kebijakan';
    setState(() => _errors
      ..clear()
      ..addAll(errs));
    if (errs.isNotEmpty) return;

    setState(() => _loading = true);
    final err = await AppScope.read(context).register(
      name: _name.text,
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      setState(() => _errors['email'] = err);
      return;
    }
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  void _soon(String what) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$what segera hadir')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    style: IconButton.styleFrom(foregroundColor: AppColors.text),
                  ),
                  const Spacer(),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                    child: const Icon(Icons.person, color: Colors.white, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(color: AppColors.lavenderStrong, borderRadius: BorderRadius.circular(99)),
                child: const Text('JOIN FLOWTASK', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryDark, letterSpacing: 0.8)),
              ),
              const SizedBox(height: 12),
              const Text('Create Account', style: TextStyle(fontSize: 32, height: 1.2, fontWeight: FontWeight.w800, letterSpacing: -1, color: AppColors.text)),
              const SizedBox(height: 8),
              const Text('Start organizing your day with calm, focused momentum.', style: TextStyle(fontSize: 14, height: 1.4, color: AppColors.textMuted, fontWeight: FontWeight.w500)),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(28), boxShadow: AppShadow.card),
                child: Column(
                  children: [
                    AppTextField(label: 'Full Name', labelUppercase: true, hint: 'e.g. Sarah Jenkins', controller: _name, prefixIcon: Icons.person_outline_rounded, errorText: _errors['name']),
                    const SizedBox(height: 16),
                    AppTextField(label: 'Email Address', labelUppercase: true, hint: 'name@example.com', controller: _email, prefixIcon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress, errorText: _errors['email']),
                    const SizedBox(height: 16),
                    _passwordField('Password', 'password', _password, _obscurePw, () => setState(() => _obscurePw = !_obscurePw), error: _errors['password']),
                    const SizedBox(height: 8),
                    Row(
                      children: List.generate(4, (i) {
                        final active = i < _strength;
                        return Expanded(
                          child: Container(
                            height: 6,
                            margin: EdgeInsets.only(right: i == 3 ? 0 : 6),
                            decoration: BoxDecoration(
                              color: active ? _strengthColor : AppColors.lavenderStrong,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(_strengthLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _strengthColor)),
                    ),
                    const SizedBox(height: 12),
                    _passwordField('Confirm Password', 'confirm', _confirm, _obscureConfirm, () => setState(() => _obscureConfirm = !_obscureConfirm), error: _errors['confirm'], icon: Icons.lock_reset_outlined),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => _agreed = !_agreed),
                          child: Container(
                            width: 24,
                            height: 24,
                            margin: const EdgeInsets.only(top: 2),
                            decoration: BoxDecoration(
                              color: _agreed ? AppColors.primary : AppColors.lavenderStrong,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: _agreed ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.textMuted),
                              children: [
                                TextSpan(text: 'I agree to the '),
                                TextSpan(text: 'Terms of Service', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, decoration: TextDecoration.underline)),
                                TextSpan(text: ' and '),
                                TextSpan(text: 'Privacy Policy', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, decoration: TextDecoration.underline)),
                                TextSpan(text: '.'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_errors['terms'] != null) ...[
                      const SizedBox(height: 6),
                      Align(alignment: Alignment.centerLeft, child: Text(_errors['terms']!, style: const TextStyle(fontSize: 12, color: AppColors.danger, fontWeight: FontWeight.w600))),
                    ],
                    const SizedBox(height: 20),
                    PrimaryButton(label: _loading ? 'Creating...' : 'Sign Up', icon: _loading ? null : Icons.arrow_forward_rounded, onPressed: _loading ? null : _submit),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: Divider(color: AppColors.outline.withValues(alpha: 0.4))),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('OR CONTINUE WITH', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.8)),
                  ),
                  Expanded(child: Divider(color: AppColors.outline.withValues(alpha: 0.4))),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _social('Apple', 'assets/brand/apple.svg', () => _soon('Apple Sign-In'))),
                  const SizedBox(width: 12),
                  Expanded(child: _social('Google', 'assets/brand/google.svg', () => _soon('Google Sign-In'))),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account? ', style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Text('Log In', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _passwordField(String label, String key, TextEditingController c, bool obscure, VoidCallback toggle, {String? error, IconData icon = Icons.lock_outline_rounded}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.8)),
        const SizedBox(height: 8),
        TextField(
          controller: c,
          obscureText: obscure,
          onChanged: (_) { if (key == 'password') setState(() {}); },
          decoration: InputDecoration(
            hintText: '••••••••••••',
            errorText: error,
            prefixIcon: Icon(icon, size: 20, color: AppColors.textMuted),
            suffixIcon: IconButton(
              onPressed: toggle,
              icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.textMuted, size: 20),
            ),
          ),
        ),
      ],
    );
  }

  Widget _social(String label, String asset, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 52,
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), boxShadow: AppShadow.card),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(asset, width: 20, height: 20),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.text)),
          ],
        ),
      ),
    );
  }
}
