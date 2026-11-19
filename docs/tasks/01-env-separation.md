# タスク 01: 環境分離 (dev / stg / prod)

`--dart-define-from-file` 方式を3環境に拡張する。Android productFlavors / iOS scheme は追加しない(スコープ外)。

## 前提(プロジェクト規約)

- コマンドは FVM 経由: `fvm flutter` / `fvm dart`
- `lib/` 内の import はすべて `package:claude_code_learn/...` 形式(相対パス禁止)
- 新規 `@riverpod` / `@freezed` は追加しないため build_runner 実行は不要

## 変更内容

### 1. 新規: `lib/core/env/env.dart`

以下の内容で作成する(このコードをそのまま使用):

```dart
/// ビルド時に `--dart-define-from-file=config/<env>.json` で注入される実行環境。
enum Env {
  dev,
  stg,
  prod;

  static const _name = String.fromEnvironment('APP_ENV', defaultValue: 'dev');

  /// 現在の実行環境。`APP_ENV` が未指定・不明な値の場合は dev にフォールバック。
  static final Env current = Env.values.firstWhere(
    (e) => e.name == _name,
    orElse: () => Env.dev,
  );

  /// Crashlytics のクラッシュ収集を許可するか。
  /// 実際の有効化は release ビルドとの AND 条件で判定する（main.dart 側）。
  static const crashlyticsEnabled = bool.fromEnvironment(
    'CRASHLYTICS_ENABLED',
    defaultValue: false,
  );

  bool get isDev => this == Env.dev;
  bool get isStg => this == Env.stg;
  bool get isProd => this == Env.prod;
}
```

`lib/core/constants/app_constants.dart` の `apiBaseUrl`(`API_BASE_URL` を読む)は変更しない。

### 2. config ファイル

**修正: `config/dev.example.json`**(現状は `API_BASE_URL` のみ)

```json
{
  "APP_ENV": "dev",
  "API_BASE_URL": "http://<your-mac-tailscale-ip>:3000",
  "CRASHLYTICS_ENABLED": false
}
```

**新規: `config/stg.example.json`**

```json
{
  "APP_ENV": "stg",
  "API_BASE_URL": "https://stg-api.example.com",
  "CRASHLYTICS_ENABLED": true
}
```

**新規: `config/prod.example.json`**

```json
{
  "APP_ENV": "prod",
  "API_BASE_URL": "https://api.example.com",
  "CRASHLYTICS_ENABLED": true
}
```

stg / prod の URL は **https 必須**(タスク 03 で cleartext HTTP が debug ビルド限定になるため)。

実ファイル `config/dev.json` / `stg.json` / `prod.json` は example をコピーして実値を記入する(gitignore 対象。`dev.json` は既存なので `APP_ENV` と `CRASHLYTICS_ENABLED` の2キーを追記する)。

### 3. `.gitignore` 修正

末尾の以下の2行:

```
# 環境別 API 設定（実IPを含むためコミットしない）
/config/dev.json
```

を次に置き換える:

```
# 環境別 API 設定（実IP・実URLを含むためコミットしない。example のみコミット）
/config/*.json
!/config/*.example.json
```

### 4. `CLAUDE.md` にコマンド追記

Commands セクションの `fvm flutter run` の箇所を環境別に更新:

```bash
# Run the app (per environment)
fvm flutter run --dart-define-from-file=config/dev.json
fvm flutter run --dart-define-from-file=config/stg.json
fvm flutter run --dart-define-from-file=config/prod.json
```

## 完了条件・検証

1. `fvm flutter analyze` がエラーなし
2. `fvm flutter run --dart-define-from-file=config/dev.json` で従来どおり起動し API に接続できる
3. `git status` で `config/*.json` が untracked に出ず、`config/*.example.json` が追跡されること
4. 動作確認用に一時的に `main.dart` 等で `appLogger.i('env: ${Env.current.name}')` を出力し、dev/stg で値が切り替わることを確認したら削除する
