import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sahayak_app/app/routes.dart';
import 'package:sahayak_app/app/strings.dart';
import 'package:sahayak_app/data/demo_data.dart';
import 'package:sahayak_app/models/tutorial.dart';
import 'package:sahayak_app/screens/home/home_screen.dart';
import 'package:sahayak_app/state/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // AT-07: prepared tutorial content is complete in both languages.
  test('10 tutorials, every step has English and Hindi text', () {
    final list = (jsonDecode(File('assets/data/tutorials.json').readAsStringSync()) as List)
        .map((t) => Tutorial.fromJson(Map<String, dynamic>.from(t as Map)))
        .toList();
    expect(list.length, 10);
    for (final t in list) {
      expect(t.title['en'], isNotEmpty);
      expect(t.title['hi'], isNotEmpty);
      expect(t.steps.length, greaterThanOrEqualTo(4));
      for (final s in t.steps) {
        expect(s.text['en'], isNotEmpty, reason: t.id);
        expect(s.text['hi'], isNotEmpty, reason: t.id);
      }
    }
  });

  // AT-08: demo scam check labels the sample messages as intended.
  test('demo scam check: 3 scam samples unsafe, bank sample safe', () {
    expect(demoCheckMessage(scamSamples[0].text).unsafe, isTrue); // KYC
    expect(demoCheckMessage(scamSamples[1].text).unsafe, isTrue); // electricity
    expect(demoCheckMessage(scamSamples[2].text).unsafe, isTrue); // digital arrest
    expect(demoCheckMessage(scamSamples[3].text).unsafe, isFalse); // genuine bank credit
  });

  test('every UI string key has a Hindi translation', () {
    for (final key in ['ask_sahayak', 'learn_phone', 'err_network', 'demo_scam_banner', 'no_message_sent']) {
      expect(trIn('hi', key), isNot(trIn('en', key)));
    }
  });

  // AT-06: choosing Hindi switches the Home screen labels to Hindi.
  testWidgets('Home shows Hindi labels when language is Hindi', (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({'language': 'hi', 'onboarding_done': true});
    final settings = SettingsProvider();
    await settings.load();

    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: settings,
      child: const MaterialApp(home: HomeScreen(), onGenerateRoute: Routes.generate),
    ));
    await tester.pump();

    expect(find.text('फ़ोन सीखें'), findsOneWidget); // Learn Phone
    expect(find.text('धोखा कवच'), findsOneWidget); // Scam Shield

    await settings.setLanguage('en');
    await tester.pump();
    expect(find.text('Learn Phone'), findsOneWidget);
  });
}
