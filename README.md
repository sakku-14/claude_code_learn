# claude_code_learn

Claude Code を活用した仕様駆動開発を学ぶための Flutter アプリ。
View → Controller → Repository → Service の 4 層 MVC と Riverpod 3.x をベースに、認証フロー・タブ型メイン画面・API 連携を実装している。

## 目次

- [技術スタック](#技術スタック)
- [前提条件](#前提条件)
- [セットアップ](#セットアップ)
- [開発コマンド](#開発コマンド)
- [実機での動作確認（Tailscale）](#実機での動作確認tailscale)
- [ディレクトリ構成](#ディレクトリ構成)
- [アーキテクチャ](#アーキテクチャ)
- [コーディング規約](#コーディング規約)
- [開発フロー（Claude Code）](#開発フローclaude-code)
- [ドキュメント](#ドキュメント)
- [トラブルシューティング](#トラブルシューティング)

## 技術スタック

| 分類 | パッケージ |
|---|---|
| 状態管理 | `hooks_riverpod` 3.x / `riverpod_annotation` 4.x / `flutter_hooks` |
| ルーティング | `go_router` 17.x / `go_router_builder` 4.x |
| モデル | `freezed` 3.x / `json_serializable` |
| 通信 | `dio` 5.x / `retrofit` |
| ストレージ | `flutter_secure_storage`（JWT を Keychain / Keystore に保存） |
| ログ | `logger` |
| Lint | `flutter_lints` / `riverpod_lint` / `custom_lint` |

## 前提条件

- [FVM](https://fvm.app/)（Flutter のバージョン管理。**`flutter` / `dart` コマンドは必ず `fvm` 経由で実行する**）
- Flutter 3.41.x（Dart SDK `^3.11.1`）
- iOS ビルド: Xcode / CocoaPods
- Android ビルド: Android Studio / Android SDK
- ローカル API サーバー（ポート `3000`）

## セットアップ

```bash
# 1. 依存関係を取得
fvm flutter pub get

# 2. コード生成（.freezed.dart / .g.dart を生成）
fvm dart run build_runner build --delete-conflicting-outputs

# 3. 接続先設定ファイルを作成
cp config/dev.example.json config/dev.json
```

`config/dev.json` の `API_BASE_URL` に、API サーバーが動いている Mac の IP アドレスを記入する。
実機から接続する場合は、端末から到達できる IP（Tailscale の IP など）を指定する。

```json
{
  "API_BASE_URL": "http://<your-mac-ip>:3000"
}
```

> [!NOTE]
> `config/dev.json` は `.gitignore` 済み。個人の環境情報をコミットしないこと。

```bash
# 4. 起動
fvm flutter run --dart-define-from-file=config/dev.json
```

## 開発コマンド

| 目的 | コマンド |
|---|---|
| 依存関係の取得 | `fvm flutter pub get` |
| コード生成 | `fvm dart run build_runner build --delete-conflicting-outputs` |
| コード生成（監視） | `fvm dart run build_runner watch --delete-conflicting-outputs` |
| 実行 | `fvm flutter run --dart-define-from-file=config/dev.json` |
| 静的解析 | `fvm flutter analyze` |
| テスト（全体） | `fvm flutter test` |
| テスト（単一ファイル） | `fvm flutter test test/widget_test.dart` |
| ビルド | `fvm flutter build apk` / `ios` / `macos` / `web` |

`@riverpod` / `@freezed` / `@TypedGoRoute` などのアノテーションを追加・変更したら、コード生成を再実行する。

## 実機での動作確認（Tailscale）

実機から Mac 上のローカル API サーバーに接続するには [Tailscale](https://tailscale.com/) を使う。
同じ Tailnet に Mac と端末を参加させれば、Wi-Fi が別でも（モバイル回線でも）固定の IP で Mac に到達できる。

### 1. Tailscale を導入する

1. Mac に Tailscale をインストールしてログインする（`brew install --cask tailscale` または App Store）
2. 実機（iPhone / Android）に Tailscale アプリをインストールし、**Mac と同じアカウント**でログインする
3. 両方の端末で Tailscale を **接続（Connected）** 状態にする

### 2. Mac の Tailscale IP を確認する

```bash
tailscale ip -4
# 例: 100.101.102.103
```

メニューバーの Tailscale アイコンからも確認できる。Tailscale の IP（`100.x.x.x`）はマシンごとに固定なので、一度設定すれば変える必要はない。

### 3. 接続先を設定する

`config/dev.json` の `API_BASE_URL` に Mac の Tailscale IP を記入する。

```json
{
  "API_BASE_URL": "http://100.101.102.103:3000"
}
```

### 4. API サーバーを起動する

Mac 上で API サーバーをポート `3000` で起動する。**`localhost` / `127.0.0.1` ではなく `0.0.0.0`（全インターフェース）で待ち受ける**設定にしておくこと。

疎通確認として、実機のブラウザ（Tailscale 接続中）で `http://<Mac の Tailscale IP>:3000` を開き、レスポンスが返ることを確認する。

### 5. 実機で起動する

実機を USB（または同一ネットワークのワイヤレスデバッグ）で Mac に接続し、デバイスを指定して起動する。

```bash
# 接続中のデバイスを確認
fvm flutter devices

# デバイスを指定して起動
fvm flutter run -d <device-id> --dart-define-from-file=config/dev.json
```

Android Studio の場合は、デバイスを選択して実行構成 **`dev`**（`.run/dev.run.xml`）で Run / Debug する。

> [!NOTE]
> `--dart-define-from-file` を付けずに起動すると、接続先が `http://localhost:3000`（PC 上での実行向けフォールバック）になり、実機からは接続できない。

## ディレクトリ構成

```
lib/
├── main.dart              # ProviderScope + runApp
├── app.dart               # MaterialApp.router
├── models/                # ドメインモデル（@freezed、fromJson なし）
├── dto/
│   ├── requests/          # API リクエストボディ（1 ファイル 1 クラス）
│   ├── responses/         # API レスポンス（fromJson + toDomain()）
│   └── shared/            # requests / responses の共通クラス
├── views/                 # 画面（HookConsumerWidget）
├── controllers/           # @riverpod Notifier / 関数 Provider
├── repositories/          # Service をラップするデータアクセス層
├── services/              # 外部 I/O（HTTP / ストレージ）
└── core/
    ├── constants/         # 定数
    ├── logging/           # ロガー（app_logger.dart）
    ├── network/           # Dio / Retrofit クライアント・インターセプター・API 例外
    ├── router/            # @TypedGoRoute + GoRouter
    ├── theme/             # テーマ
    └── validators/        # 入力バリデーター（純粋関数）
```

## アーキテクチャ

```
View → Controller → Repository → Service → (API / Storage)
```

| レイヤー | 参照してよい | 参照してはいけない |
|---|---|---|
| View | Controller の状態・公開メソッド | Repository, Service |
| Controller | Repository | Service, Widget |
| Repository | Service, Model | View, Controller |
| Service | Model, DTO | View, Controller, Repository |

- **DTO は Service 層の外に出さない。** Service 内で `toDomain()` によりドメインモデルへ変換して返す。
- Repository / Service / Router / アプリ全体で共有する Controller（`AuthController` など）は `@Riverpod(keepAlive: true)`。画面スコープの Controller は `@riverpod`（autoDispose）。
- Controller は画面単位ではなく **状態の責務単位** で分割する。
- API エラーは `ApiErrorInterceptor` で型付きの `ApiException` に変換し、`apiErrorMessage()` でユーザー向け文言にする。

詳細は [CLAUDE.md](CLAUDE.md) を参照。

## コーディング規約

- `lib/` 内の import はすべて `package:claude_code_learn/...` 形式（相対パス禁止）
- Freezed 3.x では `@freezed abstract class X with _$X`（`abstract` 必須）
- GoRouter のルートは `class FooRoute extends GoRouteData with $FooRoute`（mixin 必須）
- ログは `app_logger.dart` 経由で出力し、`print()` は使わない
- コミット前に `fvm flutter analyze` と `fvm flutter test` が通ることを確認する

## 開発フロー（Claude Code）

新機能は仕様駆動で進める。`.claude/skills/` に以下のスキルを用意している。

| ステップ | スキル | 内容 |
|---|---|---|
| 1 | `/create-spec` | 要件をヒアリングし `docs/specs/` に仕様書を作成 |
| 2 | `/implement-spec` | 仕様書をもとに TDD で実装 + Unit テスト |
| 3 | `/create-integration-test` | 受け入れ基準 (AC) を画面フローテストで検証 |
| — | `/api-connect` | API エンドポイントを Service → Repository → Controller に接続 |

実装完了前に `spec-reviewer` エージェント（`.claude/agents/`）が仕様と実装を突き合わせてレビューする。

## ドキュメント

| パス | 内容 |
|---|---|
| [CLAUDE.md](CLAUDE.md) | アーキテクチャ・規約の詳細（Claude Code 向けガイド） |
| [docs/global-release-best-practices.md](docs/global-release-best-practices.md) | 全世界配信に向けたベストプラクティス導入方針 |
| [docs/tasks/](docs/tasks/) | リリース準備タスク（環境分離・Crashlytics・セキュリティ・ダークモード/a11y・テスト） |
| `docs/specs/` | 機能ごとの仕様書（`/create-spec` で作成） |

## トラブルシューティング

**`*.g.dart` / `*.freezed.dart` が見つからない、または古い**

コード生成を再実行する。

```bash
fvm dart run build_runner build --delete-conflicting-outputs
```

**実機から API に接続できない**

- Mac と実機の両方で Tailscale が接続状態になっているか確認する
- `config/dev.json` の IP が Mac の Tailscale IP（`tailscale ip -4`）と一致しているか確認する
- `--dart-define-from-file=config/dev.json` を付けて起動しているか確認する
- API サーバーがポート `3000` で、`0.0.0.0` で待ち受けているか確認する
- macOS のファイアウォールで API サーバーへの受信接続がブロックされていないか確認する
- 実機のブラウザで `http://<Mac の Tailscale IP>:3000` が開けるか確認し、アプリ側の問題かネットワーク側の問題かを切り分ける

**Flutter のバージョン差異によるエラーが出る**

`flutter` / `dart` ではなく `fvm flutter` / `fvm dart` を使う。
