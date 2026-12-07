import 'package:material_ui/material_ui.dart';

import '../screens/chat/chat_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/onboarding/language_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/onboarding/splash_screen.dart';
import '../screens/privacy/privacy_screen.dart';
import '../screens/reminders/reminder_detail_screen.dart';
import '../screens/reminders/reminder_form_screen.dart';
import '../screens/reminders/reminders_screen.dart';
import '../screens/scam/scam_input_screen.dart';
import '../screens/scam/scam_result_screen.dart';
import '../screens/settings/about_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/sos/sos_screen.dart';
import '../screens/tutorials/tutorial_list_screen.dart';
import '../screens/tutorials/tutorial_step_screen.dart';
import '../models/tutorial.dart';
import '../state/demo_reminders_provider.dart';

/// Named routes for every screen (S01–S16 in screen-specifications.md).
class Routes {
  Routes._();

  static const splash = '/';
  static const language = '/language';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const chat = '/chat';
  static const tutorials = '/tutorials';
  static const tutorialStep = '/tutorials/step';
  static const scam = '/scam';
  static const scamResult = '/scam/result';
  static const privacy = '/privacy';
  static const reminders = '/reminders';
  static const reminderForm = '/reminders/new';
  static const reminderDetail = '/reminders/detail';
  static const sos = '/sos';
  static const settings = '/settings';
  static const about = '/settings/about';

  static Route<dynamic> generate(RouteSettings s) {
    final args = s.arguments;
    final Widget page = switch (s.name) {
      splash => const SplashScreen(),
      language => LanguageScreen(fromSettings: args == true),
      onboarding => const OnboardingScreen(),
      home => const HomeScreen(),
      chat => ChatScreen(startListening: args == true),
      tutorials => const TutorialListScreen(),
      tutorialStep => TutorialStepScreen(tutorial: args as Tutorial),
      scam => const ScamInputScreen(),
      scamResult => ScamResultScreen(message: args as String),
      privacy => const PrivacyScreen(),
      reminders => const RemindersScreen(),
      reminderForm => ReminderFormScreen(kind: args as ReminderKind),
      reminderDetail => ReminderDetailScreen(id: args as int),
      sos => const SosScreen(),
      settings => const SettingsScreen(),
      about => const AboutScreen(),
      _ => const HomeScreen(),
    };
    return MaterialPageRoute(builder: (_) => page, settings: s);
  }
}
