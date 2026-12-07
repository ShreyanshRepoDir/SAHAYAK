import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/colors.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../services/speech_service.dart';
import '../../state/demo_reminders_provider.dart';
import '../../state/settings_provider.dart';
import '../../widgets/common.dart';

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// S12 Add medicine / Add bill — DEMONSTRATION ONLY (saved in memory for this session).
class ReminderFormScreen extends StatefulWidget {
  final ReminderKind kind;
  const ReminderFormScreen({super.key, required this.kind});
  @override
  State<ReminderFormScreen> createState() => _ReminderFormScreenState();
}

class _ReminderFormScreenState extends State<ReminderFormScreen> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  String _dose = '1';
  String _repeat = 'every_day';
  String _billType = 'electricity';
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);
  DateTime _due = DateTime.now().add(const Duration(days: 7));
  bool _listening = false;

  bool get _medicine => widget.kind == ReminderKind.medicine;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  String _timeText(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    return '$h:${t.minute.toString().padLeft(2, '0')} ${t.period == DayPeriod.am ? 'AM' : 'PM'}';
  }

  String _dateText(DateTime d) => '${d.day} ${_months[d.month - 1]}';

  Future<void> _dictateName() async {
    final speech = context.read<SpeechService>();
    if (_listening) {
      await speech.stop();
      return;
    }
    final result = await speech.listen(
      language: context.read<SettingsProvider>().language,
      onWords: (w, _) => setState(() => _name.text = w),
      onError: (_) => setState(() => _listening = false),
      onDone: () => setState(() => _listening = false),
    );
    if (!mounted) return;
    if (result == ListenStart.started) {
      setState(() => _listening = true);
    } else {
      showSnack(context, context.trNow(result == ListenStart.permissionDenied ? 'err_mic_denied' : 'err_speech_unavailable'));
    }
  }

  void _save() {
    if (_medicine && _name.text.trim().isEmpty) return showSnack(context, context.trNow('fill_name'));
    if (!_medicine && _amount.text.trim().isEmpty) return showSnack(context, context.trNow('fill_amount'));
    context.read<DemoRemindersProvider>().add((id) => _medicine
        ? DemoReminder(
            id: id,
            kind: ReminderKind.medicine,
            name: _name.text.trim(),
            detail: _dose,
            when: _timeText(_time),
            repeat: _repeat,
            status: ReminderStatus.upcoming)
        : DemoReminder(
            id: id,
            kind: ReminderKind.bill,
            name: _billType,
            detail: _amount.text.trim(),
            when: _dateText(_due),
            status: ReminderStatus.pending));
    showSnack(context, context.trNow('saved_demo'));
    Navigator.pop(context);
  }

  Widget _label(String key) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 16),
        child: Text(context.tr(key), style: sans(size: 16, weight: FontWeight.w700, color: AppColors.textMuted)),
      );

  Widget _pickerBox(String text, IconData icon, VoidCallback onTap) => SoftCard(
        onTap: onTap,
        radius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Expanded(child: Text(text, style: serif(size: 24))),
          Icon(icon, color: AppColors.peach),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SahayakHeader(title: context.tr(_medicine ? 'add_medicine' : 'add_bill').replaceFirst('+ ', '')),
      body: SafeArea(
        top: false,
        child: Column(children: [
          const DemoBanner(textKey: 'demo_session_banner'),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: _medicine ? _medicineFields() : _billFields()),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), child: PillButton(label: context.tr('save_reminder'), onPressed: _save)),
        ]),
      ),
    );
  }

  List<Widget> _medicineFields() => [
        _label('medicine_name'),
        TextField(
          controller: _name,
          style: sans(size: 19),
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: 'Paracetamol',
            suffixIcon: IconButton(
              tooltip: context.tr('ask_sahayak'),
              icon: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded, color: AppColors.primary),
              onPressed: _dictateName,
            ),
          ),
        ),
        _label('how_many'),
        Row(children: [
          for (final d in ['½', '1', '2']) ...[
            if (d != '½') const SizedBox(width: 8),
            Expanded(child: ChoicePill(label: d == '1' ? '1 ${context.tr('tablet')}' : d, tint: Tint.peach, selected: _dose == d, onTap: () => setState(() => _dose = d))),
          ],
        ]),
        _label('time'),
        _pickerBox(_timeText(_time), Icons.schedule_rounded, () async {
          final t = await showTimePicker(context: context, initialTime: _time);
          if (t != null) setState(() => _time = t);
        }),
        _label('days'),
        Row(children: [
          Expanded(child: ChoicePill(label: context.tr('every_day'), tint: Tint.peach, selected: _repeat == 'every_day', onTap: () => setState(() => _repeat = 'every_day'))),
          const SizedBox(width: 8),
          Expanded(child: ChoicePill(label: context.tr('some_days'), tint: Tint.peach, selected: _repeat == 'some_days', onTap: () => setState(() => _repeat = 'some_days'))),
        ]),
      ];

  List<Widget> _billFields() => [
        _label('bill_type'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final b in ['electricity', 'water', 'phone', 'gas', 'other'])
            ChoicePill(label: context.tr('bill_$b'), tint: Tint.peach, height: 48, selected: _billType == b, onTap: () => setState(() => _billType = b)),
        ]),
        _label('amount'),
        TextField(
          controller: _amount,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
          style: serif(size: 24),
          decoration: const InputDecoration(prefixText: '₹ ', hintText: '1200'),
        ),
        _label('due_date'),
        _pickerBox(_dateText(_due), Icons.calendar_month_rounded, () async {
          final now = DateTime.now();
          final d = await showDatePicker(context: context, initialDate: _due, firstDate: now.subtract(const Duration(days: 30)), lastDate: now.add(const Duration(days: 365)));
          if (d != null) setState(() => _due = d);
        }),
      ];
}
