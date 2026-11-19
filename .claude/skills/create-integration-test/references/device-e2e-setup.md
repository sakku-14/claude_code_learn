# 実機 E2E テスト（integration_test パッケージ）のセットアップ

`test/integration/` の widget フローテストで足りない場合（実機レンダリング、
プラグイン動作、実 API 疎通の確認など）のみ使う。通常の結合テストはこちらではなく
widget フローテストで書くこと。

## 1. 依存追加

`pubspec.yaml` の `dev_dependencies` に追加して `fvm flutter pub get`:

```yaml
dev_dependencies:
  integration_test:
    sdk: flutter
```

## 2. テストファイル作成

`integration_test/`（プロジェクト直下、`test/` とは別ディレクトリ）に置く:

```dart
// integration_test/login_flow_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:claude_code_learn/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AC-1: ログイン成功でホームに遷移する', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // 以降は widget フローテストと同じ finder / 操作 API
  });
}
```

## 3. 実行

デバイス（シミュレータ / エミュレータ / 実機）を起動した状態で:

```bash
fvm flutter test integration_test/login_flow_test.dart
```

デバイス指定: `-d <device_id>`（一覧は `fvm flutter devices`）。

## 注意

- `main()` をそのまま起動するため Service の Fake 差し替えができない。
  Fake が必要なら `ProviderScope(overrides: ...)` でアプリを組み立てる
  テスト用エントリポイントを用意する
- 実 API に繋ぐ場合はテストデータ・環境（dev/stg）をユーザーに確認してから実行する
- CI で回すにはデバイスが必要なため、まずはローカル実行前提とする
