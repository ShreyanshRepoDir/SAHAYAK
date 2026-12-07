import 'package:material_ui/material_ui.dart';

import '../../app/colors.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../widgets/common.dart';

/// About SAHAYAK: what is real and what is a demonstration.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Widget _item(String text, bool real) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Icon(real ? Icons.check_circle_rounded : Icons.info_outline_rounded, color: real ? AppColors.safe : AppColors.demoText, size: 24),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: sans(size: 18))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SahayakHeader(title: context.tr('about')),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
        Text(context.tr('about_body'), style: sans(size: 19, color: AppColors.textSoft)),
        const SizedBox(height: 18),
        SoftCard(
          color: AppColors.sageTint,
          borderColor: AppColors.sageChip,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.tr('real_features'), style: serif(size: 21)),
            const SizedBox(height: 6),
            _item(context.tr('ask_sahayak'), true),
            _item(context.tr('learn_phone'), true),
          ]),
        ),
        const SizedBox(height: 12),
        SoftCard(
          color: const Color(0xFFFFF8E6),
          borderColor: AppColors.demoBg,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.tr('demo_features'), style: serif(size: 21)),
            const SizedBox(height: 6),
            _item(context.tr('scam_shield'), false),
            _item(context.tr('privacy'), false),
            _item(context.tr('reminders'), false),
            _item(context.tr('emergency_sos'), false),
          ]),
        ),
        const SizedBox(height: 18),
        Text(context.tr('ai_disclaimer'), style: sans(size: 17, color: AppColors.textMuted)),
        const SizedBox(height: 12),
        Text('Version 1.0.0', style: sans(size: 15, color: AppColors.textMuted)),
      ]),
    );
  }
}
