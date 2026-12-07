import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/tutorial.dart';

/// Loads the prepared tutorial content bundled with the app (works offline).
class ContentService {
  List<Tutorial>? _tutorials;

  Future<List<Tutorial>> tutorials() async {
    if (_tutorials != null) return _tutorials!;
    final raw = await rootBundle.loadString('assets/data/tutorials.json');
    final list = jsonDecode(raw) as List;
    _tutorials = list.map((t) => Tutorial.fromJson(Map<String, dynamic>.from(t as Map))).toList();
    return _tutorials!;
  }
}
