# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

All commands use FVM. Use `fvm flutter` / `fvm dart` instead of `flutter` / `dart`.

```bash
# Get dependencies
fvm flutter pub get

# Code generation (run after adding/changing @riverpod / @freezed / @TypedGoRoute annotations)
fvm dart run build_runner build --delete-conflicting-outputs

# Watch mode (auto-regenerate during development)
fvm dart run build_runner watch --delete-conflicting-outputs

# Run the app (dev: API 接続先を config/dev.json から注入)
# 初回は config/dev.example.json を config/dev.json にコピーして Mac の IP を記入する
fvm flutter run --dart-define-from-file=config/dev.json
# Android Studio: 実行構成 "dev"（.run/dev.run.xml）を選んで Run / Debug

# Run tests
fvm flutter test

# Run a single test file
fvm flutter test test/widget_test.dart

# Analyze (lint)
fvm flutter analyze

# Build
fvm flutter build apk        # Android
fvm flutter build ios        # iOS
fvm flutter build macos      # macOS
fvm flutter build web        # Web
```

## Architecture

4-layer MVC: **View → Controller → Repository → Service**

```
lib/
├── main.dart                    # ProviderScope + runApp
├── app.dart                     # MaterialApp.router (ConsumerWidget)
├── models/                      # Domain models only (@freezed, no fromJson)
├── dto/
│   ├── requests/                # API request bodies (1 file per class)
│   ├── responses/               # API response shapes (fromJson + toDomain())
│   └── shared/                  # Classes shared by both requests and responses
├── views/                       # HookConsumerWidget screens
├── controllers/                 # @riverpod AsyncNotifier / function providers
├── repositories/                # Data access layer wrapping Service
├── services/                    # External I/O (currently mocked, future HTTP)
└── core/
    ├── constants/               # AppConstants (splashDuration, mockApiDelay, etc.)
    ├── router/                  # @TypedGoRoute + @riverpod GoRouter
    ├── theme/                   # AppTheme.light()
    └── validators/              # Pure validator functions (auth_validators.dart, etc.)
```

**Layer boundaries:**

| Layer | May know | Must NOT know |
|---|---|---|
| View | Controller state & public methods | Repository, Service |
| Controller | Repository | Service, widgets |
| Repository | Service, Model | View, Controller |
| Service | Model, DTO | View, Controller, Repository |

**Key packages:** `hooks_riverpod 3.x`, `riverpod_annotation 4.x`, `freezed 3.x`, `go_router 17.x + go_router_builder 4.x`, `dio 5.x`

## Model vs DTO

- `models/` — Domain models referenced by Controller State. No `fromJson` (JSON is the API's concern, not the domain's).
- `dto/responses/` — API response shapes. Have `fromJson` and a `toDomain()` extension that converts to the domain model.
- `dto/requests/` — API request bodies. Have `toJson` (via `fromJson` factory for Freezed codegen). 1 file per class.
- `dto/shared/` — Classes referenced by both requests and responses.

**Conversion rule:** DTOs must not leak past the Service layer. Service converts `ResponseDto → DomainModel` via `toDomain()` before returning to Repository.

```dart
// ✅ Service converts internally
Future<Post> fetchPost(int id) async {
  final response = await _api.getPost(id);  // PostResponse (DTO)
  return response.toDomain();               // Post (domain model)
}
```

## Riverpod 3.x notes

- Function provider Ref: `Ref ref` (no generated ref type needed)
- `AsyncValue.valueOrNull` removed → use `AsyncValue.value` (returns `T?`)
- `@Riverpod(keepAlive: true)` — Repository / Service / Router / app-wide Controllers (e.g. AuthController)
- `@riverpod` (lowercase) — screen-scoped Controllers (autoDispose by default)
- Controller granularity: 1 controller per **state responsibility**, not per screen. Shared state (auth, user) lives in a keepAlive controller reused across screens.

## Auth pattern

- `AuthController` is `@Riverpod(keepAlive: true)` holding `AsyncValue<User?>`.
- `AsyncData(null)` = not logged in (initial state). `AsyncData(User)` = logged in.
- `SplashScreen` branches on auth state after splash init:
  ```dart
  ref.listen(splashInitProvider, (_, next) {
    next.whenOrNull(data: (_) {
      final user = ref.read(authControllerProvider).value;
      user != null ? Tab1Route().go(context) : LoginRoute().go(context);
    });
  });
  ```
- Auth screens (`/login`, `/signup`) are top-level routes outside `MainShellRoute` (no tab bar).

## Form implementation pattern

```dart
final formKey = useMemoized(() => GlobalKey<FormState>());
final emailController = useTextEditingController();
// Validators live in core/validators/, passed to TextFormField.validator
```

## Freezed 3.x

`@freezed abstract class X with _$X` — `abstract` is required.

- Domain models: no `fromJson` factory → only `.freezed.dart` generated (no `.g.dart`).
- DTOs: add `factory X.fromJson(Map<String, dynamic> json) => _$XFromJson(json);` → both `.freezed.dart` and `.g.dart` generated.

## GoRouter 17.x + go_router_builder 4.x

`class FooRoute extends GoRouteData with $FooRoute` — `with $RouteName` mixin is required.

**Splash → auth/home transition:** `ref.listen` in `SplashScreen` reads auth state after splash init and calls `.go(context)` on the appropriate route.

## Import style

All imports within `lib/` must use `package:` style — no relative paths (`../`, `./`, or bare filenames).

```dart
// ✅ Correct
import 'package:claude_code_learn/models/user.dart';

// ❌ Wrong
import '../models/user.dart';
import 'user.dart';
```

Auto-generated files (`.freezed.dart`, `.g.dart`) use `part` directives and are exempt.
