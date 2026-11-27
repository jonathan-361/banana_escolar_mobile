import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../domain/entities/assistant_entities.dart';
import '../../domain/repositories/assistant_repository.dart';
import '../services/assistant_api_service.dart';

class AssistantRepositoryImpl implements AssistantRepository {
  AssistantRepositoryImpl(this._api);

  final AssistantApiService _api;

  @override
  Future<List<Faq>> faqs() async {
    try {
      return await _api.faqs();
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }

  @override
  Future<AssistantAnswer> ask(String message) async {
    try {
      return await _api.ask(message);
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }
}
