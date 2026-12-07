import 'package:flutter/foundation.dart';

import '../models/chat_message.dart';
import '../services/api_service.dart';
import '../services/speech_service.dart';
import '../services/tts_service.dart';
import 'settings_provider.dart';

enum ChatStatus { idle, listening, thinking }

/// Holds the conversation and runs the voice → Gemini → speech loop.
class ChatProvider extends ChangeNotifier {
  final ApiService api;
  final TtsService tts;
  final SpeechService speech;
  final SettingsProvider settings;

  ChatProvider({required this.api, required this.tts, required this.speech, required this.settings});

  static const historyTurns = 6;

  final List<ChatMessage> _messages = [];
  ChatStatus _status = ChatStatus.idle;
  String _liveWords = '';
  String? _lastQuestion;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  ChatStatus get status => _status;
  String get liveWords => _liveWords;
  bool get busy => _status == ChatStatus.thinking;

  /// Send a typed or spoken question.
  Future<void> send(String text) async {
    final question = text.trim();
    if (question.isEmpty || busy) return;
    await tts.stop();
    _messages.removeWhere((m) => m.isError);
    _messages.add(ChatMessage(text: question, fromUser: true));
    _lastQuestion = question;
    await _ask(question);
  }

  /// Retry the last question after an error.
  Future<void> retry() async {
    final q = _lastQuestion;
    if (q == null || busy) return;
    _messages.removeWhere((m) => m.isError);
    await _ask(q);
  }

  Future<void> _ask(String question) async {
    _status = ChatStatus.thinking;
    notifyListeners();

    // Context = recent turns before the new question (errors excluded).
    final previous = _messages.where((m) => !m.isError).toList()..removeLast();
    final history = previous.length > historyTurns ? previous.sublist(previous.length - historyTurns) : previous;

    try {
      final reply = await api.sendChat(message: question, language: settings.language, history: history);
      _messages.add(ChatMessage(text: reply, fromUser: false));
      _status = ChatStatus.idle;
      notifyListeners();
      await tts.speak(reply, language: settings.language, rate: settings.speechRate);
    } on ApiException catch (e) {
      _messages.add(ChatMessage(text: '', fromUser: false, errorCode: e.code));
      _status = ChatStatus.idle;
      notifyListeners();
    }
  }

  /// Start voice input. Returns how it went so the screen can explain problems.
  Future<ListenStart> startListening({required void Function(String) onInfo}) async {
    if (busy) return ListenStart.started;
    await tts.stop();
    _liveWords = '';
    final result = await speech.listen(
      language: settings.language,
      onWords: (words, isFinal) {
        _liveWords = words;
        notifyListeners();
        if (isFinal) _finishListening(onInfo);
      },
      onError: (_) => _finishListening(onInfo),
      onDone: () => _finishListening(onInfo),
    );
    if (result == ListenStart.started) {
      _status = ChatStatus.listening;
      notifyListeners();
    }
    return result;
  }

  Future<void> stopListening() async {
    await speech.stop(); // a final result (or done status) follows
  }

  void _finishListening(void Function(String) onInfo) {
    if (_status != ChatStatus.listening) return;
    _status = ChatStatus.idle;
    final words = _liveWords.trim();
    _liveWords = '';
    notifyListeners();
    if (words.isEmpty) {
      onInfo('err_no_speech');
    } else {
      send(words);
    }
  }

  Future<void> replay(String text) => tts.speak(text, language: settings.language, rate: settings.speechRate);

  Future<void> clear() async {
    await tts.stop();
    _messages.clear();
    _lastQuestion = null;
    _status = ChatStatus.idle;
    notifyListeners();
  }
}
