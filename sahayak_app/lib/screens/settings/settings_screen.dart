import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/colors.dart';
import '../../app/routes.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../services/api_service.dart';
import '../../services/tts_service.dart';
import '../../state/settings_provider.dart';
import '../../widgets/common.dart';

/// S16 Settings: language, text size, speech speed, server address, about.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _server;
  String? _serverStatus; // null | 'checking' | 'ok:<model>' | 'fail'

  @override
  void initState() {
    super.initState();
    _server = TextEditingController(text: context.read<SettingsProvider>().serverUrl);
  }

  @override
  void dispose() {
    _server.dispose();
    super.dispose();
  }

  Future<void> _testServer() async {
    FocusScope.of(context).unfocus();
    final settings = context.read<SettingsProvider>();
    final api = context.read<ApiService>();
    await settings.setServerUrl(_server.text);
    _server.text = settings.serverUrl;
    setState(() => _serverStatus = 'checking');
    final model = await api.checkHealth();
    if (mounted) setState(() => _serverStatus = model == null ? 'fail' : 'ok:$model');
  }

  Widget _section(String title, Widget child) => Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: sans(size: 16, weight: FontWeight.w700, color: AppColors.textMuted)),
          const SizedBox(height: 8),
          child,
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();
    final labels = ['Aa', 'Aa', 'Aa'];
    final sizes = [17.0, 22.0, 27.0];
    return Scaffold(
      appBar: SahayakHeader(title: context.tr('settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _section(
            context.tr('language'),
            Row(children: [
              Expanded(child: ChoicePill(label: 'English', selected: !s.isHindi, onTap: () => s.setLanguage('en'))),
              const SizedBox(width: 10),
              Expanded(child: ChoicePill(label: 'हिंदी', selected: s.isHindi, onTap: () => s.setLanguage('hi'))),
            ]),
          ),
          _section(
            context.tr('text_size'),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: ChoicePill(
                      label: labels[i],
                      height: 64,
                      selected: s.textScale == SettingsProvider.textScales[i],
                      style: serif(size: sizes[i]),
                      onTap: () => s.setTextScale(SettingsProvider.textScales[i]),
                    ),
                  ),
                ],
              ]),
              const SizedBox(height: 8),
              Text(context.tr('text_preview'), style: sans(size: 18, color: AppColors.textSoft)),
            ]),
          ),
          _section(
            context.tr('speech_speed'),
            Column(children: [
              Row(children: [
                Expanded(
                    child: ChoicePill(
                        label: context.tr('slow'),
                        selected: s.speechRate == SettingsProvider.speechRates[0],
                        onTap: () => s.setSpeechRate(SettingsProvider.speechRates[0]))),
                const SizedBox(width: 10),
                Expanded(
                    child: ChoicePill(
                        label: context.tr('normal'),
                        selected: s.speechRate == SettingsProvider.speechRates[1],
                        onTap: () => s.setSpeechRate(SettingsProvider.speechRates[1]))),
              ]),
              const SizedBox(height: 10),
              PillButton(
                label: context.tr('test_voice'),
                icon: Icons.volume_up_rounded,
                secondary: true,
                color: AppColors.lav,
                onPressed: () => context.read<TtsService>().speak(
                      context.trNow('test_voice_text'),
                      language: s.language,
                      rate: s.speechRate,
                    ),
              ),
            ]),
          ),
          _section(
            context.tr('server_address'),
            SoftCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.tr('server_help'), style: sans(size: 15, color: AppColors.textMuted)),
                const SizedBox(height: 10),
                TextField(
                  controller: _server,
                  keyboardType: TextInputType.url,
                  style: sans(size: 18),
                  decoration: const InputDecoration(hintText: 'http://192.168.1.5:8000'),
                  onSubmitted: (_) => _testServer(),
                ),
                const SizedBox(height: 10),
                PillButton(label: context.tr('test_connection'), secondary: true, onPressed: _testServer),
                if (_serverStatus != null) ...[
                  const SizedBox(height: 10),
                  _ServerStatus(status: _serverStatus!),
                ],
              ]),
            ),
          ),
          SoftCard(
            onTap: () => Navigator.pushNamed(context, Routes.about),
            child: Row(children: [
              const IconChip(icon: Icons.info_outline_rounded, tint: Tint.lavender, size: 44),
              const SizedBox(width: 12),
              Expanded(child: Text(context.tr('about'), style: sans(size: 18, weight: FontWeight.w700))),
              const ChevronDot(),
            ]),
          ),
        ],
      ),
    );
  }
}

class _ServerStatus extends StatelessWidget {
  final String status;
  const _ServerStatus({required this.status});
  @override
  Widget build(BuildContext context) {
    if (status == 'checking') {
      return Text(context.tr('checking'), style: sans(size: 17, color: AppColors.textMuted));
    }
    final ok = status.startsWith('ok:');
    return Row(children: [
      Icon(ok ? Icons.check_circle_rounded : Icons.error_outline_rounded, color: ok ? AppColors.safe : AppColors.danger),
      const SizedBox(width: 8),
      Expanded(
        child: Text(ok ? '${context.tr('connected')} · ${status.substring(3)}' : context.tr('not_reachable'),
            style: sans(size: 17, weight: FontWeight.w600, color: ok ? AppColors.safe : AppColors.dangerDark)),
      ),
    ]);
  }
}
