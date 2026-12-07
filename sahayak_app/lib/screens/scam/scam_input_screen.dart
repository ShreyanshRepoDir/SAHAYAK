import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/colors.dart';
import '../../app/routes.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../data/demo_data.dart';
import '../../state/settings_provider.dart';
import '../../widgets/common.dart';

/// S08 Scam Shield input — DEMONSTRATION ONLY (sample rules, not real detection).
class ScamInputScreen extends StatefulWidget {
  const ScamInputScreen({super.key});
  @override
  State<ScamInputScreen> createState() => _ScamInputScreenState();
}

class _ScamInputScreenState extends State<ScamInputScreen> {
  final _text = TextEditingController();
  int? _sample;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) setState(() => _text.text = data!.text!);
  }

  void _check() {
    if (_text.text.trim().isEmpty) {
      showSnack(context, context.trNow('enter_message_first'));
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.pushNamed(context, Routes.scamResult, arguments: _text.text);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    return Scaffold(
      appBar: SahayakHeader(title: context.tr('scam_shield')),
      body: SafeArea(
        top: false,
        child: Column(children: [
          const DemoBanner(textKey: 'demo_scam_banner'),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 16), children: [
              Text(context.tr('scam_title'), style: serif(size: 28)),
              const SizedBox(height: 6),
              Text(context.tr('scam_sub'), style: sans(size: 18, color: AppColors.textSoft)),
              const SizedBox(height: 14),
              TextField(
                controller: _text,
                minLines: 5,
                maxLines: 8,
                style: sans(size: 19),
                onChanged: (_) => setState(() => _sample = null),
                decoration: InputDecoration(
                  hintText: context.tr('type_here'),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: Color(0xFFE3B3BC), width: 2)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _paste,
                  icon: const Icon(Icons.content_paste_rounded, color: AppColors.primary),
                  label: Text(context.tr('paste'), style: sans(size: 17, weight: FontWeight.w600, color: AppColors.primary)),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                ),
              ),
              Text(context.tr('try_example'), style: sans(size: 16, color: AppColors.textMuted)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (var i = 0; i < scamSamples.length; i++)
                  ChoicePill(
                    label: scamSamples[i].label[lang]!,
                    height: 48,
                    selected: _sample == i,
                    style: sans(size: 16, weight: FontWeight.w600, height: 1.2),
                    onTap: () => setState(() {
                      _sample = i;
                      _text.text = scamSamples[i].text;
                    }),
                  ),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: PillButton(label: context.tr('check_message'), icon: Icons.shield_outlined, onPressed: _check),
          ),
        ]),
      ),
    );
  }
}
