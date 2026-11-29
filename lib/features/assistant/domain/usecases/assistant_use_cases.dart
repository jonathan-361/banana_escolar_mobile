import '../entities/assistant_entities.dart';
import '../repositories/assistant_repository.dart';

class AssistantUseCases {
  const AssistantUseCases(this._repository);

  final AssistantRepository _repository;

  Future<List<Faq>> faqs() => _repository.faqs();

  Future<AssistantAnswer> ask(String message) => _repository.ask(message);
}
