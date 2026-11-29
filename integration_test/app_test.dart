import 'package:banana_escolar/app/app.dart';
import 'package:banana_escolar/app/di/providers.dart';
import 'package:banana_escolar/features/assistant/domain/entities/assistant_entities.dart';
import 'package:banana_escolar/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:banana_escolar/features/auth/domain/entities/user.dart';
import 'package:banana_escolar/features/auth/domain/repositories/auth_repository.dart';
import 'package:banana_escolar/features/profile/domain/repositories/profile_repository.dart';
import 'package:banana_escolar/features/reports/domain/entities/category.dart';
import 'package:banana_escolar/features/reports/domain/entities/report.dart';
import 'package:banana_escolar/features/reports/domain/repositories/report_repository.dart';
import 'package:banana_escolar/features/users/domain/entities/technician.dart';
import 'package:banana_escolar/features/users/domain/repositories/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubAuthRepo implements AuthRepository {
  User? _user;

  @override
  Future<User> login({required String correo, required String password}) async {
    _user = User(
      id: 1,
      nombre: 'Alumno Prueba',
      correo: correo,
      rol: UserRole.usuario,
      activo: true,
    );
    return _user!;
  }

  @override
  Future<User?> restore() async => _user;

  @override
  Future<void> logout() async => _user = null;
}

class _StubReportRepo implements ReportRepository {
  @override
  Future<PaginatedReports> list({
    int page = 1,
    int limit = 50,
    ReportStatus? status,
    String? search,
    int? userId,
  }) async {
    return const PaginatedReports(
      page: 1,
      totalPages: 1,
      total: 1,
      data: [
        Report(
          id: 1,
          folio: 'REP-2026-00001',
          usuarioId: 1,
          categoriaId: 1,
          tecnicoId: null,
          descripcion: 'Proyector sin señal HDMI',
          ubicacion: 'Aula 102',
          prioridad: Priority.alta,
          estado: ReportStatus.pendiente,
          creadoEn: null,
          categoriaNombre: 'Audiovisual',
          solicitanteNombre: 'Alumno Prueba',
          tecnicoNombre: null,
          solucion: null,
          adjuntos: [],
        ),
      ],
    );
  }

  @override
  Future<Report> detail(int id) async => (await list()).data.first;

  @override
  Future<List<Category>> categories() async => const [
    Category(id: 1, nombre: 'Audiovisual'),
  ];

  @override
  Future<Report> create({
    required int categoriaId,
    int? tecnicoId,
    required String descripcion,
    required String ubicacion,
    required Priority prioridad,
  }) async => (await list()).data.first;

  @override
  Future<Report> assignTechnician(int id, int tecnicoId) async =>
      (await list()).data.first;

  @override
  Future<Report> changeStatus(int id, ReportStatus status) async =>
      (await list()).data.first;

  @override
  Future<Report> resolve(
    int id, {
    required String descripcion,
    String? observaciones,
  }) async => (await list()).data.first;
}

class _StubUserRepo implements UserRepository {
  @override
  Future<List<Technician>> technicians() async => const [];

  @override
  Future<bool> setMyAvailability(bool disponible) async => disponible;

  @override
  Future<Technician> createTechnician({
    required String nombre,
    required String correo,
    required String password,
  }) => throw UnimplementedError();
}

class _StubAssistantRepo implements AssistantRepository {
  @override
  Future<List<Faq>> faqs() async => const [];

  @override
  Future<AssistantAnswer> ask(String message) async => const AssistantAnswer(
    type: 'faq',
    answer: 'Respuesta de prueba',
    faqId: 1,
    suggestedAction: null,
  );
}

class _StubProfileRepo implements ProfileRepository {
  @override
  Future<bool> setMyAvailability(bool disponible) async => disponible;

  @override
  Future<List<Technician>> technicians() async => const [];

  @override
  Future<Technician> createTechnician({
    required String nombre,
    required String correo,
    required String password,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> logout() async {}

  @override
  Future<User> me() async => const User(
        id: 1,
        nombre: 'Alumno Prueba',
        correo: 'alumno@banana.local',
        rol: UserRole.usuario,
        activo: true,
      );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Flujo completo: Login -> Lista de reportes -> Perfil -> Logout',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authRepositoryProvider.overrideWithValue(_StubAuthRepo()),
            reportRepositoryProvider.overrideWithValue(_StubReportRepo()),
            userRepositoryProvider.overrideWithValue(_StubUserRepo()),
            assistantRepositoryProvider.overrideWithValue(_StubAssistantRepo()),
            profileRepositoryProvider.overrideWithValue(_StubProfileRepo()),
          ],
          child: const BananaApp(),
        ),
      );

      await tester.pumpAndSettle();

      // 1. Inicia sesión
      expect(find.text('Inicia sesión'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).first,
        'alumno@banana.local',
      );
      await tester.enterText(find.byType(TextFormField).last, 'Alumno123!');
      await tester.tap(find.text('Entrar al sistema'));
      await tester.pumpAndSettle();

      // 2. Verifica bandeja de reportes
      expect(find.text('REP-2026-00001'), findsOneWidget);
      expect(find.text('Proyector sin señal HDMI'), findsOneWidget);

      // 3. Navega a Mi perfil y cierra sesión
      await tester.tap(find.text('Mi perfil'));
      await tester.pumpAndSettle();
      expect(find.text('Alumno Prueba'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Cerrar sesión'), 200);
      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();

      expect(find.text('Inicia sesión'), findsOneWidget);
    },
  );
}
