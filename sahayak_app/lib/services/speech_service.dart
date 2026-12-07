import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Result of starting to listen.
enum ListenStart { started, permissionDenied, unavailable }

/// Speech-to-text using Android's built-in speech recognition (Google).
class SpeechService {
  final SpeechToText _stt = SpeechToText();
  bool _ready = false;
  void Function(String error)? _onError;
  VoidCallback? _onDone;

  bool get isListening => _stt.isListening;

  Future<bool> _init() async {
    if (_ready) return true;
    try {
      _ready = await _stt.initialize(
        onError: (SpeechRecognitionError e) => _onError?.call(e.errorMsg),
        onStatus: (status) {
          if (status == SpeechToText.doneStatus || status == SpeechToText.notListeningStatus) _onDone?.call();
        },
      );
    } catch (e) {
      debugPrint('Speech init failed: $e');
      _ready = false;
    }
    return _ready;
  }

  /// Ask Android for microphone permission (shows the system dialog once).
  Future<bool> requestPermission() => _init();

  /// Start listening in English (en_IN) or Hindi (hi_IN).
  /// [onWords] gets live partial text; [isFinal] is true for the last result.
  Future<ListenStart> listen({
    required String language,
    required void Function(String words, bool isFinal) onWords,
    required void Function(String error) onError,
    required VoidCallback onDone,
  }) async {
    _onError = onError;
    _onDone = onDone;
    final ok = await _init();
    if (!ok) {
      final permitted = await _stt.hasPermission;
      return permitted ? ListenStart.unavailable : ListenStart.permissionDenied;
    }
    await _stt.listen(
      onResult: (SpeechRecognitionResult r) => onWords(r.recognizedWords, r.finalResult),
      listenOptions: SpeechListenOptions(
        localeId: language == 'hi' ? 'hi_IN' : 'en_IN',
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
      ),
    );
    return ListenStart.started;
  }

  Future<void> stop() => _stt.stop();
  Future<void> cancel() => _stt.cancel();
}
