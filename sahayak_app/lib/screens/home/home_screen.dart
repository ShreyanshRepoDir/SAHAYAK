import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/colors.dart';
import '../../app/routes.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../widgets/common.dart';
import '../onboarding/splash_screen.dart';

/// S04 Home dashboard: greeting, big "Ask me anything" mic card, 4 module cards, SOS.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greetingKey() {
    final h = DateTime.now().hour;
    if (h < 12) return 'good_morning';
    if (h < 17) return 'good_afternoon';
    return 'good_evening';
  }

  Future<void> _confirmExit(BuildContext context) async {
    final close = await confirm(context, context.trNow('close_app_title'), context.trNow('close'));
    if (close) SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit(context);
      },
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            children: [
              Row(children: [
                const Wordmark(size: 26),
                const Spacer(),
                RoundIconButton(
                  icon: Icons.settings_outlined,
                  label: context.tr('settings'),
                  onTap: () => Navigator.pushNamed(context, Routes.settings),
                ),
              ]),
              const SizedBox(height: 14),
              Text(context.tr(_greetingKey()), style: serif(size: 32)),
              const SizedBox(height: 4),
              Text(context.tr('home_sub'), style: sans(size: 18, color: AppColors.textMuted)),
              const SizedBox(height: 16),
              _AskCard(),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.05,
                children: [
                  _ModuleCard(icon: Icons.menu_book_rounded, tint: Tint.sage, titleKey: 'learn_phone', subKey: 'learn_phone_sub', route: Routes.tutorials),
                  _ModuleCard(icon: Icons.shield_outlined, tint: Tint.rose, titleKey: 'scam_shield', subKey: 'scam_shield_sub', route: Routes.scam, demo: true),
                  _ModuleCard(icon: Icons.lock_outline_rounded, tint: Tint.lavender, titleKey: 'privacy', subKey: 'privacy_tile_sub', route: Routes.privacy, demo: true),
                  _ModuleCard(icon: Icons.notifications_none_rounded, tint: Tint.peach, titleKey: 'reminders', subKey: 'reminders_sub', route: Routes.reminders, demo: true),
                ],
              ),
              const SizedBox(height: 14),
              PillButton(
                label: context.tr('sos_button'),
                icon: Icons.warning_amber_rounded,
                color: AppColors.danger,
                onPressed: () => Navigator.pushNamed(context, Routes.sos),
              ),
              const SizedBox(height: 6),
              Center(child: Text('${context.tr('demo_label')}: SOS', style: sans(size: 14, color: AppColors.textMuted))),
            ],
          ),
        ),
      ),
    );
  }
}

class _AskCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SoftCard(
      color: AppColors.roseTint,
      borderColor: const Color(0xFFF4D3D7),
      radius: 26,
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
      onTap: () => Navigator.pushNamed(context, Routes.chat),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.tr('ask_anything'), style: serif(size: 23)),
            const SizedBox(height: 4),
            Text(context.tr('tap_to_speak_or_type'), style: sans(size: 16, color: AppColors.textMuted)),
          ]),
        ),
        Semantics(
          button: true,
          label: context.tr('ask_sahayak'),
          child: GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              Navigator.pushNamed(context, Routes.chat, arguments: true); // true = start listening
            },
            child: Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Color(0x59B8475B), blurRadius: 12, offset: Offset(0, 4))],
              ),
              child: const Icon(Icons.mic_rounded, color: Colors.white, size: 40),
            ),
          ),
        ),
      ]),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final IconData icon;
  final Tint tint;
  final String titleKey, subKey, route;
  final bool demo;
  const _ModuleCard({
    required this.icon,
    required this.tint,
    required this.titleKey,
    required this.subKey,
    required this.route,
    this.demo = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${context.tr(titleKey)}${demo ? ', ${context.tr('demo_label')}' : ''}',
      excludeSemantics: true,
      child: SoftCard(
        color: tint.background,
        borderColor: tint.chip,
        radius: 24,
        padding: const EdgeInsets.all(12),
        onTap: () => Navigator.pushNamed(context, route),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconChip(icon: icon, tint: tint, size: 46),
            const Spacer(),
            if (demo) const DemoTag(),
          ]),
          const Spacer(),
          Text(context.tr(titleKey), style: serif(size: 19), maxLines: 2),
          const SizedBox(height: 4),
          Row(children: [
            Expanded(child: Text(context.tr(subKey), style: sans(size: 14, color: AppColors.textMuted, height: 1.2), maxLines: 1, overflow: TextOverflow.ellipsis)),
            const ChevronDot(),
          ]),
        ]),
      ),
    );
  }
}
