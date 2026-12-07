import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/colors.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../services/tts_service.dart';
import '../../state/settings_provider.dart';
import '../../widgets/common.dart';

/// S02 Choose language (English / हिंदी). Shown on first launch.
class LanguageScreen extends StatefulWidget {
  final bool fromSettings;
  const LanguageScreen({super.key, this.fromSettings = false});
  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String? _choice;

  @override
  void initState() {
    super.initState();
    final s = context.read<SettingsProvider>();
    if (s.hasLanguage) _choice = s.language;
  }

  Future<void> _continue() async {
    final s = context.read<SettingsProvider>();
    await s.setLanguage(_choice!);
    if (!mounted) return;
    if (widget.fromSettings) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, s.onboardingDone ? Routes.home : Routes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tts = context.read<TtsService>();
    final rate = context.read<SettingsProvider>().speechRate;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Choose your language', style: serif(size: 30)),
            const SizedBox(height: 4),
            Text('अपनी भाषा चुनें', style: serif(size: 22, color: AppColors.textMuted)),
            const SizedBox(height: 24),
            _LanguageCard(
              letter: 'A',
              name: 'English',
              tint: Tint.rose,
              selected: _choice == 'en',
              onTap: () => setState(() => _choice = 'en'),
              onSpeak: () => tts.speak('English', language: 'en', rate: rate),
            ),
            const SizedBox(height: 16),
            _LanguageCard(
              letter: 'अ',
              name: 'हिंदी',
              tint: Tint.peach,
              selected: _choice == 'hi',
              onTap: () => setState(() => _choice = 'hi'),
              onSpeak: () => tts.speak('हिंदी', language: 'hi', rate: rate),
            ),
            const Spacer(),
            PillButton(label: 'Continue · आगे बढ़ें', onPressed: _choice == null ? null : _continue),
          ]),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  final String letter, name;
  final Tint tint;
  final bool selected;
  final VoidCallback onTap, onSpeak;
  const _LanguageCard({
    required this.letter,
    required this.name,
    required this.tint,
    required this.selected,
    required this.onTap,
    required this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: name,
      child: SoftCard(
        onTap: onTap,
        radius: 24,
        color: selected ? AppColors.roseTint : Colors.white,
        borderColor: selected ? AppColors.primary : AppColors.border,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        child: Row(children: [
          Container(
            width: 60,
            height: 60,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: selected ? Colors.white : tint.background, shape: BoxShape.circle),
            child: Text(letter, style: serif(size: 28, color: tint.icon)),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(name, style: serif(size: 26))),
          if (selected)
            const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 34)
          else
            RoundIconButton(icon: Icons.volume_up_rounded, label: 'Hear $name', onTap: onSpeak, size: 48),
        ]),
      ),
    );
  }
}
