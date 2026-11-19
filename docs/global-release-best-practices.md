# 全世界配信に向けたベストプラクティス導入方針

このアプリを全世界に配信する前提で、現状のコードベースを評価し、取り入れるべきベストプラクティスと実装方針をまとめる。
実装手順は `docs/tasks/` 配下に分割してあり、各ファイルは単体で実装に着手できる自己完結型のガイドになっている。

## 現状評価

### 既にできている点

| 項目 | 内容 |
|---|---|
| アーキテクチャ | View → Controller → Repository → Service の4層 + Riverpod 3.x / Retrofit。レイヤー境界が明確 |
| エラーハンドリング | `ApiErrorInterceptor` が `DioException` を型付き `ApiException` に変換し、`apiErrorMessage()` でユーザー向け文言に変換する一貫したパイプライン |
| トークン保存 | `flutter_secure_storage`(Keychain / Keystore)で JWT を保存 |
| 構造化ログ | `logger` パッケージを `app_logger.dart` に集約(`print()` 禁止) |
| 環境設定の入口 | `--dart-define-from-file=config/dev.json` による API_BASE_URL 注入 |

### 不足している点(今回対応)

| # | 項目 | 現状の問題 | 実装ガイド |
|---|---|---|---|
| 1 | 環境分離 | dev 設定のみ。stg / prod の切り替え手段がない | [tasks/01-env-separation.md](tasks/01-env-separation.md) |
| 2 | クラッシュレポート | Crashlytics 等がなく、本番のクラッシュを検知できない。グローバルエラーハンドラも未設定 | [tasks/02-crashlytics.md](tasks/02-crashlytics.md) |
| 3 | セキュリティ | release でもリクエスト/レスポンスボディ(トークン含む)がログ出力される。cleartext HTTP が全ビルドで許可。難読化未設定 | [tasks/03-security.md](tasks/03-security.md) |
| 4 | ダークモード / a11y | ライトテーマのみ。ハードコード色がダークで破綻。アイコンのみボタンに semantic label なし | [tasks/04-dark-mode-a11y.md](tasks/04-dark-mode-a11y.md) |
| 5 | テスト | `test/widget_test.dart` が空で実質ゼロ | [tasks/05-tests.md](tasks/05-tests.md) |

## 実装順序

**01 環境分離 → 02 Crashlytics → 03 セキュリティ → 04 ダークモード / a11y → 05 テスト**

- 02 は 01 の `Env.crashlyticsEnabled` フラグに依存するため、01 を先に行う。
- 03・04・05 は相互に独立しており、並行・順不同で実施できる。

## 将来課題(今回スコープ外)

優先度順。全世界配信までにはいずれも必要になる。

1. **多言語対応 (i18n)** — 最重要。現状は全 UI 文字列が日本語ハードコード。`flutter_localizations` + `.arb` ファイルで日英対応し、`api_error_message.dart` のエラーメッセージも `.arb` 化する。サーバー返却の `message` をそのまま表示している箇所はエラーコードベースの変換に変更が必要。
2. **リリース準備** — `applicationId` / bundle ID が `com.example.claude_code_learn` のまま。正式な ID への変更と Android リリース署名(keystore + `key.properties`)の設定。
3. **CI/CD** — GitHub Actions で PR 時に `fvm flutter analyze` + `fvm flutter test` を自動実行。
4. **ディープリンク** — go_router のパスは機能するが、Android App Links(intent-filter + assetlinks.json)/ iOS Universal Links(Associated Domains)のネイティブ設定がない。
