class Faq {
  const Faq({
    required this.id,
    required this.pregunta,
    required this.respuesta,
  });

  final int id;
  final String pregunta;
  final String respuesta;
}

class AssistantAnswer {
  const AssistantAnswer({
    required this.type,
    required this.answer,
    required this.faqId,
    required this.suggestedAction,
  });

  final String type;
  final String answer;
  final int? faqId;
  final String? suggestedAction;
}

enum ChatRole { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.text,
    this.suggestedAction,
  });

  final ChatRole role;
  final String text;
  final String? suggestedAction;

  bool get canCreateReport => suggestedAction == 'create_report';
}
