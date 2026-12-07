import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/colors.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../state/demo_reminders_provider.dart';
import '../../widgets/common.dart';
import 'reminder_widgets.dart';

/// S13 Reminder detail — DEMONSTRATION ONLY.
class ReminderDetailScreen extends StatelessWidget {
  final int id;
  const ReminderDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DemoRemindersProvider>();
    final r = provider.byId(id);
    if (r == null) return const Scaffold(body: SizedBox.shrink());
    final medicine = r.kind == ReminderKind.medicine;
    final done = r.status == ReminderStatus.taken || r.status == ReminderStatus.paid;
    return Scaffold(
      appBar: SahayakHeader(title: reminderTitle(context, r)),
      body: SafeArea(
        top: false,
        child: Column(children: [
          const DemoBanner(textKey: 'demo_reminders_banner'),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Center(
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: const BoxDecoration(color: AppColors.peachTint, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: IconChip(icon: reminderIcon(r), tint: Tint.peach, size: 108),
                ),
              ),
              const SizedBox(height: 18),
              Center(child: Text(reminderTitle(context, r), style: serif(size: 28), textAlign: TextAlign.center)),
              const SizedBox(height: 8),
              Center(child: StatusChip(status: r.status)),
              const SizedBox(height: 18),
              SoftCard(
                child: Column(children: [
                  _row(context.tr(medicine ? 'time' : 'due_date'), r.when),
                  const Divider(color: AppColors.border),
                  _row(context.tr(medicine ? 'how_many' : 'amount'), medicine ? '${r.detail} ${context.tr('tablet')}' : '₹${r.detail}'),
                  if (medicine) ...[
                    const Divider(color: AppColors.border),
                    _row(context.tr('repeat'), context.tr(r.repeat.isEmpty ? 'every_day' : r.repeat)),
                  ],
                ]),
              ),
              const SizedBox(height: 14),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.volume_up_outlined, color: AppColors.textMuted),
                const SizedBox(width: 8),
                Expanded(child: Text(context.tr('reminder_detail_note'), style: sans(size: 16, color: AppColors.textMuted))),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(children: [
              if (!done) ...[
                PillButton(
                  label: context.tr(medicine ? 'mark_taken' : 'mark_paid'),
                  icon: Icons.check_rounded,
                  color: AppColors.safe,
                  onPressed: () => provider.markDone(r),
                ),
                const SizedBox(height: 10),
              ],
              PillButton(
                label: context.tr('delete'),
                secondary: true,
                color: AppColors.dangerDark,
                onPressed: () async {
                  if (await confirm(context, context.trNow('delete_confirm'), context.trNow('delete'))) {
                    if (context.mounted) Navigator.pop(context);
                    provider.remove(r);
                  }
                },
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Expanded(child: Text(label, style: sans(size: 17, color: AppColors.textMuted))),
          Text(value, style: sans(size: 19, weight: FontWeight.w700)),
        ]),
      );
}
