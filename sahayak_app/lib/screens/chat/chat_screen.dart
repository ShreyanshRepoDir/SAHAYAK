import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/colors.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../services/speech_service.dart';
import '../../services/tts_service.dart';
import '../../state/chat_provider.dart';
import '../../widgets/common.dart';

/// S05 AI chat with voice: Idle · Listening · Thinking · Speaking · Error.
class ChatScreen extends StatefulWidget {
  final bool startListening;
  const ChatScreen({super.key, this.startListening = false});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  late final ChatProvider _chat;

  @override
  void initState() {
    super.initState();
    _chat = context.read<ChatProvider>();
    _chat.addListener(_scrollToEnd);
    if (widget.startListening) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _toggleMic());
    }
  }

  @override
  void dispose() {
    _chat.removeListener(_scrollToEnd);
    if (_chat.status == ChatStatus.listening) _chat.stopListening();
    _chat.tts.stop();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  void _sendTyped() {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    FocusScope.of(context).unfocus();
    _chat.send(text);
  }

  Future<void> _toggleMic() async {
    HapticFeedback.mediumImpact();
    if (_chat.status == ChatStatus.listening) {
      await _chat.stopListening();
      return;
    }
    FocusScope.of(context).unfocus();
    final result = await _chat.startListening(onInfo: (key) {
      if (mounted) showSnack(context, context.trNow(key));
    });
    if (!mounted) return;
    if (result == ListenStart.permissionDenied) showSnack(context, context.trNow('err_mic_denied'));
    if (result == ListenStart.unavailable) showSnack(context, context.trNow('err_speech_unavailable'));
  }

  Future<void> _newChat() async {
    if (_chat.messages.isEmpty) return;
    if (await confirm(context, context.trNow('new_chat_confirm'), context.trNow('clear'))) _chat.clear();
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final listening = chat.status == ChatStatus.listening;
    return Scaffold(
      appBar: SahayakHeader(
        title: context.tr('ask_sahayak'),
        actions: [RoundIconButton(icon: Icons.refresh_rounded, label: context.tr('new_chat'), onTap: _newChat)],
      ),
      body: Column(children: [
        const Divider(height: 1, color: AppColors.border),
        Expanded(child: listening ? _ListeningView(words: chat.liveWords, onStop: _toggleMic) : _messageList(chat)),
        _StopSpeakingChip(),
        _BottomBar(controller: _input, onSend: _sendTyped, onMic: _toggleMic, status: chat.status),
      ]),
    );
  }

  Widget _messageList(ChatProvider chat) {
    final msgs = chat.messages;
    final firstAiIndex = msgs.indexWhere((m) => !m.fromUser && !m.isError);
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      children: [
        _Bubble(text: context.tr('chat_greeting'), fromUser: false),
        if (msgs.isEmpty) ...[
          const SizedBox(height: 14),
          Text(context.tr('try_asking'), style: sans(size: 16, color: AppColors.textMuted)),
          const SizedBox(height: 8),
          for (final k in ['suggest_1', 'suggest_2', 'suggest_3'])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SoftCard(
                radius: 28,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                onTap: () => chat.send(context.trNow(k)),
                child: Row(children: [
                  Expanded(child: Text(context.tr(k), style: sans(size: 18, weight: FontWeight.w600, height: 1.3))),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                ]),
              ),
            ),
        ],
        for (var i = 0; i < msgs.length; i++) ...[
          const SizedBox(height: 12),
          if (msgs[i].isError)
            _ErrorCard(code: msgs[i].errorCode!, onRetry: chat.retry)
          else
            _Bubble(text: msgs[i].text, fromUser: msgs[i].fromUser, onReplay: msgs[i].fromUser ? null : () => chat.replay(msgs[i].text)),
          if (i == firstAiIndex)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Text(context.tr('ai_note'), style: sans(size: 14, color: AppColors.textMuted)),
            ),
        ],
        if (chat.busy) ...[
          const SizedBox(height: 12),
          _Bubble(text: '${context.tr('thinking')} • • •', fromUser: false, italic: true),
        ],
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  final String text;
  final bool fromUser;
  final bool italic;
  final VoidCallback? onReplay;
  const _Bubble({required this.text, required this.fromUser, this.italic = false, this.onReplay});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(22),
      topRight: const Radius.circular(22),
      bottomLeft: Radius.circular(fromUser ? 22 : 6),
      bottomRight: Radius.circular(fromUser ? 6 : 22),
    );
    return Align(
      alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.85),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: fromUser ? AppColors.roseTint : Colors.white,
            borderRadius: radius,
            border: Border.all(color: fromUser ? const Color(0xFFF4D3D7) : AppColors.border),
            boxShadow: fromUser ? null : AppColors.shadow,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(text,
                style: sans(size: 20, color: italic ? AppColors.textMuted : AppColors.text).copyWith(fontStyle: italic ? FontStyle.italic : null)),
            if (onReplay != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: onReplay,
                icon: const Icon(Icons.volume_up_rounded, size: 20),
                label: Text(context.tr('replay'), style: sans(size: 16, weight: FontWeight.w600, color: AppColors.primary)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  backgroundColor: AppColors.background,
                  minimumSize: const Size(0, 48),
                  side: const BorderSide(color: AppColors.borderStrong),
                  shape: const StadiumBorder(),
                ),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String code;
  final VoidCallback onRetry;
  const _ErrorCard({required this.code, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final (key, icon) = switch (code) {
      'network' => ('err_network', Icons.wifi_off_rounded),
      'timeout' => ('err_timeout', Icons.hourglass_bottom_rounded),
      'busy' => ('err_busy', Icons.hourglass_bottom_rounded),
      'not_configured' => ('err_not_configured', Icons.settings_outlined),
      _ => ('err_server', Icons.error_outline_rounded),
    };
    return SoftCard(
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconChip(icon: icon, tint: Tint.rose, size: 48),
          const SizedBox(width: 12),
          Expanded(child: Text(context.tr(key), style: sans(size: 20))),
        ]),
        const SizedBox(height: 14),
        PillButton(label: context.tr('try_again'), icon: Icons.refresh_rounded, onPressed: onRetry),
      ]),
    );
  }
}

