import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/colors.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../data/demo_data.dart';
import '../../state/settings_provider.dart';
import '../../widgets/common.dart';

/// S14 / S15 Emergency SOS — DEMONSTRATION ONLY.
/// No GPS is read, no SMS is sent. Holding the button for 2 s shows a demo confirmation.
class SosScreen extends StatefulWidget {
  const SosScreen({super.key});
  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(vsync: this, duration: const Duration(seconds: 2))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _completed();
    });
  bool _confirmed = false;

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _completed() {
    HapticFeedback.heavyImpact();
    setState(() => _confirmed = true);
    _hold.reset();
  }

  void _release() {
    if (_hold.isAnimating) {
      _hold.reverse();
      showSnack(context, context.trNow('hold_longer'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    return Scaffold(
      appBar: SahayakHeader(title: context.tr('emergency_sos'), showBack: !_confirmed),
      body: SafeArea(top: false, child: _confirmed ? _confirmation(context, lang) : _main(context, lang)),
    );
  }

  Widget _main(BuildContext context, String lang) {
    return ListView(padding: const EdgeInsets.only(bottom: 20), children: [
      const DemoBanner(textKey: 'demo_sos_banner'),
      const SizedBox(height: 12),
      Center(
        child: Semantics(
          button: true,
          label: 'SOS. ${context.tr('hold_2s')}',
          child: GestureDetector(
            onTapDown: (_) {
              HapticFeedback.selectionClick();
              _hold.forward();
            },
            onTapUp: (_) => _release(),
            onTapCancel: _release,
            child: AnimatedBuilder(
              animation: _hold,
              builder: (_, _) => SizedBox(
                width: 200,
                height: 200,
                child: Stack(alignment: Alignment.center, children: [
                  Container(width: 196, height: 196, decoration: const BoxDecoration(color: AppColors.dangerTint, shape: BoxShape.circle)),
                  SizedBox(
                    width: 186,
                    height: 186,
                    child: CircularProgressIndicator(value: _hold.value, strokeWidth: 10, color: AppColors.dangerDark, backgroundColor: Colors.transparent),
                  ),
                  Container(
                    width: 150,
                    height: 150,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.danger,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Color(0x59C2362F), blurRadius: 16, offset: Offset(0, 6))],
                    ),
                    child: Text('SOS', style: serif(size: 42, weight: FontWeight.w700, color: Colors.white)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Center(child: Text(context.tr('hold_2s'), style: sans(size: 18, weight: FontWeight.w600))),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(context.tr('will_alert'), style: serif(size: 20)),
          const SizedBox(height: 8),
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(children: [
              for (var i = 0; i < demoContacts.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.border),
                SizedBox(
                  height: 56,
                  child: Row(children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: i.isEven ? AppColors.roseChip : AppColors.lavChip,
                      child: Text(demoContacts[i].name[0], style: sans(size: 17, weight: FontWeight.w700, color: i.isEven ? const Color(0xFF8E2F40) : const Color(0xFF4A2F7A))),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text('${demoContacts[i].name} · ${demoContacts[i].relation[lang]}', style: sans(size: 17, weight: FontWeight.w600))),
                    Text(demoContacts[i].maskedNumber, style: sans(size: 14, color: AppColors.textMuted)),
                  ]),
                ),
              ],
            ]),
          ),
          const SizedBox(height: 12),
          SoftCard(
            color: AppColors.sageTint,
            borderColor: AppColors.sageChip,
            child: Row(children: [
              const IconChip(icon: Icons.location_on_outlined, tint: Tint.sage, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(context.tr('sample_location'), style: sans(size: 16, weight: FontWeight.w700)),
                  Text(demoLocation[lang]!, style: sans(size: 16, color: AppColors.textSoft)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          SoftCard(
            child: Text('${context.tr('message_preview')}: ${context.tr('sos_message')}', style: sans(size: 15, color: AppColors.textSoft)),
          ),
        ]),
      ),
    ]);
  }

  Widget _confirmation(BuildContext context, String lang) {
    return Column(children: [
      const DemoBanner(textKey: 'demo_nothing_sent'),
      Expanded(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Center(
            child: Container(
              width: 150,
              height: 150,
              decoration: const BoxDecoration(color: AppColors.sageTint, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const IconChip(icon: Icons.check_rounded, tint: Tint.sage, size: 108),
            ),
          ),
          const SizedBox(height: 18),
          Center(child: Text(context.tr('demo_complete'), style: serif(size: 30))),
          const SizedBox(height: 10),
          Text(context.tr('would_be_sent'), textAlign: TextAlign.center, style: sans(size: 19, color: AppColors.textSoft)),
          const SizedBox(height: 12),
          SoftCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final c in demoContacts)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    const Icon(Icons.check_rounded, color: AppColors.safe),
                    const SizedBox(width: 8),
                    Text('${c.name} (${c.relation[lang]})', style: sans(size: 19)),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 14),
          Text(context.tr('no_message_sent'), textAlign: TextAlign.center, style: sans(size: 19, weight: FontWeight.w700, color: AppColors.dangerDark)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: PillButton(label: context.tr('ok'), onPressed: () => Navigator.pop(context)),
      ),
    ]);
  }
}
