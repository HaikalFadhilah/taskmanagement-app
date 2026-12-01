import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../services/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../ui/kit.dart';
import '../../ui/motion.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;

  static const _pages = [
    ('Manage your day\nin detail', 'Break your task into small pieces and make it easy', 'Get Started'),
    ('Plan it on\nyour calendar', 'See every task on a timeline and find time to focus', 'Keep Going'),
    ('Finish what\nmatters most', 'Track progress with subtasks and celebrate every check', "Let's Go"),
  ];

  void _finish() => AppScope.read(context).completeOnboarding();

  void _next() {
    if (_step < _pages.length - 1) {
      setState(() => _step++);
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_step];
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: Column(children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Row(children: [
              const LogoMark(),
              const SizedBox(width: 10),
              T('Flow', ts(20, w800, ls: -0.02)),
              T('Task', ts(20, w800, ls: -0.02, color: AppColors.primary)),
              const Spacer(),
              Pill('Skip',
                  bg: AppColors.surface,
                  fg: AppColors.textSubtle,
                  size: 13,
                  weight: w600,
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
                  onTap: _finish),
            ]),
          ),
        ),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Reveal(
                offset: 24,
                child: Floating(
                  child: SvgPicture.asset('assets/illustrations/onboarding-illustration.svg', width: 400, height: 380),
                ),
              ),
            ),
          ),
        ),
        Reveal(
          index: 2,
          offset: 60,
          child: Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(28, 30, 28, 22 + bottom),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF5550BD), AppColors.primary],
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              for (var i = 0; i < _pages.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: i == _step ? 24 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _step ? Colors.white : Colors.white.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: motion(context, kBase),
              switchInCurve: kEase,
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                    position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(a), child: child),
              ),
              layoutBuilder: (current, previous) =>
                  Stack(alignment: Alignment.topLeft, children: [...previous, ?current]),
              child: Column(
                key: ValueKey(_step),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  T(page.$1, ts(32, w800, color: Colors.white, ls: -0.03, lh: 38)),
                  const SizedBox(height: 18),
                  T(page.$2, ts(15, w500, color: Colors.white.withValues(alpha: 0.8), lh: 22)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  T('Step ${_step + 1} of ${_pages.length}', ts(12, w600, color: Colors.white.withValues(alpha: 0.65))),
                  const SizedBox(height: 2),
                  AnimatedSwitcher(
                    duration: motion(context, kBase),
                    child: T(page.$3, ts(16, w700, color: Colors.white), key: ValueKey(_step)),
                  ),
                ]),
              ),
              Semantics(
                button: true,
                label: 'Lanjut',
                child: Tap(
                  onTap: _next,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: AppShadow.fab),
                    alignment: Alignment.center,
                    child: const AppIcon('arrow_forward', size: 26, color: AppColors.primary),
                  ),
                ),
              ),
            ]),
          ]),
        ),
        ),
      ]),
    );
  }
}
