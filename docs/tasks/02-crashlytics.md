# タスク 02: Firebase Crashlytics + グローバルエラーハンドリング

本番クラッシュを検知できるよう Crashlytics を導入し、`main.dart` に Flutter / プラットフォーム両方のグローバルエラーハンドラを設定する。

**依存: タスク 01(`lib/core/env/env.dart` の `Env.crashlyticsEnabled`)を先に完了させること。**

## 前提(プロジェクト規約)

- コマンドは FVM 経由: `fvm flutter` / `fvm dart`
- `lib/` 内の import はすべて `package:claude_code_learn/...` 形式

## 手作業(リポジトリ外・コード修正前に必須)

実装者(人間)が以下を実施する。CLI 操作は対話認証を含むためエージェント実行不可の場合がある:

1. Firebase CLI をインストールし、ログイン
   ```bash
   brew install firebase-cli   # または npm install -g firebase-tools
   firebase login
   ```
2. FlutterFire CLI を有効化
   ```bash
   fvm dart pub global activate flutterfire_cli
   ```
3. パッケージ追加
   ```bash
   fvm flutter pub add firebase_core firebase_crashlytics
   ```
4. リポジトリルートで設定を生成(Firebase プロジェクトの新規作成 or 既存選択を対話で行う)
   ```bash
   flutterfire configure
   ```
   これにより以下が自動生成・自動修正される:
   - `lib/firebase_options.dart`(生成)
   - `android/app/google-services.json`(生成)
   - `ios/Runner/GoogleService-Info.plist`(生成)
   - `android/settings.gradle.kts` / `android/app/build.gradle.kts` に Google Services + Crashlytics Gradle プラグイン適用(自動)

**コミット方針:** 生成物(`firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`)は非シークレットのクライアント識別子のみなのでコミットする。

**環境の区別:** dart-define 方式のため Firebase アプリ登録は1つで全環境をカバーし、レポート上の環境識別は custom key `app_env` で行う(下記)。

## 変更内容: `lib/main.dart`

現状:

```dart
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:claude_code_learn/app.dart';

void main() {
  runApp(const ProviderScope(child: App()));
}
```

以下に置き換える(完成形):

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:claude_code_learn/app.dart';
import 'package:claude_code_learn/core/env/env.dart';
import 'package:claude_code_learn/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final crashlytics = FirebaseCrashlytics.instance;
  // debug ビルドでは収集しない。stg/prod の config で CRASHLYTICS_ENABLED=true にする。
  await crashlytics.setCrashlyticsCollectionEnabled(
    !kDebugMode && Env.crashlyticsEnabled,
  );
  await crashlytics.setCustomKey('app_env', Env.current.name);

  // Flutter フレームワーク内のエラー（ウィジェットの build 中など）
  FlutterError.onError = crashlytics.recordFlutterFatalError;
  // フレームワーク外の非同期エラー
  PlatformDispatcher.instance.onError = (error, stack) {
    crashlytics.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(const ProviderScope(child: App()));
}
```

## 注意

- タスク 05 のテストはこの `main()` を呼ばない(ウィジェットを直接 pump する)ため、テストで Firebase 初期化は不要。
- Crashlytics コンソールのダッシュボードは最初のレポート受信後に有効化される。

## 完了条件・検証

1. `fvm flutter analyze` がエラーなし
2. debug 実行(`fvm flutter run --dart-define-from-file=config/dev.json`)でクラッシュ収集が無効のままアプリが正常起動する
3. stg 設定で release ビルドし実機にインストール:
   ```bash
   fvm flutter build apk --release --dart-define-from-file=config/stg.json
   ```
   一時的にボタン等から `FirebaseCrashlytics.instance.crash()` を呼んでクラッシュ → アプリ再起動 → 数分後に Firebase コンソールにレポートが届き、custom key `app_env: stg` が付いていることを確認。確認後、テストクラッシュのコードは削除する
