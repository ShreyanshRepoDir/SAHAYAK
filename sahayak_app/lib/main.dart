import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app/routes.dart';
import 'app/theme.dart';
import 'services/api_service.dart';
import 'services/content_service.dart';
import 'services/speech_service.dart';
import 'services/tts_service.dart';
import 'state/chat_provider.dart';
import 'state/demo_reminders_provider.dart';
import 'state/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsProvider();
  await settings.load();

  final tts = TtsService();
  final speech = SpeechService();
  final api = ApiService(() => settings.serverUrl);

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: settings),
      Provider.value(value: tts),
      Provider.value(value: speech),
      Provider.value(value: api),
      Provider(create: (_) => ContentService()),
      ChangeNotifierProvider(create: (_) => ChatProvider(api: api, tts: tts, speech: speech, settings: settings)),
      ChangeNotifierProvider(create: (_) => DemoRemindersProvider()),
    ],
    child: const SahayakApp(),
  ));
}

class SahayakApp extends StatelessWidget {
  const SahayakApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return MaterialApp(
      title: 'SAHAYAK',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      initialRoute: Routes.splash,
      onGenerateRoute: Routes.generate,
      // Apply the user's text-size choice on top of the phone's own setting.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final phoneScale = media.textScaler.scale(1.0).clamp(1.0, 1.3);
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(phoneScale * settings.textScale)),
          child: child!,
        );
      },
    );
  }
}
