---
name: implement-spec
description: 承認済み仕様書 (docs/specs/) をもとに TDD で実装と Unit テストを行う。「仕様書どおりに実装して」「この spec を実装して」と言われたとき、または /create-spec の次工程として使用する。仕様書がない場合はまず /create-spec を案内する。
argument-hint: <仕様書パス>  例: "docs/specs/2026-07-07-profile-edit.md"
allowed-tools: [Read, Write, Edit, Bash, Glob, Grep, AskUserQuestion]
---

# implement-spec skill

仕様書を入力として、このプロジェクトの 4 層 MVC（View → Controller → Repository → Service）に沿って TDD で実装し、Unit テストとセットで納品する。

## ユーザーの要求

$ARGUMENTS

## 進め方

```
進捗チェックリスト:
- [ ] Step 1: 仕様書の確認
- [ ] Step 2: タスク分割 & 計画提示（成果物確認ゲート①）
- [ ] Step 3: タスクごとの TDD 実装
- [ ] Step 4: 最終検証（codegen / analyze / 全テスト）
- [ ] Step 5: 仕様準拠レビュー（spec-reviewer サブエージェント）
- [ ] Step 6: 完了報告（成果物確認ゲート②）
```

### Step 1: 仕様書の確認

- 指定された仕様書を Read する。パス未指定なら `docs/specs/` の一覧から確認する
- ステータスが `approved` でない、または「未決事項」が残っていれば **実装を始めずに** ユーザーに確認する
- 仕様書の「レイヤー別変更点」「受け入れ基準 (AC-n)」「テスト観点」を実装のインプットにする

### Step 2: タスク分割 & 計画提示（成果物確認ゲート①）

変更を **1 タスク = 1 つの独立してテスト可能な単位** に分割し、以下の順で並べる（依存の少ない層から）:

1. Validator（純関数） → 2. Model / DTO → 3. Service → 4. Repository → 5. Controller → 6. View / Router

各タスクに「作成・変更するファイルの正確なパス」「書くテスト」を明記した計画を提示し、ユーザーの承認を得てから実装に入る。

### Step 3: タスクごとの TDD 実装

**鉄則: 失敗するテストを先に書き、失敗を確認してから実装する。**（View 層と自動生成ファイルは例外）

各タスクで以下のサイクルを回す:

1. **RED**: テストを書く → `fvm flutter test test/<path>_test.dart` で **失敗を確認**
   - 失敗せず成功した場合、そのテストは既存挙動を試しているだけ。テストを直す
   - コンパイルエラーではなくアサーション失敗になるまで整える（未定義クラスが必要なら空の骨組みだけ先に作ってよい）
2. **GREEN**: テストを通す最小限の実装を書く → 同コマンドで成功を確認
3. **codegen**: `@riverpod` / `@freezed` / `@TypedGoRoute` を追加・変更したら
   `fvm dart run build_runner build --delete-conflicting-outputs`
4. **REFACTOR**: テストが緑のまま整理する

テストの書き方（ProviderContainer.test、Fake の作り方、層ごとのテンプレ）は
[references/testing-patterns.md](references/testing-patterns.md) を参照する。

**テスト対象の目安:**

| 層 | テスト | 備考 |
|---|---|---|
| Validator | 必須 | 純関数。正常系・異常系・境界値 |
| Controller | 必須 | Fake Repository を override して状態遷移を検証 |
| Service | 必須 | Fake ApiClient で `toDomain()` 変換とエラー変換を検証 |
| Repository | 委譲のみなら省略可 | ロジックがあればテストする |
| View | この工程では書かない | 結合テスト工程（/create-integration-test）で扱う |

### Step 4: 最終検証

すべて成功するまで修正する。1 つでも失敗した状態で完了報告しない:

```bash
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter analyze
fvm flutter test
```

### Step 5: 仕様準拠レビュー（spec-reviewer サブエージェント）

完了報告の前に、**spec-reviewer サブエージェント**に独立レビューを依頼する。
プロンプトには「仕様書のパス」と「レビュー対象範囲（未コミットなら git diff HEAD）」だけを渡し、
実装の経緯や自己評価は渡さない（フレッシュな視点を保つため）。

- **NEEDS_FIX** が返ったら: 指摘を修正し、Step 4 の検証をやり直してから再レビューを依頼する
- 指摘に同意できない場合は、修正せずユーザーに判断を仰ぐ（レビュー結果を隠さない）
- **PASS** になったら Step 6 へ

### Step 6: 完了報告（成果物確認ゲート②）

以下を提示してユーザーの確認を得る:

1. 変更ファイル一覧（レイヤー別）
2. テスト結果サマリー（件数・全緑であること）
3. spec-reviewer の AC カバレッジ表と判定（NEEDS_FIX→修正した経緯があればそれも）
4. UI の動作確認案内: `fvm flutter run` で確認してもらう

完了報告には次工程のコマンドを含める:

```
/create-integration-test docs/specs/YYYY-MM-DD-<feature-slug>.md
```

## 必ず守るルール

- **テストなしの実装コードを書かない**（RED を確認せずに GREEN に進まない）
- テストを通すためにテスト側を弱めない（`expect` の削除・緩和は理由をユーザーに説明する）
- **import は全て `package:` スタイル**（`../` 相対パス禁止）
- **DTO は Service 層を越えない** — Service が `toDomain()` で変換してから返す
- **`@Riverpod(keepAlive: true)`**: Repository / Service / アプリ全域 Controller。画面スコープは `@riverpod`
- **Freezed 3.x**: `@freezed abstract class X with _$X`（`abstract` 必須）
- **GoRouter 17.x**: `class XxxRoute extends GoRouteData with $XxxRoute`
- 仕様書にない機能を勝手に追加しない（気づいた改善は完了報告で提案する）
