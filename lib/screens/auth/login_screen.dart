import 'package:flutter/material.dart';

import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../ui/field.dart';
import '../../ui/kit.dart';
import '../../ui/motion.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController(text: 'meifta@flowtask.app'); // demo account (see README)
  final _password = TextEditingController();
  bool _keep = true;
  bool _loading = false;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final pass = _password.text;
    setState(() {
      _emailError = email.isEmpty
          ? 'Email wajib diisi.'
          : (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email) ? 'Format email tidak valid.' : null);
      _passwordError = pass.isEmpty ? 'Password wajib diisi.' : null;
    });
    if (_emailError != null || _passwordError != null) return;
    setState(() => _loading = true);
    final err = await AppScope.read(context).login(email: email, password: pass, keepFocused: _keep);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (err != null) {
        if (err.toLowerCase().contains('email')) {
          _emailError = err;
        } else {
          _passwordError = err;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
          children: stagger([
            // ---- hero
            Center(
              child: SizedBox(
                width: 72,
                height: 72,
                child: Stack(children: [
                  const LogoMark(size: 64),
                  Positioned(
                    left: 48,
                    top: 48,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      alignment: Alignment.center,
                      child: const AppIcon('check', size: 14, color: Colors.white),
                    ),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              T('FLOWTASK', ts(12, w800, color: AppColors.primary, ls: 0.08)),
              const SizedBox(width: 8),
              Container(
                  width: 5, height: 5, decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              T('Workspace', ts(12, w500, color: AppColors.textMuted, ls: 0.04)),
            ]),
            const SizedBox(height: 10),
            T('Welcome Back!', ts(32, w800, ls: -0.03), align: TextAlign.center),
            const SizedBox(height: 10),
            Center(
              child: SizedBox(
                width: 300,
                child: T('Enter your credentials to continue your daily focus flow.',
                    ts(15, w500, color: AppColors.textMuted, lh: 22),
                    align: TextAlign.center),
              ),
            ),
            const SizedBox(height: 24),
            // ---- form card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: cardDeco(radius: AppRadius.cardLg),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                AppField(
                  label: 'Email Address',
                  icon: 'mail',
                  controller: _email,
                  hintRight: 'Work or personal',
                  placeholder: 'name@example.com',
                  keyboard: TextInputType.emailAddress,
                  action: TextInputAction.next,
                  error: _emailError,
                ),
                const SizedBox(height: 20),
                AppField(
                  label: 'Password',
                  icon: 'lock',
                  controller: _password,
                  password: true,
                  hintRight: 'Forgot Password?',
                  onHintTap: () => comingSoon(context, 'Reset password'),
                  placeholder: '••••••••',
                  action: TextInputAction.done,
                  error: _passwordError,
                ),
                const SizedBox(height: 20),
                Row(children: [
                  Tap(
                    onTap: () => setState(() => _keep = !_keep),
                    child: Row(children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: _keep ? AppColors.primary : Colors.transparent,
                          shape: BoxShape.circle,
                          border: _keep ? null : Border.all(color: AppColors.outline, width: 2),
                        ),
                        alignment: Alignment.center,
                        child: _keep ? const AppIcon('check', size: 14, color: Colors.white) : null,
                      ),
                      const SizedBox(width: 10),
                      T('Keep me focused', ts(14, w600, color: AppColors.textMuted)),
                    ]),
                  ),
                  const Spacer(),
                  Tap(
                    onTap: () => comingSoon(context, 'Face ID'),
                    child: Row(children: [
                      const AppIcon('face', size: 20, color: AppColors.primary),
                      const SizedBox(width: 6),
                      T('Face ID', ts(14, w700, color: AppColors.primary)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 20),
                PrimaryButton('Sign In', onTap: _submit, loading: _loading),
              ]),
            ),
            const SizedBox(height: 24),
            const OrDivider(),
            const SizedBox(height: 24),
            SocialButtons(onTap: () => comingSoon(context, 'Login sosial')),
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              T("Don't have an account?", ts(15, w500, color: AppColors.textMuted)),
              const SizedBox(width: 6),
              Tap(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
                child: T('Sign Up', ts(15, w800, color: AppColors.primary)),
              ),
            ]),
            const SizedBox(height: 24),
            Center(
              child: Pill('18.4k tasks checked off today',
                  bg: AppColors.lavender,
                  fg: AppColors.textMuted,
                  size: 13,
                  weight: w600,
                  dot: AppColors.success,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16)),
            ),
          ]),
        ),
      ),
    );
  }
}
