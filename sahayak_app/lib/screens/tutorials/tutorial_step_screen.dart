import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/colors.dart';
import '../../app/routes.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../models/tutorial.dart';
import '../../services/tts_service.dart';
import '../../state/settings_provider.dart';
import '../../widgets/common.dart';
import 'tutorial_icons.dart';

/// S07 One tutorial step per screen, with Previous / Listen / Next, then a completion view.
class TutorialStepScreen extends StatefulWidget {
  final Tutorial tutorial;
  const TutorialStepScreen({super.key, required this.tutorial});
  @override
  State<TutorialStepScreen> createState() => _TutorialStepScreenState();
}

class _TutorialStepScreenState extends State<TutorialStepScreen> {
  final _pages = PageController();
  int _index = 0;
  bool _done = false;
  late final TtsService _tts;

  int get _count => widget.tutorial.steps.length;

  @override
  void initState() {
    super.initState();
    _tts = context.read<TtsService>();
  }

  @override
  void dispose() {
    _tts.stop();
    _pages.dispose();
    super.dispose();
  }

  void _go(int delta) {
    _tts.stop();
    final target = _index + delta;
    if (target >= _count) {
      setState(() => _done = true);
      return;
    }
    if (target < 0) return;
    _pages.animateToPage(target, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  void _listen(String lang, double rate) {
    final step = widget.tutorial.steps[_index];
    final parts = [step.text.inLang(lang), if (step.warning != null) step.warning!.inLang(lang), if (step.tip != null) step.tip!.inLang(lang)];
    _tts.speak(parts.join(' '), language: lang, rate: rate);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final lang = settings.language;
    final title = widget.tutorial.title.inLang(lang);
    return Scaffold(
      appBar: SahayakHeader(title: title),
      body: SafeArea(top: false, child: _done ? _completion(context, title) : _stepper(context, lang, settings.speechRate)),
    );
  }

  Widget _stepper(BuildContext context, String lang, double rate) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
        child: Row(children: [
          Text(context.tr('step_x_of_y', {'x': '${_index + 1}', 'y': '$_count'}), style: serif(size: 20, color: AppColors.lav)),
          const Spacer(),
          for (var i = 0; i < _count; i++)
            Container(
              margin: const EdgeInsets.only(left: 5),
              width: 20,
              height: 8,
              decoration: BoxDecoration(color: i <= _index ? AppColors.lav : AppColors.lavChip, borderRadius: BorderRadius.circular(4)),
            ),
        ]),
      ),
      Expanded(
        child: PageView.builder(
          controller: _pages,
          itemCount: _count,
          onPageChanged: (i) {
            _tts.stop();
            setState(() => _index = i);
          },
          itemBuilder: (context, i) => _StepCard(step: widget.tutorial.steps[i], lang: lang, first: i == 0),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
        child: Row(children: [
          Expanded(
            child: _index == 0
                ? const SizedBox.shrink()
                : PillButton(label: context.tr('previous'), secondary: true, compact: true, color: AppColors.text, onPressed: () => _go(-1)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: PillButton(
              label: context.tr('listen'),
              secondary: true,
              compact: true,
              color: AppColors.lav,
              onPressed: () => _listen(lang, rate),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: PillButton(label: context.tr(_index == _count - 1 ? 'finish' : 'next'), compact: true, onPressed: () => _go(1))),
        ]),
      ),
    ]);
  }

  Widget _completion(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              child: Column(children: [
                Container(
                  width: 180,
                  height: 180,
                  decoration: const BoxDecoration(color: AppColors.sageTint, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: const IconChip(icon: Icons.check_rounded, tint: Tint.sage, size: 128),
                ),
                const SizedBox(height: 24),
                Text(context.tr('well_done'), style: serif(size: 34)),
                const SizedBox(height: 10),
                Text(context.tr('you_learned', {'t': title}), textAlign: TextAlign.center, style: sans(size: 20, color: AppColors.textSoft)),
              ]),
            ),
          ),
        ),
        PillButton(label: context.tr('back_to_lessons'), onPressed: () => Navigator.pop(context)),
        const SizedBox(height: 12),
        PillButton(
          label: context.tr('ask_a_question'),
          secondary: true,
          onPressed: () => Navigator.pushReplacementNamed(context, Routes.chat),
        ),
      ]),
    );
  }
}

class _StepCard extends StatelessWidget {
  final TutorialStep step;
  final String lang;
  final bool first;
  const _StepCard({required this.step, required this.lang, required this.first});

  Widget _note(IconData icon, String text, Color bg, Color fg) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: fg, size: 24),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: sans(size: 17, color: AppColors.textSoft, height: 1.4))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppColors.lavTint,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFE5DBF0)),
          ),
          child: Column(children: [
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Icon(tutorialIcon(step.icon), size: 60, color: AppColors.lav),
            ),
            const SizedBox(height: 18),
            Text(step.text.inLang(lang), textAlign: TextAlign.center, style: sans(size: 22)),
          ]),
        ),
        if (step.warning != null) ...[
          const SizedBox(height: 12),
          _note(Icons.warning_amber_rounded, step.warning!.inLang(lang), AppColors.dangerTint, AppColors.danger),
        ],
        if (step.tip != null) ...[
          const SizedBox(height: 12),
          _note(Icons.lightbulb_outline_rounded, step.tip!.inLang(lang), const Color(0xFFFFF6E3), const Color(0xFF8A6200)),
        ],
        if (first) ...[
          const SizedBox(height: 12),
          _note(Icons.info_outline_rounded, context.tr('names_may_differ'), const Color(0xFFFFF6E3), const Color(0xFF8A6200)),
        ],
        const SizedBox(height: 12),
      ]),
    );
  }
}
