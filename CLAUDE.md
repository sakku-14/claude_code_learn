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

# Run the app
fvm flutter run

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
├── models/                      # @freezed abstract class
├── views/                       # HookConsumerWidget screens
├── controllers/                 # @riverpod AsyncNotifier / function providers
├── repositories/                # Data access layer wrapping Service
├── services/                    # External I/O (currently mocked, future HTTP)
└── core/
    ├── constants/               # AppConstants (splashDuration, mockApiDelay, etc.)
    ├── router/                  # @TypedGoRoute + @riverpod GoRouter
    └── theme/                   # AppTheme.light()
```

**Layer boundaries:**

| Layer | May know | Must NOT know |
|---|---|---|
| View | Controller state & public methods | Repository, Service |
| Controller | Repository | Service, widgets |
| Repository | Service, Model | View, Controller |
| Service | Model (DTO) | View, Controller, Repository |

**Key packages:** `hooks_riverpod 3.x`, `riverpod_annotation 4.x`, `freezed 3.x`, `go_router 17.x + go_router_builder 4.x`, `dio 5.x`

**Riverpod 3.x notes:**
- Function provider Ref: `Ref ref` (no generated ref type needed)
- `AsyncValue.valueOrNull` removed → use `AsyncValue.value` (returns `T?`)
- `@Riverpod(keepAlive: true)` for Repository / Service / Router singletons
- `@riverpod` (lowercase) = autoDispose by default; use for Controllers

**Freezed 3.x:** `@freezed abstract class X with _$X` — `abstract` is required.

**GoRouter 17.x + go_router_builder 4.x:** `class FooRoute extends GoRouteData with $FooRoute` — `with $RouteName` mixin is required.

**Splash → Home transition:** `ref.listen` in `SplashScreen` detects `data` state → `const HomeRoute().go(context)`.
