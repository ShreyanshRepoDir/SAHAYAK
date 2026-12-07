import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/colors.dart';
import '../../app/routes.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../models/tutorial.dart';
import '../../services/content_service.dart';
import '../../state/settings_provider.dart';
import '../../widgets/common.dart';
import 'tutorial_icons.dart';

/// S06 Learn Phone: list of the 10 prepared tutorials.
class TutorialListScreen extends StatelessWidget {
  const TutorialListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    return Scaffold(
      appBar: SahayakHeader(title: context.tr('learn_phone')),
      body: FutureBuilder<List<Tutorial>>(
        future: context.read<ContentService>().tutorials(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          final list = snap.data!;
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final t = list[i];
              final tint = Tint.all[i % Tint.all.length];
              return SoftCard(
                radius: 22,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                onTap: () => Navigator.pushNamed(context, Routes.tutorialStep, arguments: t),
                child: Row(children: [
                  IconChip(icon: tutorialIcon(t.icon), tint: tint, size: 50),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.title.inLang(lang), style: sans(size: 19, weight: FontWeight.w600, height: 1.25)),
                      Text('${t.steps.length} ${context.tr('steps')}', style: sans(size: 15, color: AppColors.textMuted)),
                    ]),
                  ),
                  const ChevronDot(),
                ]),
              );
            },
          );
        },
      ),
    );
  }
}
