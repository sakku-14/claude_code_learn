# タスク 03: セキュリティ強化

release ビルドでのログ漏洩防止、cleartext HTTP の debug 限定化、コード難読化の3点。他タスクと独立して実施可能。

## 前提(プロジェクト規約)

- コマンドは FVM 経由: `fvm flutter` / `fvm dart`
- 新規 `@riverpod` / `@freezed` は追加しないため build_runner 実行は不要

## 変更内容

### 1. `lib/core/logging/app_logger.dart` — release でログ全停止

現状:

```dart
import 'package:logger/logger.dart';

final appLogger = Logger(
  printer: PrettyPrinter(
    methodCount: 0,
    errorMethodCount: 5,
    lineLength: 80,
    printEmojis: true,
  ),
);
```

変更後(`level` の追加と foundation import):

```dart
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

final appLogger = Logger(
  // release ビルドではログを一切出力しない（トークン等の漏洩防止）。
  level: kDebugMode ? Level.trace : Level.off,
  printer: PrettyPrinter(
    methodCount: 0,
    errorMethodCount: 5,
    lineLength: 80,
    printEmojis: true,
  ),
);
```

### 2. `lib/core/network/dio_client.dart` — LogInterceptor を debug 限定

現状の interceptors 部分:

```dart
    ..interceptors.addAll([
      AuthInterceptor(ref),
      ApiErrorInterceptor(),
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => appLogger.d(obj),
      ),
    ]);
```

変更後(`if (kDebugMode)` を追加。1 の logger レベルに加えた多層防御 — release ではボディの整形処理自体を行わない):

```dart
    ..interceptors.addAll([
      AuthInterceptor(ref),
      ApiErrorInterceptor(),
      if (kDebugMode)
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (obj) => appLogger.d(obj),
        ),
    ]);
```

import に `package:flutter/foundation.dart` を追加する。

### 3. Android cleartext HTTP を debug / profile ビルド限定に

**`android/app/src/main/AndroidManifest.xml`**: `<application>` タグ(6行目付近)から `android:usesCleartextTraffic="true"` を削除する。

```xml
    <application
        android:label="claude_code_learn"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
```

**`android/app/src/debug/AndroidManifest.xml`**(既存。現状は INTERNET permission のみ)に `<application>` を追加:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- The INTERNET permission is required for development. Specifically,
         the Flutter tool needs it to communicate with the running application
         to allow setting breakpoints, to provide hot reload, etc.
    -->
    <uses-permission android:name="android.permission.INTERNET"/>

    <!-- 開発用ローカル API（http://）への接続を debug ビルドのみ許可する -->
    <application android:usesCleartextTraffic="true" />
</manifest>
```

**新規 `android/app/src/profile/AndroidManifest.xml`** も同内容で作成する(profile ビルドでも dev API を使えるように)。

debug/profile source-set のマニフェストは main よりマージ優先度が高く、main 側から属性を削除したためマージ衝突は起きない。

帰結: **stg / prod の API_BASE_URL は https 必須**(タスク 01 の example に反映済み)。

### 4. iOS — 変更不要(記録のみ)

`ios/Runner/Info.plist` に ATS 例外はなく、追加も不要。dio は `dart:io` の `HttpClient`(BSD ソケット)を使うため App Transport Security の対象外で、http の dev エンドポイントにもそのまま接続できる。誤って「修正」しないよう CLAUDE.md に一言残す(下記)。

### 5. `CLAUDE.md` — release ビルドコマンドを追記

Build セクションを以下のように更新:

```bash
# Release build (難読化 + シンボル分離)
fvm flutter build apk --release \
  --dart-define-from-file=config/prod.json \
  --obfuscate --split-debug-info=build/symbols

fvm flutter build ios --release \
  --dart-define-from-file=config/prod.json \
  --obfuscate --split-debug-info=build/symbols
```

あわせて注意書きを追記:
- `build/symbols` は難読化された Crashlytics スタックトレースのシンボリケートに必要。リリースごとに保管する
- iOS に ATS 例外は不要(dio は dart:io HttpClient を使うため ATS 対象外)

## 完了条件・検証

1. `fvm flutter analyze` がエラーなし
2. debug 実行で従来どおり http の dev API に接続でき、リクエストログも出る
3. `fvm flutter run --release --dart-define-from-file=config/dev.json` で:
   - コンソール / `adb logcat` にリクエスト・レスポンスボディが出ない(ログ抑止の確認)
   - Android 実機では http URL への接続がネットワークエラーになる(cleartext 制限の確認)
4. `--obfuscate --split-debug-info=build/symbols` 付きの release ビルドが成功し、`build/symbols/` にシンボルファイルが生成される
