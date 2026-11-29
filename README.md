# 🍌 Banana Escolar — App móvil (Flutter)

Aplicación móvil para **reportar y dar seguimiento a incidencias escolares** (fallas de equipo, instalaciones, etc.). Se conecta a la API REST de Banana Escolar (NestJS + Prisma + MySQL) y adapta su interfaz y permisos según el rol del usuario.

- **Paquete:** `banana_escolar` · **Versión:** `1.0.0+1` · **Dart SDK:** `^3.13.4`
- **Plataforma principal:** Android (el proyecto también contiene carpetas `web/` y `windows/` generadas por Flutter)

---

## Tabla de contenido

1. [Funcionalidades](#1-funcionalidades)
2. [Stack tecnológico](#2-stack-tecnológico)
3. [Arquitectura](#3-arquitectura)
4. [Estructura del proyecto](#4-estructura-del-proyecto)
5. [Requisitos previos](#5-requisitos-previos)
6. [Configuración y ejecución](#6-configuración-y-ejecución)
7. [Comandos útiles](#7-comandos-útiles)
8. [Roles y navegación](#8-roles-y-navegación)
9. [Consumo de la API](#9-consumo-de-la-api)
10. [Autenticación y seguridad](#10-autenticación-y-seguridad)
11. [Modo offline y almacenamiento local](#11-modo-offline-y-almacenamiento-local)
12. [Tema (claro / oscuro)](#12-tema-claro--oscuro)
13. [Pruebas](#13-pruebas)
14. [Generar versiones de release (APK / AAB)](#14-generar-versiones-de-release-apk--aab)
15. [Versionado](#15-versionado)
16. [Permisos de Android](#16-permisos-de-android)
17. [Solución de problemas](#17-solución-de-problemas)
18. [Cómo agregar una nueva funcionalidad](#18-cómo-agregar-una-nueva-funcionalidad)

---

## 1. Funcionalidades

| Módulo | Qué hace |
|---|---|
| **Autenticación** | Inicio de sesión con correo y contraseña, restauración automática de sesión al abrir la app, renovación transparente del token y cierre de sesión. |
| **Reportes** | Listado paginado con búsqueda y filtro por estado (Pendiente / En proceso / Completado), detalle de reporte, creación de reportes, asignación de técnico, cambio de estado y registro de solución. |
| **Asistente (FAQ)** | Chat de preguntas frecuentes. Si la respuesta sugiere crear un reporte, ofrece un acceso directo a esa pantalla. |
| **Perfil** | Datos del usuario, disponibilidad (técnicos), alta de técnicos (administrador), selector de tema, versión de la app y cierre de sesión. |
| **Offline (lectura)** | Si no hay red, muestra los últimos reportes, detalles y categorías consultados. |

## 2. Stack tecnológico

| Área | Tecnología |
|---|---|
| Framework | Flutter (Material 3) |
| Estado e inyección de dependencias | `flutter_riverpod` ^3.5 |
| Navegación | `go_router` ^18 (rutas con nombre, guards y shell con pestañas) |
| HTTP | `dio` ^5.11 con interceptor de autenticación |
| Almacenamiento seguro (tokens) | `flutter_secure_storage` ^11 (Keystore en Android / Keychain en iOS) |
| Caché ligera y preferencias | `shared_preferences` ^2.5 |
| Formato de fechas (es) | `intl` ^0.20 |
| Versión de la app en runtime | `package_info_plus` ^10 |
| Pruebas | `flutter_test`, `integration_test` |
| Calidad | `flutter_lints` ^6 (ver `analysis_options.yaml`) |

> `pubspec.yaml` declara además paquetes que **aún no se usan en el código** (`provider`, `image_picker`, `url_launcher`, `flutter_local_notifications`, `logger`, `shimmer`, `flutter_spinkit`, `flutter_svg`, `lucide_icons_flutter`, `reel_text`). Están reservados para funcionalidades futuras (por ejemplo, adjuntar fotos o notificaciones).

## 3. Arquitectura

El proyecto sigue una **arquitectura por funcionalidades (feature-first) con capas inspiradas en Clean Architecture** (`domain` / `data` / `presentation`), usando **Riverpod** para estado e inyección de dependencias y el **patrón Repository** para aislar el origen de los datos.

```mermaid
flowchart LR
    UI["Presentation<br/>Pages / Widgets<br/>(ConsumerWidget)"] --> P["Providers / Controllers<br/>(Riverpod Notifier)"]
    P --> R["Domain<br/>Repository (interface)"]
    R -. implementa .-> RI["Data<br/>RepositoryImpl"]
    RI --> RDS["Remote DataSource / Service<br/>(Dio)"]
    RI --> LDS["Local DataSource<br/>(SharedPreferences)"]
    RDS --> API[("API REST NestJS")]
    RI --> TS["TokenStorage<br/>(SecureStorage)"]
```

### Responsabilidad de cada capa

| Capa | Contiene | Reglas |
|---|---|---|
| **`domain/`** | Entidades (`User`, `Report`, `Category`, `Technician`, `Faq`…) e **interfaces** de repositorio (`abstract interface class`). | Dart puro; no conoce Dio, JSON ni Flutter. |
| **`data/`** | `DataSource`/`Service` (llamadas HTTP, mapeo JSON → entidad), `RepositoryImpl` (implementa la interfaz, traduce errores y gestiona la caché). | Es la única capa que habla con la red y con el almacenamiento. |
| **`presentation/`** | Páginas, widgets, controllers/providers de Riverpod y extensiones de UI (etiquetas en español). | No llama a Dio directamente; usa repositorios mediante providers. |
| **`app/`** | `BananaApp`, tema, router, shell de navegación y **grafo de inyección** (`di/providers.dart`). | Compone todo. |
| **`core/`** | Config, errores, cliente HTTP, almacenamiento de tokens, utilidades. | Código transversal sin lógica de negocio. |
| **`shared/`** | Widgets reutilizables (`StatusChip`, `PriorityChip`, `ErrorView`, `EmptyView`, `SectionCard`, `InfoRow`). | Sin dependencia de una feature concreta. |

### Grafo de dependencias (`app/di/providers.dart`)

```
sharedPreferencesProvider ──(override en main.dart)──┐
tokenStorageProvider ──► dioProvider ──► authRepositoryProvider
                                    ├──► reportRepositoryProvider (+ ReportLocalDataSource)
                                    ├──► userRepositoryProvider
                                    └──► assistantRepositoryProvider
packageInfoProvider (FutureProvider<PackageInfo>)
```

Gracias a que la UI depende de **interfaces**, en las pruebas basta con sobrescribir un provider con un repositorio falso (`overrideWithValue`).

### Manejo de errores

Los errores de Dio se convierten en una jerarquía sellada (`sealed class AppFailure`) mediante `mapDioToFailure`:

| Falla | Cuándo ocurre |
|---|---|
| `NetworkFailure` | Sin conexión o `connectionTimeout`. |
| `TimeoutFailure` | `receiveTimeout` / `sendTimeout`. |
| `UnauthorizedFailure` | HTTP 401. |
| `ServerFailure` | La API respondió con un mensaje de error (se admite `message` como texto o lista). |
| `UnexpectedFailure` | Cualquier otro caso. |

La UI solo muestra `failure.message` (ya en español).

### Flujo de arranque y sesión

1. `main.dart` inicializa el formato de fechas en español, obtiene `SharedPreferences` y lo inyecta en `ProviderScope`.
2. `BananaApp` crea `MaterialApp.router` con el router y el modo de tema.
3. `AuthController.build()` llama a `restore()`: si hay un access token guardado, consulta `GET /auth/me`.
4. El router (`resolveAuthRedirect`) decide a dónde ir: `/splash` mientras carga, `/login` sin sesión, `/reports` con sesión.
5. Cuando cambia el estado de autenticación, `RouterRefreshNotifier` fuerza la reevaluación de las redirecciones.

## 4. Estructura del proyecto

```
banana_mobile/
├── lib/
│   ├── main.dart                         # Punto de entrada (ProviderScope + prefs)
│   ├── app/
│   │   ├── app.dart                      # BananaApp (MaterialApp.router, temas)
│   │   ├── home_shell.dart               # Scaffold + NavigationBar por rol
│   │   ├── theme.dart                    # Tema claro/oscuro Material 3
│   │   ├── theme_provider.dart           # Modo de tema persistido
│   │   ├── di/providers.dart             # Inyección de dependencias
│   │   └── router/
│   │       ├── app_router.dart           # GoRouter + StatefulShellRoute
│   │       ├── app_routes.dart           # Paths y nombres de rutas
│   │       ├── auth_redirect.dart        # Guards según sesión y rol
│   │       └── routes/                   # auth / reports / profile / assistant
│   ├── core/
│   │   ├── config/app_config.dart        # API_BASE_URL (--dart-define)
│   │   ├── errors/                       # AppFailure, ApiException
│   │   ├── network/api_client.dart       # Dio + AuthInterceptor
│   │   ├── storage/token_storage.dart    # Tokens en almacenamiento seguro
│   │   └── utils/formatters.dart         # Fechas en español
│   ├── features/
│   │   ├── auth/         {domain, data, presentation}
│   │   ├── reports/      {domain, data, presentation}
│   │   ├── users/        {domain, data, presentation}
│   │   ├── assistant/    {domain, data, presentation}
│   │   └── profile/      {presentation}
│   └── shared/presentation/widgets/      # badges.dart, states.dart
├── test/                                 # Unitarias y de widgets
├── integration_test/app_test.dart        # Flujo completo en dispositivo
├── android/                              # Proyecto nativo (firma, manifest, R8)
├── CHANGELOG.md
├── pubspec.yaml
└── analysis_options.yaml
```

Cada feature con capas sigue el mismo patrón:

```
features/<feature>/
├── domain/
│   ├── entities/        # Modelos de negocio
│   └── repositories/    # Interfaces (contratos)
├── data/
│   ├── datasources/     # (o services/) Dio y/o almacenamiento local
│   └── repositories/    # Implementaciones
└── presentation/        # Pages, providers/controllers, extensiones de UI
```

## 5. Requisitos previos

- **Flutter SDK** con **Dart ≥ 3.13.4** (`flutter --version` para verificar).
- **JDK 17** (el proyecto compila con Java/Kotlin 17).
- **Android Studio** (SDK de Android y un emulador) o un dispositivo físico con depuración USB.
- **Backend de Banana Escolar** accesible (ver sección 6). Sin API no se puede iniciar sesión.
- Para generar versiones de release: `keytool` (incluido en el JDK) y tu propio keystore (ver sección 14).

Verifica el entorno con:

```bash
flutter doctor
```

## 6. Configuración y ejecución

### 6.1 Instalar dependencias

```bash
flutter pub get
```

### 6.2 Configurar la URL de la API

La URL base se inyecta en compilación con `--dart-define` (clase `AppConfig`). **Valor por defecto:**

```
https://banana-escolar-api.onrender.com/v1
```

| Escenario | Comando |
|---|---|
| API desplegada (por defecto) | `flutter run` |
| Emulador Android → API local | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/v1` |
| Dispositivo físico → API local en la misma red | `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000/v1` |
| API en otro servidor HTTPS | `flutter run --dart-define=API_BASE_URL=https://mi-api.com/v1` |

> ⚠️ **HTTP en Android:** el `AndroidManifest.xml` **no** habilita tráfico sin cifrar (`usesCleartextTraffic`), por lo que Android 9+ bloqueará `http://`. Para probar con una API local por HTTP, habilítalo **solo** en `android/app/src/debug/AndroidManifest.xml` (atributo `android:usesCleartextTraffic="true"` en `<application>`). Nunca en release.
>
> ⚠️ **No uses `--dart-define` para secretos**: los valores quedan dentro del binario. Solo se usa para la URL pública de la API.

> ℹ️ Si la API está en un plan gratuito de Render, la primera petición puede tardar mientras el servicio "despierta". El cliente espera hasta 12 s para conectar y 20 s para recibir respuesta.

### 6.3 Ejecutar

```bash
flutter devices            # listar dispositivos/emuladores
flutter run                # ejecutar en el dispositivo por defecto
flutter run -d <id>        # ejecutar en uno específico
```

En modo **debug**, la pantalla de login muestra una tarjeta con **cuentas de demostración** (administrador, técnico y usuario) que rellenan el formulario con un toque. Esa tarjeta está protegida con `kDebugMode`, por lo que **no aparece en builds de release**. Los usuarios deben existir en la base de datos de la API (seed del backend).

## 7. Comandos útiles

| Objetivo | Comando |
|---|---|
| Instalar dependencias | `flutter pub get` |
| Ejecutar en debug | `flutter run` |
| Ejecutar con otra API | `flutter run --dart-define=API_BASE_URL=<url>` |
| Análisis estático | `flutter analyze` |
| Formatear código | `dart format lib test integration_test` |
| Pruebas unitarias y de widgets | `flutter test` |
| Pruebas con cobertura | `flutter test --coverage` |
| Prueba de integración | `flutter test integration_test/app_test.dart -d <id_dispositivo>` |
| APK de release | ver [sección 14](#14-generar-versiones-de-release-apk--aab) |
| Limpiar compilaciones | `flutter clean && flutter pub get` |
| Ver dependencias desactualizadas | `flutter pub outdated` |

## 8. Roles y navegación

La API define tres roles (`ADMIN`, `TECNICO`, `USUARIO`) que la app mapea al enum `UserRole`. La barra inferior (`HomeShell`) cambia según el rol.

| Capacidad | Solicitante (`usuario`) | Técnico (`tecnico`) | Administrador (`admin`) |
|---|:---:|:---:|:---:|
| Pestaña de reportes | **Mis reportes** | **Mi bandeja** | **Historial general** |
| Crear reportes (pestaña "Nuevo reporte") | ✅ | ❌ | ❌ |
| Ver detalle de reportes | ✅ | ✅ | ✅ |
| Marcar en proceso / registrar solución | ❌ | ✅ (solo si está asignado a él) | ✅ |
| Asignar técnico a un reporte | ❌ | ❌ | ✅ |
| Cambiar su disponibilidad | ❌ | ✅ | ❌ |
| Dar de alta técnicos | ❌ | ❌ | ✅ |
| Usar el asistente (FAQ) | ✅ | ✅ | ✅ |

### Mapa de rutas (`go_router`)

| Ruta | Nombre | Pantalla | Notas |
|---|---|---|---|
| `/splash` | `splash` | `SplashPage` | Visible mientras se restaura la sesión. |
| `/login` | `login` | `LoginPage` | Solo sin sesión. |
| `/reports` | `reports` | `ReportsPage` | Rama 0 del shell. |
| `/reports/:id` | `report-detail` | `ReportDetailPage` | Se abre sobre el navegador raíz (sin barra inferior). |
| `/new-report` | `new-report` | `NewReportPage` | Rama 1; **bloqueada** para técnico y admin. |
| `/profile` | `profile` | `ProfilePage` | Rama 2. |
| `/assistant` | `assistant` | `AssistantPage` | Sobre el navegador raíz; devuelve `create_report` si el usuario decide crear un reporte. |

Las pestañas usan `StatefulShellRoute.indexedStack`, por lo que **cada pestaña conserva su estado** al cambiar entre ellas.

## 9. Consumo de la API

Cliente configurado en `core/network/api_client.dart`: `baseUrl` desde `AppConfig`, `connectTimeout` 12 s, `receiveTimeout` 20 s, cabecera `Accept: application/json`.

| Feature | Método y ruta | Uso |
|---|---|---|
| Auth | `POST /auth/login` | Iniciar sesión (devuelve `accessToken`, `refreshToken`, `user`). |
| Auth | `GET /auth/me` | Restaurar sesión. |
| Auth | `POST /auth/refresh` | Renovar tokens (lo hace el interceptor). |
| Auth | `POST /auth/logout` | Revocar sesión. |
| Reportes | `GET /reports` (`page`, `limit`, `status`, `search`) | Listado paginado. |
| Reportes | `GET /reports/:id` | Detalle. |
| Reportes | `POST /reports` | Crear reporte. |
| Reportes | `PATCH /reports/:id/assignment` | Asignar técnico. |
| Reportes | `PATCH /reports/:id/status` | Cambiar estado. |
| Reportes | `POST /reports/:id/solution` | Registrar solución. |
| Reportes | `GET /categories` | Categorías para el formulario. |
| Usuarios | `GET /users/technicians` | Listar técnicos. |
| Usuarios | `POST /users/technicians` | Crear técnico (admin). |
| Usuarios | `PATCH /users/me/availability` | Cambiar disponibilidad. |
| Asistente | `GET /assistant/faqs` | Preguntas frecuentes. |
| Asistente | `POST /assistant/ask` | Preguntar al asistente. |

> El prefijo `/v1` forma parte de `API_BASE_URL`.

## 10. Autenticación y seguridad

### Flujo JWT con renovación automática (`AuthInterceptor`)

1. **`onRequest`**: lee el access token de `TokenStorage` y agrega `Authorization: Bearer <token>`.
2. **`onError`**: ante un **401** (excepto en rutas `/auth/*` y evitando reintentos infinitos con `extra['retried']`):
   - Llama a `POST /auth/refresh` con una instancia de Dio **independiente** (para no re-entrar al interceptor).
   - Si varias peticiones fallan a la vez, **comparten una sola renovación** (`_refreshing`).
   - Guarda el nuevo par de tokens y **reintenta** la petición original.
   - Si el refresh devuelve 401, se limpia la sesión local.

### Buenas prácticas aplicadas

- Tokens guardados en **almacenamiento seguro del sistema** (nunca en `SharedPreferences`).
- `logout()` limpia la sesión local **siempre** (`finally`), aunque falle la revocación remota.
- Control de acceso por rol en la UI **y** en el router (guard de `/new-report`). La autorización real la sigue aplicando la API.
- Validación de formularios en cliente (contraseña mínima de 8 caracteres, descripción hasta 2000 caracteres, pregunta del asistente hasta 300).
- Cuentas de demostración visibles **solo en debug** (`kDebugMode`).
- `android:allowBackup="false"` para evitar respaldos de datos de la app.
- Release con **R8/ProGuard** (`isMinifyEnabled` e `isShrinkResources`) y ofuscación de Dart (ver sección 14).
- Archivos sensibles excluidos de Git: `key.properties`, `*.jks`, `*.keystore`.
- Sin tráfico HTTP en claro en el manifiesto principal.

## 11. Modo offline y almacenamiento local

La app **siempre consulta primero al servidor**; la caché solo se usa como **respaldo ante `NetworkFailure` o `TimeoutFailure`** (implementado en `ReportRepositoryImpl` con `ReportLocalDataSource`).

| Dato | Clave en `SharedPreferences` | Notas |
|---|---|---|
| Categorías | `cache_reports_categories_v1` | Compartida. |
| Listado de reportes | `cache_reports_list_v2_u<userId>_p<página>_<estado>` | **Por usuario**, página y filtro de estado. No se guarda si hay búsqueda activa. |
| Detalle de reporte | `cache_report_detail_v2_<id>` | Último detalle consultado. |
| Modo de tema | `banana_theme_mode_v1` | `light`, `dark` o `system`. |

Tokens de sesión: `banana_access_token` y `banana_refresh_token` en `flutter_secure_storage`.

> Alcance actual: **lectura offline**. Crear reportes, cambiar estados y registrar soluciones **requieren conexión**.

## 12. Tema (claro / oscuro)

- `buildAppTheme()` y `buildDarkAppTheme()` en `app/theme.dart` (Material 3, `ColorScheme.fromSeed`).
- Colores de marca: amarillo banana `#F0B429`, tinta `#0F172A`, hoja `#2B8A3E`.
- El usuario elige **Sistema / Claro / Oscuro** en *Mi perfil*; la elección se guarda con `ThemeModeController` y se restaura al abrir la app.

## 13. Pruebas

```bash
flutter test                                              # unitarias + widgets
flutter test integration_test/app_test.dart -d <id>       # integración
```

| Archivo | Tipo | Qué valida |
|---|---|---|
| `test/clean_architecture_test.dart` | Unitaria | Mapeos JSON → dominio (usuario, reportes paginados, FAQ y respuesta del asistente) y conversión de errores de Dio a `AppFailure`. |
| `test/widget_test.dart` | Widget / unitaria | `StatusChip`, `PriorityChip`, `ErrorView`; validaciones y envío de `LoginPage`; **guards de navegación** (`resolveAuthRedirect`). |
| `integration_test/app_test.dart` | Integración | Flujo completo **Login → Lista de reportes → Perfil → Logout** con repositorios simulados (*stubs*). |

Las pruebas no necesitan backend: sobrescriben los providers de repositorios con implementaciones falsas.

## 14. Generar versiones de release (APK / AAB)

### 14.1 Crear el keystore (una sola vez)

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Guarda una copia segura **fuera del repositorio**. Si lo pierdes no podrás actualizar la app firmada con esa clave.

### 14.2 Crear `android/key.properties`

```properties
storePassword=<contraseña del keystore>
keyPassword=<contraseña de la clave>
keyAlias=upload
storeFile=<ruta absoluta o relativa al .jks>
```

> `key.properties`, `*.jks` y `*.keystore` están en `android/.gitignore`. **Nunca los subas ni los compartas** (tampoco en capturas o archivos de código exportados).

`android/app/build.gradle.kts` lee este archivo, define `signingConfigs.release` y aplica en `buildTypes.release`: firma de release, `isMinifyEnabled = true`, `isShrinkResources = true` y reglas en `proguard-rules.pro`. **Sin `key.properties` el build de release falla.**

### 14.3 Compilar

```bash
# APK firmado
flutter build apk --release --obfuscate --split-debug-info=build/debug-info

# App Bundle (Google Play)
flutter build appbundle --release --obfuscate --split-debug-info=build/debug-info
```

Si quieres apuntar a otra API: agrega `--dart-define=API_BASE_URL=https://...`.

| Artefacto | Ubicación |
|---|---|
| APK | `build/app/outputs/flutter-apk/app-release.apk` |
| AAB | `build/app/outputs/bundle/release/app-release.aab` |
| Símbolos de depuración | `build/debug-info/` (**conservar** para desofuscar errores) |

### 14.4 Verificar la firma

```bash
apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk
```

## 15. Versionado

- Versión definida en `pubspec.yaml`: `version: <MAJOR.MINOR.PATCH>+<build>` (ej. `1.0.0+1`).
  - Android: `versionName` = parte semántica, `versionCode` = número de build (`flutter.versionName` / `flutter.versionCode`).
  - `+<build>` debe **aumentar en cada publicación**.
- La pantalla de perfil muestra la versión real leyéndola con `package_info_plus`.
- Los cambios se registran en [`CHANGELOG.md`](CHANGELOG.md).
- Convención sugerida para commits: Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`).

Para etiquetar una versión:

```bash
git tag -a v1.0.0 -m "Release móvil v1.0.0"
git push origin v1.0.0
```

## 16. Permisos de Android

Declarados en `android/app/src/main/AndroidManifest.xml`:

| Permiso | Estado de uso |
|---|---|
| `INTERNET` | **En uso** (consumo de la API). |
| `ACCESS_NETWORK_STATE` | Reservado. |
| `CAMERA` (`uses-feature camera required=false`) | Reservado para adjuntar fotos. |
| `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE` (hasta API 32) | Reservado para elegir imágenes. |
| `POST_NOTIFICATIONS` | Reservado para notificaciones locales. |

Actualmente la app **no solicita permisos peligrosos en tiempo de ejecución** y solo muestra los adjuntos existentes como aviso (la carga de fotos desde el móvil aún no está implementada). Si se activan esas funciones, solicita los permisos en runtime y elimina del manifiesto los que no se usen (principio de mínimo privilegio).

## 17. Solución de problemas

| Síntoma | Causa probable | Solución |
|---|---|---|
| "No se pudo conectar con el servidor. Revisa tu red." | API caída, URL incorrecta o sin red. | Revisa `API_BASE_URL`; en emulador usa `10.0.2.2`, no `localhost`. |
| Falla con `http://` en Android | Tráfico sin cifrar bloqueado. | Usa HTTPS o habilita cleartext **solo en debug** (sección 6.2). |
| "El servidor tardó demasiado en responder." | Servicio en frío (plan gratuito) o API lenta. | Reintenta; la primera petición puede demorar. |
| "Tu sesión expiró…" y vuelve al login | Refresh token inválido o expirado. | Inicia sesión de nuevo. |
| `flutter build apk --release` falla por `key.properties` | Falta el archivo o una propiedad. | Crea `android/key.properties` (sección 14.2). |
| La app abre en blanco tras cambiar dependencias | Caché de compilación. | `flutter clean && flutter pub get`. |
| Datos de otro usuario no aparecen offline | La caché se separa por `userId`. | Es el comportamiento esperado. |

## 18. Cómo agregar una nueva funcionalidad

1. Crea `lib/features/<nombre>/{domain,data,presentation}`.
2. **Domain:** define la entidad y la interfaz `abstract interface class <Nombre>Repository`.
3. **Data:** crea el `DataSource` (Dio) y `<Nombre>RepositoryImpl`; convierte errores con `mapDioToFailure`.
4. **DI:** registra el repositorio en `app/di/providers.dart`.
5. **Presentation:** crea providers/controllers (`FutureProvider`, `Notifier`, `AsyncNotifier`) y las páginas con `ConsumerWidget`.
6. **Router:** agrega paths y nombres en `app_routes.dart` y la ruta en `router/routes/`; si es privada o depende del rol, añade la regla en `auth_redirect.dart`.
7. **Pruebas:** agrega pruebas de mapeo, de widgets y, si aplica, extiende el flujo de integración usando repositorios falsos.

---

*Proyecto académico/profesional — Banana Escolar. Backend: API REST NestJS + Prisma + MySQL.*