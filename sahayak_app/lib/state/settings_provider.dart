import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Default backend address. Override at build time:
///   flutter build apk --dart-define=API_BASE_URL=http://192.168.1.5:8000
/// 10.0.2.2 is the host computer as seen from the Android emulator.
const String kDefaultServerUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:8000');

/// App-wide settings, saved on the phone with shared_preferences.
class SettingsProvider extends ChangeNotifier {
  static const textScales = [0.9, 1.0, 1.2]; // Normal, Large (default), Extra large
  static const speechRates = [0.38, 0.48]; // Slow, Normal (flutter_tts scale)

  late SharedPreferences _prefs;

  String? _language; // 'en' | 'hi' | null (not chosen yet)
  bool _onboardingDone = false;
  double _textScale = 1.0;
  double _speechRate = 0.38;
  String _serverUrl = kDefaultServerUrl;

  String get language => _language ?? 'en';
  bool get hasLanguage => _language != null;
  bool get isHindi => language == 'hi';
  bool get onboardingDone => _onboardingDone;
  double get textScale => _textScale;
  double get speechRate => _speechRate;
  String get serverUrl => _serverUrl;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _language = _prefs.getString('language');
    _onboardingDone = _prefs.getBool('onboarding_done') ?? false;
    _textScale = _prefs.getDouble('text_scale') ?? 1.0;
    _speechRate = _prefs.getDouble('speech_rate') ?? 0.38;
    _serverUrl = _prefs.getString('server_url') ?? kDefaultServerUrl;
  }

  Future<void> setLanguage(String code) async {
    _language = code;
    notifyListeners();
    await _prefs.setString('language', code);
  }

  Future<void> completeOnboarding() async {
    _onboardingDone = true;
    notifyListeners();
    await _prefs.setBool('onboarding_done', true);
  }

  Future<void> setTextScale(double value) async {
    _textScale = value;
    notifyListeners();
    await _prefs.setDouble('text_scale', value);
  }

  Future<void> setSpeechRate(double value) async {
    _speechRate = value;
    notifyListeners();
    await _prefs.setDouble('speech_rate', value);
  }

  Future<void> setServerUrl(String value) async {
    var url = value.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    if (url.isNotEmpty && !url.startsWith('http')) url = 'http://$url';
    _serverUrl = url.isEmpty ? kDefaultServerUrl : url;
    notifyListeners();
    await _prefs.setString('server_url', _serverUrl);
  }
}
