/// One bubble in the chat. Kept in memory only (cleared when the app closes).
class ChatMessage {
  final String text;
  final bool fromUser;
  final String? errorCode; // set when this bubble is an error card

  const ChatMessage({required this.text, required this.fromUser, this.errorCode});

  bool get isError => errorCode != null;
}