class _ListeningView extends StatelessWidget {
  final String words;
  final VoidCallback onStop;
  const _ListeningView({required this.words, required this.onStop});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Semantics(
            button: true,
            label: context.tr('tap_to_stop'),
            child: GestureDetector(
              onTap: onStop,
              child: const _PulsingMic(),
            ),
          ),
          const SizedBox(height: 24),
          Text(context.tr('listening'), style: serif(size: 28)),
          const SizedBox(height: 12),
          if (words.isNotEmpty)
            Text('“$words”', textAlign: TextAlign.center, style: serif(size: 22, weight: FontWeight.w500, color: AppColors.textSoft).copyWith(fontStyle: FontStyle.italic)),
          const SizedBox(height: 12),
          Text(context.tr('tap_to_stop'), style: sans(size: 17, color: AppColors.textMuted)),
        ]),
      ),
    );
  }
}

class _PulsingMic extends StatefulWidget {
  const _PulsingMic();
  @override
  State<_PulsingMic> createState() => _PulsingMicState();
}

class _PulsingMicState extends State<_PulsingMic> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) {
        final grow = 1 + _c.value * 0.12;
        return SizedBox(
          width: 210,
          height: 210,
          child: Stack(alignment: Alignment.center, children: [
            Container(width: 190 * grow, height: 190 * grow, decoration: const BoxDecoration(color: AppColors.roseTint, shape: BoxShape.circle)),
            Container(width: 150, height: 150, decoration: const BoxDecoration(color: AppColors.roseChip, shape: BoxShape.circle)),
            Container(
              width: 112,
              height: 112,
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              child: const Icon(Icons.mic_rounded, color: Colors.white, size: 54),
            ),
          ]),
        );
      },
    );
  }
}

class _StopSpeakingChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tts = context.read<TtsService>();
    return ValueListenableBuilder<bool>(
      valueListenable: tts.speaking,
      builder: (context, speaking, _) {
        if (!speaking) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ElevatedButton.icon(
            onPressed: tts.stop,
            icon: const Icon(Icons.stop_rounded),
            label: Text(context.tr('stop_speaking'), style: sans(size: 17, weight: FontWeight.w600, color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.text,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 48),
              shape: const StadiumBorder(),
            ),
          ),
        );
      },
    );
  }
}

class _BottomBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onMic;
  final ChatStatus status;
  const _BottomBar({required this.controller, required this.onSend, required this.onMic, required this.status});

  @override
  Widget build(BuildContext context) {
    final thinking = status == ChatStatus.thinking;
    final listening = status == ChatStatus.listening;
    return Container(
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: SafeArea(
        top: false,
        child: Row(children: [
          Expanded(
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) => TextField(
                controller: controller,
                enabled: !listening,
                minLines: 1,
                maxLines: 3,
                maxLength: 500,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                style: sans(size: 18),
                decoration: InputDecoration(
                  hintText: context.tr('type_here'),
                  counterText: '',
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: AppColors.borderStrong)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: const BorderSide(color: AppColors.borderStrong)),
                  suffixIcon: value.text.trim().isEmpty || thinking
                      ? null
                      : IconButton(
                          tooltip: 'Send',
                          icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                          onPressed: onSend,
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: listening ? context.tr('tap_to_stop') : context.tr('ask_sahayak'),
            child: GestureDetector(
              onTap: thinking ? null : onMic,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: thinking ? const Color(0xFFE3B3BC) : AppColors.primary,
                  shape: BoxShape.circle,
                  boxShadow: thinking ? null : const [BoxShadow(color: Color(0x59B8475B), blurRadius: 12, offset: Offset(0, 4))],
                ),
                child: Icon(listening ? Icons.stop_rounded : Icons.mic_rounded, color: Colors.white, size: 36),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
