---
name: create-integration-test
description: 実装済み機能の結合テスト（画面フローテスト）を test/integration/ に作成する。「結合テストを書いて」「フローテストを追加して」と言われたとき、または /implement-spec の次工程として使用する。仕様書の受け入れ基準 (AC-n) を画面操作レベルで検証する。
argument-hint: <仕様書パス or 機能名>  例: "docs/specs/2026-07-07-profile-edit.md"
allowed-tools: [Read, Write, Edit, Bash, Glob, Grep, AskUserQuestion]
---

# create-integration-test skill

View → Controller → Repository → Service を実際に繋いだ状態で、仕様書の受け入れ基準 (AC-n) を画面操作として検証するテストを作成する。

## ユーザーの要求

$ARGUMENTS

## 方針

- **差し替えるのは最外殻だけ**: Service（API を叩く層）を Fake に override し、
  Controller / Repository / GoRouter / View は本物を使う。Unit テストとの違いはここ
- 置き場所: `test/integration/<feature>_flow_test.dart`
- `fvm flutter test` で実行できる widget テストとして書く（デバイス不要・CI で回せる）
- 実機で動かす E2E（`integration_test` パッケージ）が必要な場合のみ
  [references/device-e2e-setup.md](references/device-e2e-setup.md) を参照する

## 進め方

```
進捗チェックリスト:
- [ ] Step 1: 仕様書と実装の確認
- [ ] Step 2: シナリオ設計（成果物確認ゲート①）
- [ ] Step 3: テスト実装
- [ ] Step 4: 実行 & 完了報告（成果物確認ゲート②）
```

### Step 1: 仕様書と実装の確認

- 仕様書の「受け入れ基準 (AC-n)」「テスト観点 > 結合テスト」を読む
- 対象の View / Router / Service の実装を Read し、以下を確認する:
  - override すべき Service provider 名
  - 画面のウィジェット構成（`Key` の有無、ボタン・フィールドの特定方法）
  - 遷移先ルート
- テストからウィジェットを特定しづらい場合は、実装側に `Key('login_email_field')` の
  ような Key を追加してよい（テスト都合の変更として完了報告に含める）

### Step 2: シナリオ設計（成果物確認ゲート①）

AC-n とテストシナリオの対応表を作り、ユーザーに提示して承認を得る:

| テスト名 | 対応 AC | シナリオ概要 |
|---|---|---|
| `AC-1: ログイン成功でホームに遷移する` | AC-1 | 入力 → タップ → 遷移確認 |

- **1 AC = 1 `testWidgets`** を基本とする（テスト名の先頭に `AC-n:` を付ける）
- 正常系フロー + 主要なエラー系（通信失敗・バリデーションエラー）を必ず含める
- Unit テストで既に担保済みの細かい分岐は重複させない

### Step 3: テスト実装

基本形:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:claude_code_learn/app.dart';

void main() {
  testWidgets('AC-1: ログイン成功でホームに遷移する', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(FakeAuthService()),
        ],
        child: const MyApp(), // app.dart のルートウィジェット名に合わせる
      ),
    );

    // スプラッシュ経由の場合: 固定 delay を消化してから遷移を待つ
    await tester.pump(AppConstants.splashDuration);
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const Key('login_email_field')), 'test@example.com');
    await tester.enterText(
        find.byKey(const Key('login_password_field')), 'password123');
    await tester.tap(find.byKey(const Key('login_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('ホーム'), findsOneWidget); // 遷移先画面の要素で検証
  });
}
```

実装時の注意:

- Fake Service はテストファイル内か `test/helpers/` に置き、実クラスを Read して
  シグネチャを合わせる（Unit テストの Fake と共通化できるなら `test/helpers/` へ）
- `Timer` や固定 delay（`AppConstants.mockApiDelay` など）が残っていると
  `pumpAndSettle` がタイムアウトする。`tester.pump(duration)` で明示的に時間を進める
- 遷移の検証は「遷移先画面にしかない要素」の存在で行う
- エラー系は Fake Service に失敗フラグを持たせて再現する

### Step 4: 実行 & 完了報告（成果物確認ゲート②）

```bash
fvm flutter test test/integration/
fvm flutter test   # 既存テストを壊していないことも確認
```

全緑になったら、**spec-reviewer サブエージェント**に AC カバレッジの裏取りを依頼する。
プロンプトには仕様書のパスと、レビュー対象（作成した結合テストファイル + Key 追加などの実装変更）を渡す。
NEEDS_FIX なら修正して再実行・再レビューする。

PASS になったら、以下を提示してユーザーの確認を得る:

1. spec-reviewer の AC カバレッジ表（AC-n ごとに: テスト済み / Unit テストで担保 / 未カバー+理由）
2. テスト結果サマリー
3. テスト都合で実装側に加えた変更（Key 追加など）の一覧

## 必ず守るルール

- Controller / Repository を Fake にしない（それは Unit テストの領分。結合テストは実物を繋ぐ）
- テストを通すために実装側の挙動を変えない（Key 追加のような非機能変更は OK、要報告）
- 全 AC を確認し、カバーしない AC には必ず理由を書く
- **import は全て `package:` スタイル**（`../` 相対パス禁止）
