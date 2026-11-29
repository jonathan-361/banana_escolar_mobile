import 'package:dio/dio.dart';

import '../../domain/entities/assistant_entities.dart';

Faq faqFromJson(Map<String, dynamic> json) => Faq(
      id: (json['id'] as num).toInt(),
      pregunta: json['pregunta'] as String,
      respuesta: json['respuesta'] as String,
    );

AssistantAnswer assistantAnswerFromJson(Map<String, dynamic> json) =>
    AssistantAnswer(
      type: json['type'] as String? ?? 'no_match',
      answer: json['answer'] as String? ?? '',
      faqId: (json['faqId'] as num?)?.toInt(),
      suggestedAction: json['suggestedAction'] as String?,
    );

class AssistantRemoteDataSource {
  AssistantRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<Faq>> faqs() async {
    final response = await _dio.get<List<dynamic>>('/assistant/faqs');
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(faqFromJson)
        .toList(growable: false);
  }

  Future<AssistantAnswer> ask(String message) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/assistant/ask',
      data: {'message': message},
    );
    return assistantAnswerFromJson(response.data!);
  }
}
