import 'package:flutter/foundation.dart';

/// DEMONSTRATION ONLY: reminders live in memory for this session.
/// Nothing is scheduled and no alarm or notification ever fires.

enum ReminderKind { medicine, bill }

enum ReminderStatus { upcoming, taken, missed, paid, pending }

class DemoReminder {
  final int id;
  final ReminderKind kind;
  final String name; // medicine name or bill type key
  final String detail; // dose text or amount
  final String when; // "8:00 AM" or "12 Dec"
  final String repeat; // 'every_day' / 'some_days' / ''
  ReminderStatus status;

  DemoReminder({
    required this.id,
    required this.kind,
    required this.name,
    required this.detail,
    required this.when,
    this.repeat = '',
    required this.status,
  });
}

class DemoRemindersProvider extends ChangeNotifier {
  int _nextId = 100;

  final List<DemoReminder> _items = [
    DemoReminder(id: 1, kind: ReminderKind.medicine, name: 'Metformin 500 mg', detail: '1', when: '8:00 AM', repeat: 'every_day', status: ReminderStatus.taken),
    DemoReminder(id: 2, kind: ReminderKind.medicine, name: 'BP tablet', detail: '1', when: '2:00 PM', repeat: 'every_day', status: ReminderStatus.missed),
    DemoReminder(id: 3, kind: ReminderKind.medicine, name: 'Vitamin D', detail: '1', when: '9:00 PM', repeat: 'some_days', status: ReminderStatus.upcoming),
    DemoReminder(id: 4, kind: ReminderKind.bill, name: 'electricity', detail: '1240', when: '12 Dec', status: ReminderStatus.pending),
    DemoReminder(id: 5, kind: ReminderKind.bill, name: 'phone', detail: '399', when: '18 Dec', status: ReminderStatus.pending),
    DemoReminder(id: 6, kind: ReminderKind.bill, name: 'water', detail: '310', when: '2 Dec', status: ReminderStatus.paid),
  ];

  List<DemoReminder> ofKind(ReminderKind kind) => _items.where((r) => r.kind == kind).toList();

  DemoReminder? byId(int id) {
    for (final r in _items) {
      if (r.id == id) return r;
    }
    return null;
  }

  void add(DemoReminder Function(int id) build) {
    _items.insert(0, build(_nextId++));
    notifyListeners();
  }

  void markDone(DemoReminder r) {
    r.status = r.kind == ReminderKind.medicine ? ReminderStatus.taken : ReminderStatus.paid;
    notifyListeners();
  }

  void remove(DemoReminder r) {
    _items.remove(r);
    notifyListeners();
  }
}
