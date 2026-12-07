import 'package:material_ui/material_ui.dart';

import '../../app/colors.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../state/demo_reminders_provider.dart';
import '../../widgets/common.dart';

/// Display name for a reminder (bill names are stored as keys like 'electricity').
String reminderTitle(BuildContext context, DemoReminder r) =>
    r.kind == ReminderKind.bill ? context.tr('bill_${r.name}') : r.name;

/// Second line: "8:00 AM · 1 tablet" or "₹1,240 · Due 12 Dec".
String reminderSubtitle(BuildContext context, DemoReminder r) {
  if (r.kind == ReminderKind.medicine) return '${r.when} · ${r.detail} ${context.tr('tablet')}';
  return '₹${_rupees(r.detail)} · ${context.tr('due')} ${r.when}';
}

String _rupees(String v) {
  final n = int.tryParse(v);
  if (n == null || n < 1000) return v;
  final s = n.toString();
  return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
}

IconData reminderIcon(DemoReminder r) => switch (r.kind) {
      ReminderKind.medicine => Icons.medication_outlined,
      ReminderKind.bill => switch (r.name) {
          'electricity' => Icons.bolt_rounded,
          'water' => Icons.water_drop_outlined,
          'phone' => Icons.phone_android_rounded,
          'gas' => Icons.local_fire_department_outlined,
          _ => Icons.receipt_long_outlined,
        },
    };

/// Status chip — always icon + word, never colour alone.
class StatusChip extends StatelessWidget {
  final ReminderStatus status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (key, bg, fg, icon) = switch (status) {
      ReminderStatus.taken => ('status_taken', AppColors.sageChip, const Color(0xFF1F5A3B), Icons.check_rounded),
      ReminderStatus.paid => ('status_paid', AppColors.sageChip, const Color(0xFF1F5A3B), Icons.check_rounded),
      ReminderStatus.missed => ('status_missed', AppColors.dangerTint, AppColors.dangerDark, Icons.priority_high_rounded),
      ReminderStatus.pending => ('status_pending', AppColors.peachChip, const Color(0xFF7A3A10), Icons.schedule_rounded),
      ReminderStatus.upcoming => ('status_upcoming', AppColors.lavChip, const Color(0xFF4A2F7A), Icons.schedule_rounded),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: fg),
        const SizedBox(width: 4),
        Text(context.tr(key), style: sans(size: 14, weight: FontWeight.w700, color: fg, height: 1.2)),
      ]),
    );
  }
}

class ReminderCard extends StatelessWidget {
  final DemoReminder reminder;
  final VoidCallback onTap;
  const ReminderCard({super.key, required this.reminder, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(children: [
        IconChip(icon: reminderIcon(reminder), tint: Tint.peach, size: 46),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(reminderTitle(context, reminder), style: sans(size: 18, weight: FontWeight.w700, height: 1.3)),
            Text(reminderSubtitle(context, reminder), style: sans(size: 15, color: AppColors.textMuted, height: 1.3)),
          ]),
        ),
        const SizedBox(width: 6),
        StatusChip(status: reminder.status),
      ]),
    );
  }
}
