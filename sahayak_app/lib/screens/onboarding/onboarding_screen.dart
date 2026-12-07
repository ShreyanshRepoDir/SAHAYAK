import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/colors.dart';
import '../../app/routes.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../services/speech_service.dart';
import '../../state/settings_provider.dart';
import '../../widgets/common.dart';

/// S03 Onboarding: three short pages, then a microphone permission explainer.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _pages = [
    (Icons.mic_rounded, Tint.rose, 'onb1_title', 'onb1_body'),
    (Icons.menu_book_rounded, Tint.sage, 'onb2_title', 'onb2_body'),
    (Icons.shield_outlined, Tint.lavender, 'onb3_title', 'onb3_body'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final allow = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheet) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const IconChip(icon: Icons.mic_rounded, tint: Tint.rose, size: 64),
          const SizedBox(height: 16),
          Text(context.trNow('mic_permission_title'), style: serif(size: 26)),
          const SizedBox(height: 8),
          Text(context.trNow('mic_permission_body'), style: sans(size: 19, color: AppColors.textSoft)),
          const SizedBox(height: 20),
          PillButton(label: context.trNow('allow'), onPressed: () => Navigator.pop(sheet, true)),
          const SizedBox(height: 10),
          PillButton(label: context.trNow('not_now'), secondary: true, onPressed: () => Navigator.pop(sheet, false)),
        ]),
      ),
    );
    if (!mounted) return;
    if (allow == true) await context.read<SpeechService>().requestPermission();
    if (!mounted) return;
    await context.read<SettingsProvider>().completeOnboarding();
    if (mounted) Navigator.pushReplacementNamed(context, Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 8, 12, 0),
              child: TextButton(
                onPressed: _finish,
                style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
                child: Text(context.tr('skip'), style: sans(size: 19, weight: FontWeight.w600, color: AppColors.primary)),
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) {
                final (icon, tint, title, body) = _pages[i];
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(children: [
                    const SizedBox(height: 16),
                    Container(
                      width: 210,
                      height: 210,
                      decoration: BoxDecoration(color: tint.background, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: IconChip(icon: icon, tint: tint, size: 140),
                    ),
                    const SizedBox(height: 28),
                    Text(context.tr(title), style: serif(size: 32), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    Text(context.tr(body), style: sans(size: 20, color: AppColors.textSoft), textAlign: TextAlign.center),
                  ]),
                );
              },
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < _pages.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i == _page ? 28 : 10,
                height: 10,
                decoration: BoxDecoration(
                  color: i == _page ? AppColors.primary : const Color(0xFFE6CFC8),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: PillButton(
              label: context.tr(last ? 'start' : 'next'),
              onPressed: last
                  ? _finish
                  : () => _controller.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut),
            ),
          ),
        ]),
      ),
    );
  }
}
