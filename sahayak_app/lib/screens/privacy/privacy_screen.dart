import 'package:material_ui/material_ui.dart';

import '../../app/colors.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../data/demo_data.dart';
import '../../widgets/common.dart';

/// S10 Privacy protection — DEMONSTRATION ONLY.
/// Shows before/after examples of OTP and number masking; it does not protect the rest of the app.
class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});
  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  final _shown = List<bool>.filled(maskExamples.length, false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SahayakHeader(title: context.tr('privacy')),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        const DemoBanner(textKey: 'demo_examples_banner'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(context.tr('privacy_title'), style: serif(size: 26)),
            const SizedBox(height: 6),
            Text(context.tr('privacy_sub'), style: sans(size: 18, color: AppColors.textSoft)),
            const SizedBox(height: 14),
            for (var i = 0; i < maskExamples.length; i++) ...[
              _ExampleCard(
                example: maskExamples[i],
                shown: _shown[i],
                tint: i.isEven ? Tint.lavender : Tint.rose,
                onToggle: (v) => setState(() => _shown[i] = v),
              ),
              const SizedBox(height: 12),
            ],
            SoftCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const IconChip(icon: Icons.key_rounded, tint: Tint.lavender, size: 40),
                  const SizedBox(width: 10),
                  Text(context.tr('golden_rules'), style: serif(size: 21)),
                ]),
                const SizedBox(height: 8),
                for (final k in ['rule_1', 'rule_2', 'rule_3'])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Padding(padding: EdgeInsets.only(top: 4), child: Icon(Icons.check_rounded, size: 20, color: AppColors.lav)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(context.tr(k), style: sans(size: 18, height: 1.4))),
                    ]),
                  ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  final MaskExample example;
  final bool shown;
  final Tint tint;
  final ValueChanged<bool> onToggle;
  const _ExampleCard({required this.example, required this.shown, required this.tint, required this.onToggle});

  /// Builds the "after" text with masked parts highlighted.
  List<InlineSpan> _highlighted(String text) {
    final spans = <InlineSpan>[];
    var rest = text;
    while (rest.isNotEmpty) {
      var bestIndex = -1;
      String? part;
      for (final p in example.maskedParts) {
        final idx = rest.indexOf(p);
        if (idx >= 0 && (bestIndex < 0 || idx < bestIndex)) {
          bestIndex = idx;
          part = p;
        }
      }
      if (part == null) {
        spans.add(TextSpan(text: rest));
        break;
      }
      if (bestIndex > 0) spans.add(TextSpan(text: rest.substring(0, bestIndex)));
      spans.add(TextSpan(
        text: part,
        style: sans(size: 18, weight: FontWeight.w700, color: const Color(0xFF4A2F7A)).copyWith(backgroundColor: AppColors.lavChip),
      ));
      rest = rest.substring(bestIndex + part.length);
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: tint.background, borderRadius: BorderRadius.circular(22), border: Border.all(color: tint.chip)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.tr(shown ? 'after' : 'before'),
            style: sans(size: 13, weight: FontWeight.w700, color: shown ? AppColors.lav : AppColors.textMuted)),
        const SizedBox(height: 4),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: Text.rich(
            key: ValueKey(shown),
            TextSpan(style: sans(size: 18), children: shown ? _highlighted(example.after) : [TextSpan(text: example.before)]),
          ),
        ),
        const SizedBox(height: 6),
        MergeSemantics(
          child: Row(children: [
            Switch(value: shown, onChanged: onToggle, activeTrackColor: AppColors.lav),
            const SizedBox(width: 8),
            Expanded(child: Text(context.tr('show_protected'), style: sans(size: 16, weight: FontWeight.w600))),
          ]),
        ),
      ]),
    );
  }
}
