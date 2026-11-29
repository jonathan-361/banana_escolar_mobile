# Changelog

## [1.0.1] - 2026-12-01
### Changed
- `profile`: la feature ahora tiene sus propias capas `domain` y `data`, alineándose con el resto de features. `ProfilePage` ya no depende directamente de providers de `users` ni de `auth` para sus acciones; todo pasa por `profileRepositoryProvider` y `profileActionsProvider`.
- `assistant`: el datasource renombrado de `AssistantApiService` (en `data/services/`) a `AssistantRemoteDataSource` (en `data/datasources/`), consistente con la convención de `auth`, `reports` y `users`.

### Fixed
- `clean_architecture_test.dart`: importación rota tras el renombrado del datasource de `assistant`.
- `integration_test/app_test.dart`: agregado stub y override de `profileRepositoryProvider` para mantener el test completamente aislado de red.

---

## [1.0.0] - 2026-11-27
### Added
- Autenticación JWT con renovación automática y almacenamiento seguro en Keystore.
- Gestión de reportes por rol (Solicitante, Técnico, Administrador).
- Modo offline con caché local en SharedPreferences y tema claro/oscuro.
- Asistente automático de preguntas frecuentes (FAQ).
