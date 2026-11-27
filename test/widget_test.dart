import 'package:banana_escolar/app/di/providers.dart';
import 'package:banana_escolar/app/router/app_routes.dart';
import 'package:banana_escolar/app/router/auth_redirect.dart';
import 'package:banana_escolar/features/auth/domain/entities/user.dart';
import 'package:banana_escolar/features/auth/domain/repositories/auth_repository.dart';
import 'package:banana_escolar/features/auth/presentation/login_page.dart';
import 'package:banana_escolar/features/reports/domain/entities/report.dart';
import 'package:banana_escolar/shared/presentation/widgets/badges.dart';
import 'package:banana_escolar/shared/presentation/widgets/states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthRepository implements AuthRepository {
  User? currentUser;
  bool loginCalled = false;

  @override
  Future<User> login({required String correo, required String password}) async {
    loginCalled = true;
    currentUser = User(
      id: 1,
      nombre: 'Jonathan Demo',
      correo: correo,
      rol: UserRole.usuario,
      activo: true,
    );
    return currentUser!;
  }

  @override
  Future<User?> restore() async => currentUser;

  @override
  Future<void> logout() async {
    currentUser = null;
  }
}

void main() {
  group('Componentes visuales compartidos', () {
    testWidgets('StatusChip y PriorityChip renderizan sus etiquetas', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                StatusChip(status: ReportStatus.enProceso),
                PriorityChip(priority: Priority.alta),
              ],
            ),
          ),
        ),
      );

      expect(find.text('En proceso'), findsOneWidget);
      expect(find.text('Prioridad Alta'), findsOneWidget);
    });

    testWidgets('ErrorView muestra el mensaje y ejecuta onRetry', (
      tester,
    ) async {
      var retried = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorView(
              message: 'Sin conexión a internet',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );

      expect(find.text('Sin conexión a internet'), findsOneWidget);
      await tester.tap(find.text('Reintentar'));
      expect(retried, isTrue);
    });
  });

  group('LoginPage', () {
    testWidgets('valida campos vacíos y contraseña menor a 8 caracteres', (
      tester,
    ) async {
      final fakeRepo = _FakeAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
          child: const MaterialApp(home: LoginPage()),
        ),
      );

      await tester.tap(find.text('Entrar al sistema'));
      await tester.pumpAndSettle();

      expect(find.text('Escribe tu correo.'), findsOneWidget);
      expect(
        find.text('La contraseña debe tener al menos 8 caracteres.'),
        findsOneWidget,
      );
      expect(fakeRepo.loginCalled, isFalse);
    });

    testWidgets('envía credenciales válidas al repositorio', (tester) async {
      final fakeRepo = _FakeAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(fakeRepo)],
          child: const MaterialApp(home: LoginPage()),
        ),
      );

      await tester.enterText(
        find.byType(TextFormField).first,
        'alumno@banana.local',
      );
      await tester.enterText(find.byType(TextFormField).last, 'Password123!');
      await tester.tap(find.text('Entrar al sistema'));
      await tester.pumpAndSettle();

      expect(fakeRepo.loginCalled, isTrue);
    });
  });

  group('resolveAuthRedirect (Guards de navegación)', () {
    const alumno = User(
      id: 1,
      nombre: 'Alumno',
      correo: 'a@b.com',
      rol: UserRole.usuario,
      activo: true,
    );
    const tecnico = User(
      id: 2,
      nombre: 'Técnico',
      correo: 't@b.com',
      rol: UserRole.tecnico,
      activo: true,
    );

    test('redirige a /splash mientras auth está cargando', () {
      final redirect = resolveAuthRedirect(
        auth: const AsyncLoading<User?>(),
        matchedLocation: AppRoutePaths.reports,
      );
      expect(redirect, AppRoutePaths.splash);
    });

    test('redirige a /login cuando no hay sesión', () {
      final redirect = resolveAuthRedirect(
        auth: const AsyncData<User?>(null),
        matchedLocation: AppRoutePaths.reports,
      );
      expect(redirect, AppRoutePaths.login);
    });

    test('bloquea /new-report a roles distintos de usuario', () {
      final redirect = resolveAuthRedirect(
        auth: const AsyncData<User?>(tecnico),
        matchedLocation: AppRoutePaths.newReport,
      );
      expect(redirect, AppRoutePaths.reports);
    });

    test('permite /new-report al rol usuario', () {
      final redirect = resolveAuthRedirect(
        auth: const AsyncData<User?>(alumno),
        matchedLocation: AppRoutePaths.newReport,
      );
      expect(redirect, isNull);
    });
  });
}
