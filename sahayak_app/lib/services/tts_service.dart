import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Text-to-speech using the phone's own voice engine (Google TTS on most Androids).
class TtsService {
  final FlutterTts _tts = FlutterTts();

  /// True while speaking — the UI shows a "Stop speaking" button.
  final ValueNotifier<bool> speaking = ValueNotifier(false);

  TtsService() {
    _tts.setStartHandler(() => speaking.value = true);
    _tts.setCompletionHandler(() => speaking.value = false);
    _tts.setCancelHandler(() => speaking.value = false);
    _tts.setErrorHandler((_) => speaking.value = false);
  }

  /// Speak [text] in 'en' or 'hi' at the chosen [rate].
  Future<void> speak(String text, {required String language, required double rate}) async {
    try {
      await _tts.stop();
      await _tts.setLanguage(language == 'hi' ? 'hi-IN' : 'en-IN');
      await _tts.setSpeechRate(rate);
      await _tts.setPitch(1.0);
      await _tts.speak(text);
    } catch (e) {
      debugPrint('TTS error: $e');
      speaking.value = false;
    }
  }

  Future<void> stop() async {
    await _tts.stop();
    speaking.value = false;
  }

  /// Whether a Hindi voice is installed (if not, we show a tip).
  Future<bool> hindiAvailable() async {
    try {
      return (await _tts.isLanguageAvailable('hi-IN')) == true;
    } catch (_) {
      return false;
    }
  }
}
