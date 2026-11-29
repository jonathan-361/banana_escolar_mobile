import 'package:dio/dio.dart';

import '../../../../core/errors/api_exception.dart';
import '../../domain/entities/assistant_entities.dart';
import '../../domain/repositories/assistant_repository.dart';
import '../datasources/assistant_remote_datasource.dart';

class AssistantRepositoryImpl implements AssistantRepository {
  AssistantRepositoryImpl(this._remote);

  final AssistantRemoteDataSource _remote;

  @override
  Future<List<Faq>> faqs() async {
    try {
      return await _remote.faqs();
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }

  @override
  Future<AssistantAnswer> ask(String message) async {
    try {
      return await _remote.ask(message);
    } on DioException catch (error) {
      throw mapDioToFailure(error);
    }
  }
}
