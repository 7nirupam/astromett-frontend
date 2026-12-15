class AiMessageModel {
  const AiMessageModel({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.isAiGenerated = false,
  });

  final String id;
  final bool isUser;
  final String text;
  final DateTime timestamp;
  final bool isAiGenerated;
}
