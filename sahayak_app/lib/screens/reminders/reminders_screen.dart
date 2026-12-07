import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/colors.dart';
import '../../app/routes.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../state/demo_reminders_provider.dart';
import '../../widgets/common.dart';
import 'reminder_widgets.dart';

/// S11 Reminders dashboard — DEMONSTRATION ONLY (nothing rings, nothing is scheduled).
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});
  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  ReminderKind _tab = ReminderKind.medicine;

  @override
  Widget build(BuildContext context) {
    final items = context.watch<DemoRemindersProvider>().ofKind(_tab);
    final medicine = _tab == ReminderKind.medicine;
    return Scaffold(
      appBar: SahayakHeader(title: context.tr('reminders')),
      body: SafeArea(
        top: false,
        child: Column(children: [
          const DemoBanner(textKey: 'demo_reminders_banner'),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: const Color(0xFFF1E5DF), borderRadius: BorderRadius.circular(28)),
              child: Row(children: [
                for (final k in ReminderKind.values)
                  Expanded(
                    child: Semantics(
                      selected: _tab == k,
                      button: true,
                      child: GestureDetector(
                        onTap: () => setState(() => _tab = k),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 50,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _tab == k ? Colors.white : Colors.transparent,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: _tab == k ? AppColors.shadow : null,
                          ),
                          child: Text(context.tr(k == ReminderKind.medicine ? 'medicine' : 'bills'),
                              style: sans(size: 18, weight: _tab == k ? FontWeight.w700 : FontWeight.w600, color: _tab == k ? AppColors.text : AppColors.textMuted)),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(14, 8, 14, 8), children: [
              Text(context.tr(medicine ? 'today' : 'upcoming_bills'), style: serif(size: 20)),
              const SizedBox(height: 8),
              for (final r in items) ...[
                ReminderCard(reminder: r, onTap: () => Navigator.pushNamed(context, Routes.reminderDetail, arguments: r.id)),
                const SizedBox(height: 10),
              ],
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
            child: Column(children: [
              PillButton(
                label: context.tr('add_medicine'),
                secondary: !medicine,
                onPressed: () => Navigator.pushNamed(context, Routes.reminderForm, arguments: ReminderKind.medicine),
              ),
              const SizedBox(height: 10),
              PillButton(
                label: context.tr('add_bill'),
                secondary: medicine,
                onPressed: () => Navigator.pushNamed(context, Routes.reminderForm, arguments: ReminderKind.bill),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
