import '../entities/assistant_entities.dart';

abstract interface class AssistantRepository {
  Future<List<Faq>> faqs();

  Future<AssistantAnswer> ask(String message);
}
