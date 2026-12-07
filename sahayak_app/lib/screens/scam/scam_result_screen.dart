import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/colors.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../data/demo_data.dart';
import '../../state/settings_provider.dart';
import '../../widgets/common.dart';

/// S09 Scam Shield result — DEMONSTRATION ONLY.
/// The label comes from a small keyword list (lib/data/demo_data.dart), not real detection.
class ScamResultScreen extends StatelessWidget {
  final String message;
  const ScamResultScreen({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    final result = demoCheckMessage(message);
    final unsafe = result.unsafe;
    return Scaffold(
      appBar: SahayakHeader(title: context.tr('result')),
      body: SafeArea(
        top: false,
        child: ListView(padding: const EdgeInsets.fromLTRB(0, 0, 0, 20), children: [
          const DemoBanner(textKey: 'demo_scam_banner'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: unsafe ? AppColors.dangerTint : AppColors.sageTint,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: unsafe ? AppColors.danger : AppColors.safe, width: 2),
                  ),
                  child: Row(children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(color: unsafe ? AppColors.danger : AppColors.safe, shape: BoxShape.circle),
                      child: Icon(unsafe ? Icons.warning_amber_rounded : Icons.check_rounded, color: Colors.white, size: 30),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(context.tr(unsafe ? 'unsafe' : 'safe'),
                            style: serif(size: 26, weight: FontWeight.w700, color: unsafe ? AppColors.dangerDark : AppColors.safe)),
                        Text(context.tr(unsafe ? 'likely_scam' : 'no_warning_signs'),
                            style: sans(size: 16, color: unsafe ? AppColors.dangerDark : AppColors.safe, height: 1.3)),
                      ]),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 14),
              if (unsafe) ...[
                Text.rich(TextSpan(children: [
                  TextSpan(text: '${context.tr('why')} ', style: sans(size: 19, weight: FontWeight.w700)),
                  TextSpan(text: result.matched.first.reason[lang], style: sans(size: 19)),
                ])),
                const SizedBox(height: 12),
                Text(context.tr('warning_signs'), style: sans(size: 16, weight: FontWeight.w700, color: AppColors.textMuted)),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final r in result.matched)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: AppColors.roseTint, borderRadius: BorderRadius.circular(14)),
                      child: Text(r.sign[lang]!, style: sans(size: 15, weight: FontWeight.w600, color: const Color(0xFF8E2F40), height: 1.2)),
                    ),
                ]),
                const SizedBox(height: 14),
                SoftCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(context.tr('what_to_do'), style: serif(size: 20)),
                    const SizedBox(height: 6),
                    for (final tip in scamTips)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Padding(padding: EdgeInsets.only(top: 4), child: Icon(Icons.check_rounded, size: 20, color: AppColors.safe)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(tip[lang]!, style: sans(size: 17, height: 1.4))),
                        ]),
                      ),
                  ]),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: _InfoPill(text: context.tr('helpline'), color: const Color(0xFF8E2F40))),
                  const SizedBox(width: 8),
                  const Expanded(child: _InfoPill(text: 'cybercrime.gov.in', color: AppColors.text)),
                ]),
              ] else
                SoftCard(child: Text(context.tr('safe_tip'), style: sans(size: 18))),
              const SizedBox(height: 14),
              Text(context.tr('demo_result_note'), style: sans(size: 14, color: AppColors.textMuted)),
              const SizedBox(height: 16),
              PillButton(label: context.tr('check_another'), secondary: true, onPressed: () => Navigator.pop(context)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Display-only pill (the demo does not dial or open anything).
class _InfoPill extends StatelessWidget {
  final String text;
  final Color color;
  const _InfoPill({required this.text, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26), border: Border.all(color: AppColors.borderStrong)),
      child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, style: sans(size: 16, weight: FontWeight.w700, color: color))),
    );
  }
}
