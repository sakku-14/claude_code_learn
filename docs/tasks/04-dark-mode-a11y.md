# タスク 04: ダークモード + アクセシビリティ基本対応

システム設定に追従するダークテーマ、ダークで破綻するハードコード色の除去、テキストスケール対応、アイコンのみボタンへの semantic label 付与。他タスクと独立して実施可能。

## 前提(プロジェクト規約)

- コマンドは FVM 経由: `fvm flutter` / `fvm dart`
- 新規 `@riverpod` / `@freezed` は追加しないため build_runner 実行は不要

## 変更内容

### 1. `lib/core/theme/app_theme.dart` — dark テーマ追加

現状:

```dart
import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      useMaterial3: true,
    );
  }
}
```

変更後(完成形):

```dart
import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() => _theme(Brightness.light);

  static ThemeData dark() => _theme(Brightness.dark);

  static ThemeData _theme(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.deepPurple,
        brightness: brightness,
      ),
      useMaterial3: true,
    );
  }
}
```

### 2. `lib/app.dart` — themeMode とテキストスケール clamp

現状の `MaterialApp.router`:

```dart
    return MaterialApp.router(
      title: 'Counter App',
      theme: AppTheme.light(),
      routerConfig: router,
    );
```

変更後:

```dart
    return MaterialApp.router(
      title: 'Counter App',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: router,
      // OS の文字サイズ設定に追従しつつ、極端な拡大によるレイアウト破綻を防ぐ。
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: mediaQuery.textScaler.clamp(
              minScaleFactor: 1.0,
              maxScaleFactor: 2.0,
            ),
          ),
          child: child!,
        );
      },
    );
```

### 3. ハードコード色をテーマの `colorScheme.error` に置換(3箇所)

ダークモードで `Colors.red` はコントラスト不足になるため、テーマのエラー色を使う。

**`lib/views/widgets/api_error_view.dart:17`**

```dart
// 変更前
const Icon(Icons.error_outline, size: 48, color: Colors.red),
// 変更後（const が外れる点に注意）
Icon(
  Icons.error_outline,
  size: 48,
  color: Theme.of(context).colorScheme.error,
),
```

**`lib/views/profile/profile_screen.dart:78`**(退会ボタン)

```dart
// 変更前
style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
// 変更後
style: OutlinedButton.styleFrom(
  foregroundColor: Theme.of(context).colorScheme.error,
),
```

**`lib/views/profile/profile_screen.dart:131`**(確認ダイアログの destructive ボタン)

```dart
// 変更前
style: destructive
    ? TextButton.styleFrom(foregroundColor: Colors.red)
    : null,
// 変更後
style: destructive
    ? TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.error,
      )
    : null,
```

### 4. アイコンのみボタンに tooltip 追加(2箇所)

`IconButton` の `tooltip` は長押しヒントと同時にスクリーンリーダーの semantic label になる。

**`lib/views/auth/widgets/password_field.dart:28`**(パスワード表示切替)

```dart
suffixIcon: IconButton(
  tooltip: obscure.value ? 'パスワードを表示' : 'パスワードを隠す',
  icon: Icon(
    obscure.value ? Icons.visibility_off : Icons.visibility,
  ),
  onPressed: () => obscure.value = !obscure.value,
),
```

**`lib/views/post/post_screen.dart:19`**(戻るボタン)

```dart
leading: IconButton(
  tooltip: '戻る',
  onPressed: () => context.pop(),
  icon: const Icon(Icons.arrow_back_ios),
),
```

その他は対応不要: `main_shell.dart` のボトムナビは label あり、`profile_screen.dart` のボタンはアイコン+テキスト、Material 3 の各ボタンは 48dp のタッチターゲットを既定で満たす。

## 完了条件・検証

1. `fvm flutter analyze` がエラーなし
2. シミュレータ / 実機の外観をダークに切り替え、以下がテーマ色で正しく描画される:
   - ログイン画面・プロフィール画面(退会ボタンが視認できる)
   - `ApiErrorView`(ローカル API を停止して投稿画面を開くと表示できる)
3. OS の文字サイズを最大にしてもログイン画面のレイアウトが破綻しない(2.0x で頭打ち)
4. パスワード表示切替ボタンを長押しすると tooltip が表示される
