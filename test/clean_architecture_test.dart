import 'package:banana_escolar/core/errors/api_exception.dart';
import 'package:banana_escolar/core/errors/app_failure.dart';
import 'package:banana_escolar/features/assistant/data/datasources/assistant_remote_datasource.dart';
import 'package:banana_escolar/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:banana_escolar/features/auth/domain/entities/user.dart';
import 'package:banana_escolar/features/reports/data/datasources/report_remote_datasource.dart';
import 'package:banana_escolar/features/reports/domain/entities/report.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Mappers JSON -> Domain', () {
    test('userFromJson mapea rol y campos de usuario', () {
      final user = userFromJson({
        'id': 7,
        'nombre': 'Ana López',
        'correo': 'ana@banana.local',
        'rol': 'TECNICO',
        'activo': true,
      });

      expect(user.id, 7);
      expect(user.nombre, 'Ana López');
      expect(user.rol, UserRole.tecnico);
      expect(user.activo, isTrue);
    });

    test('paginatedReportsFromJson mapea reportes y metadatos', () {
      final page = paginatedReportsFromJson({
        'meta': {'page': 2, 'totalPages': 5, 'total': 42},
        'data': [
          {
            'id': 10,
            'folio': 'REP-2026-00010',
            'usuarioId': 3,
            'categoriaId': 1,
            'tecnicoId': null,
            'descripcion': 'Fuga de agua en laboratorio',
            'ubicacion': 'Edificio B',
            'prioridad': 'alta',
            'estado': 'en_proceso',
            'creadoEn': '2026-11-20T12:00:00Z',
            'categoria': {'nombre': 'Plomería'},
            'adjuntos': [
              {'id': 1, 'url': '/img/1.jpg', 'mimeType': 'image/jpeg', 'sizeBytes': 1234},
            ],
          },
        ],
      });

      expect(page.page, 2);
      expect(page.totalPages, 5);
      expect(page.total, 42);
      expect(page.data, hasLength(1));
      final report = page.data.first;
      expect(report.folio, 'REP-2026-00010');
      expect(report.prioridad, Priority.alta);
      expect(report.estado, ReportStatus.enProceso);
      expect(report.categoriaNombre, 'Plomería');
      expect(report.adjuntos, hasLength(1));
    });

    test('assistantAnswerFromJson y faqFromJson mapean correctamente', () {
      final faq = faqFromJson({
        'id': 1,
        'pregunta': '¿Cómo reporto?',
        'respuesta': 'En la pestaña Nuevo reporte.',
      });
      final answer = assistantAnswerFromJson({
        'type': 'faq',
        'answer': 'Usa la pestaña Nuevo reporte.',
        'faqId': 1,
        'suggestedAction': 'create_report',
      });

      expect(faq.id, 1);
      expect(answer.faqId, 1);
      expect(answer.suggestedAction, 'create_report');
    });
  });

  group('mapDioToFailure', () {
    final request = RequestOptions(path: '/test');

    test('convierte connectionTimeout a NetworkFailure', () {
      final failure = mapDioToFailure(
        DioException(
          requestOptions: request,
          type: DioExceptionType.connectionTimeout,
        ),
      );
      expect(failure, isA<NetworkFailure>());
    });

    test('convierte receiveTimeout a TimeoutFailure', () {
      final failure = mapDioToFailure(
        DioException(
          requestOptions: request,
          type: DioExceptionType.receiveTimeout,
        ),
      );
      expect(failure, isA<TimeoutFailure>());
    });

    test('convierte 401 a UnauthorizedFailure', () {
      final failure = mapDioToFailure(
        DioException(
          requestOptions: request,
          type: DioExceptionType.badResponse,
          response: Response(requestOptions: request, statusCode: 401),
        ),
      );
      expect(failure, isA<UnauthorizedFailure>());
    });

    test('convierte errores con lista de mensajes a ServerFailure', () {
      final failure = mapDioToFailure(
        DioException(
          requestOptions: request,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: request,
            statusCode: 400,
            data: {
              'message': ['campo requerido', 'formato inválido'],
            },
          ),
        ),
      );
      expect(failure, isA<ServerFailure>());
      expect(failure.message, 'campo requerido, formato inválido');
    });
  });
}
