# リフレッシュトークン対応 仕様書

- 作成日: 2026-11-19
- ステータス: approved <!-- draft → approved -->
- 関連: バックエンド `server/src/services/authService.ts`（`/auth/refresh` 実装済み）、API リファレンス `http://localhost:3000/reference`（OpenAPI: `/doc`）

## 1. 概要

ログイン・新規登録で受け取るリフレッシュトークンを保存し、アクセストークンの期限切れ（401）時に `POST /auth/refresh` で自動更新して元のリクエストを再送する。リフレッシュできない場合はセッションを破棄し、どの画面からでもログイン画面へ戻す。

## 2. 背景・目的

- バックエンドのアクセストークン（JWT）の有効期限は **15 分**。現状のアプリは 401 を受けると即ログアウト扱いになるため、15 分ごとにログインし直す必要がある。
- バックエンドは login / register / refresh のレスポンスで `refreshToken`（有効期限 **30 日**）を返すよう対応済み。アプリ側は `LoginResponse` に `refreshToken` を追加しただけで、保存も利用もしていない。
- 現状、401 時の未ログイン化（`AuthController.handleUnauthorized()`）は起きても、ログイン画面への遷移はプロフィール画面にしか実装されていない。タブ画面等ではセッションが切れても画面が変わらない。

### バックエンド仕様（前提）

| 項目 | 内容 |
|---|---|
| アクセストークン有効期限 | 15 分 |
| リフレッシュトークン有効期限 | 30 日 |
| ローテーション | refresh のたびに新しいリフレッシュトークンを発行。使用済みのものは即無効（再利用すると 401） |
| 端末 | 後勝ち方式。別端末でログイン / refresh すると、それ以前のリフレッシュトークンは無効。ただしアクセストークンは DB 照合しないため、旧端末は手元のアクセストークンが切れるまで（最長 15 分）使い続けられ、その後の refresh で 401 になる |
| ログアウト | `POST /auth/logout`（要 Bearer）でサーバー側のリフレッシュトークンを破棄 |
| レート制限 | `/auth/refresh` には login / register と同じ制限（IP 単位・1 分あたり 10 回、3 エンドポイント共通）がかかる（超過時 429 `RATE_LIMITED`） |
| 共通ヘッダ | **全エンドポイントで `Api-Version: 1` が必須**（`/auth/refresh` も含む）。欠けると 400 `VALIDATION_ERROR` |

## 3. ユーザーストーリー

- ログイン済みユーザーとして、アプリを使い続けている間は再ログインを求められたくない。なぜなら 15 分ごとのログインは利用の妨げになるから。
- ログイン済みユーザーとして、セッションが本当に切れたとき（30 日経過・別端末でのログイン）は、理由が分かる形でログイン画面に戻りたい。なぜなら黙って戻されると何が起きたか分からないから。
- 電波の悪い場所にいるユーザーとして、一時的な通信エラーでログアウトされたくない。

## 4. 画面仕様

### 4.1 画面一覧・遷移

| 画面 | ルート | 種別 | 遷移元 → 遷移先 |
|---|---|---|---|
| ログイン | `/login` | 変更 | 任意の認証必須画面 → ログイン（セッション切れ時、GoRouter redirect） |
| プロフィール | `/profile` 等（既存） | 変更 | ログアウト・退会後の遷移を redirect に一本化 |

新規画面はなし。

### 4.2 各画面の要素と挙動

**GoRouter redirect（`lib/core/router/app_router.dart`）**

- `authControllerProvider` の変化で GoRouter が再評価されるようにする（`refreshListenable`）。
- 判定ルール:
  - 認証状態がローディング中 → 何もしない（`null`）
  - 現在地がスプラッシュ（`/splash`）→ 何もしない（従来どおり SplashScreen が分岐）
  - 未ログイン（`AsyncData(null)`）かつ現在地が `/login`・`/signup` 以外 → `/login` へ
  - それ以外 → 何もしない
- ログイン済みで `/login`・`/signup` にいる場合の自動遷移は行わない（従来どおり各画面の `ref.listen` で Tab1 へ遷移）。

**ログイン画面（`lib/views/auth/login_screen.dart`）**

- セッション切れで戻された場合のみ、表示時に SnackBar「セッションの有効期限が切れました。再度ログインしてください」を表示する。
- 自分でログアウト・退会した場合、アプリ起動時のセッション復元に失敗した場合は表示しない。
- 表示は 1 回限り（表示後に通知フラグを消費する）。

**プロフィール画面（`lib/views/profile/profile_screen.dart`）**

- `user == null` 時の `LoginRoute().go(context)` を削除し、遷移は redirect に任せる。エラー時の SnackBar は従来どおり。

## 5. API 仕様

| メソッド | パス | 用途 | 変更 |
|---|---|---|---|
| POST | `/auth/login` | ログイン | レスポンスの `refreshToken` を保存する |
| POST | `/auth/register` | 新規登録 | 同上 |
| POST | `/auth/refresh` | トークン再発行 | **新規利用**。Bearer 不要 |
| POST | `/auth/logout` | ログアウト | 変更なし（期限切れ時は refresh → 再送で成功させる） |
| DELETE | `/users/me` | 退会 | 変更なし（同上） |

すべてのリクエストに `Api-Version: 1` ヘッダを付ける（refresh 専用 Dio も同じ）。

`POST /auth/refresh` Request:

```json
{ "refreshToken": "xxxxxxxx" }
```

Response 200（login / register と同じ形）:

```json
{
  "token": "eyJhbGciOi...",
  "refreshToken": "yyyyyyyy",
  "id": 1,
  "name": "山田太郎",
  "email": "taro@example.com"
}
```

Response 401（無効・期限切れ・使用済み）:

```json
{ "code": "UNAUTHORIZED", "detail": { "message": "リフレッシュトークンが無効です" } }
```

Response 400（`refreshToken` 欠落・空、`Api-Version` 欠落）:

```json
{ "code": "VALIDATION_ERROR", "detail": { "refreshToken": "Required" } }
```

アプリは空のリフレッシュトークンを送らない（保存されていなければ API を呼ばない。AC-13）。それでも 400 が返った場合はアプリ側の不具合とみなし、401 以外の失敗（AC-6）として扱いエラーログを出す。

Response 429（レート制限超過）: `{ "code": "RATE_LIMITED", ... }`。401 以外の失敗（AC-6）として扱う。

## 6. データ設計

### ドメインモデル (`lib/models/`)

変更なし（トークンはドメインモデルに含めない）。

### DTO (`lib/dto/`)

| 区分 | クラス | 変更 |
|---|---|---|
| requests | `RefreshRequest`（`refresh_request.dart`） | **新規**。`refreshToken: String` |
| responses | `LoginResponse` | 変更済み（`refreshToken` 追加）。`/auth/refresh` のレスポンスにも流用する |

## 7. レイヤー別変更点

| レイヤー | ファイル | 変更内容 |
|---|---|---|
| View | `lib/views/auth/login_screen.dart` | セッション切れ通知があれば SnackBar を表示し、通知を消費する |
| View | `lib/views/profile/profile_screen.dart` | `user == null` 時の遷移を削除（redirect に一本化） |
| Controller | `lib/controllers/auth_controller.dart` | `handleUnauthorized()` をセッション切れ用に整理（トークン破棄 → 未ログイン化 → セッション切れ通知を立てる）。起動時のセッション復元中（`build` 実行中）と、ログアウト・退会の処理中は通知を立てない（期限切れ状態でログアウトし refresh も 401 になるケースで SnackBar を出さないため） |
| Controller | `lib/controllers/session_expired_controller.dart` | **新規**。`@Riverpod(keepAlive: true)`。セッション切れ通知フラグ（`bool`）を持ち、`notify()` / `consume()` を提供 |
| Repository | `lib/repositories/auth_repository.dart` | `restoreSession()` の判定をアクセストークン or リフレッシュトークンの有無に変更 |
| Service | `lib/services/token_storage.dart` | アクセストークン・リフレッシュトークンを両方保存する。`saveTokens(accessToken, refreshToken)` / `readAccessToken()` / `readRefreshToken()` / `clear()`（両方削除） |
| Service | `lib/services/auth_service.dart` | login / signUp で両トークンを保存 |
| Service | `lib/services/token_refresh_service.dart` | **新規**。保存済みリフレッシュトークンで `/auth/refresh` を呼び、新しい両トークンを保存する。同時に複数回呼ばれても通信は 1 回にまとめる（実行中の Future を共有）。リフレッシュトークンが保存されていなければ API を呼ばず「無効」として扱う（AC-13） |
| Network | `lib/core/network/auth_interceptor.dart` | 401 時に refresh → 新トークンで元リクエストを 1 回だけ再送。失敗時の分岐は §8 のとおり。`/auth/refresh` を Bearer 注入・401 処理の対象外に追加 |
| Network | `lib/core/network/dio_client.dart` | refresh 専用の Dio（`AuthInterceptor` を含まない）を追加。refresh 自身の 401 で再帰・デッドロックしないようにするため。`baseUrl`・`Api-Version`・`Content-Type`・タイムアウトはメインの Dio と同じ `BaseOptions` を共有する（`Api-Version` 欠落は 400 になるため） |
| Network | `lib/core/network/api_client.dart` または refresh 専用 API クラス | `@POST('/auth/refresh') Future<LoginResponse> refresh(@Body() RefreshRequest req)` |
| Router | `lib/core/router/app_router.dart` | `refreshListenable` + `redirect`（§4.2） |
| Validator | — | 変更なし |

## 8. 受け入れ基準

<!-- AC-n の ID は Unit テスト・結合テストから参照される。削除・再採番しない -->

- **AC-1**: 未ログインのとき、正しい資格情報でログインすると、アクセストークンとリフレッシュトークンの両方が保存され、Tab1 へ遷移する
- **AC-2**: 未ログインのとき、新規登録に成功すると、アクセストークンとリフレッシュトークンの両方が保存され、Tab1 へ遷移する
- **AC-3**: ログイン済みでアクセストークンが期限切れのとき、認証が必要な API を呼ぶと、自動で `/auth/refresh` が呼ばれ、新しい両トークンが保存され、元のリクエストが新しいアクセストークンで再送されて成功する（ユーザーにエラーは表示されない）
- **AC-4**: アクセストークンが期限切れのとき、複数の API が同時に 401 を受けても、`/auth/refresh` の呼び出しは 1 回だけで、すべてのリクエストが新しいトークンで再送される
- **AC-5**: リフレッシュトークンが無効（期限切れ・使用済み・別端末でのログイン）で `/auth/refresh` が 401 を返したとき、両トークンが破棄されて未ログインになり、どの画面にいてもログイン画面へ遷移し、SnackBar「セッションの有効期限が切れました。再度ログインしてください」が 1 回表示される
- **AC-6**: `/auth/refresh` が 401 以外の理由で失敗したとき（通信エラー・タイムアウト・5xx・429）、トークンは保持されログイン状態のまま、元のリクエストのエラーとして従来どおりのエラー表示になる
- **AC-7**: refresh 後に再送したリクエストが再び 401 になったとき、それ以上 refresh を繰り返さず、AC-5 と同じセッション切れ処理になる
- **AC-8**: アプリ起動時、アクセストークンが期限切れでもリフレッシュトークンが有効なら、自動で refresh されてセッションが復元され、Tab1 へ遷移する
- **AC-9**: アプリ起動時、リフレッシュトークンが無効なら、両トークンが破棄されてログイン画面へ遷移する（セッション切れの SnackBar は表示しない）
- **AC-10**: ログイン済みのとき、ログアウトすると、API の成否にかかわらず両トークンが破棄されてログイン画面へ遷移する（セッション切れの SnackBar は表示しない。アクセストークン期限切れで refresh も 401 になった場合も同様）
- **AC-11**: ログイン済みのとき、退会すると、API の成否にかかわらず両トークンが破棄されてログイン画面へ遷移する（セッション切れの SnackBar は表示しない。アクセストークン期限切れで refresh も 401 になった場合も同様）
- **AC-12**: ログイン・新規登録の API が 401 を返したとき（資格情報誤り）、refresh は行われず、従来どおりエラーが表示される
- **AC-13**: リフレッシュトークンが保存されていない状態（旧バージョンからの更新直後など）で 401 を受けたとき、`/auth/refresh` は呼ばれず、AC-5 と同じセッション切れ処理になる

## 9. テスト観点

### Unit テスト

- `TokenStorage`: `saveTokens` で両方保存、`clear` で両方削除（`FlutterSecureStorage` をモック）— AC-1, AC-2, AC-10, AC-11
- `AuthService`: login / signUp で両トークンを保存 — AC-1, AC-2
- `TokenRefreshService`: 成功時に新トークンを保存して返す / 401 時に例外 / 同時呼び出しで API が 1 回 / リフレッシュトークン未保存なら API を呼ばず無効扱い — AC-3, AC-4, AC-5, AC-13
- refresh 専用 Dio: リクエストに `Api-Version: 1` と `Authorization` なしで送られる
- `AuthInterceptor`（Dio + モックアダプタ）:
  - 401 → refresh 成功 → 新トークンで再送 — AC-3
  - 同時 401 で refresh 1 回 — AC-4
  - refresh が 401 → `handleUnauthorized` が呼ばれる — AC-5
  - refresh が通信エラー / 5xx / 429 → `handleUnauthorized` が呼ばれず元のエラーが返る — AC-6
  - 再送も 401 → refresh 2 回目なし、`handleUnauthorized` — AC-7
  - `/auth/login`・`/auth/register`・`/auth/refresh` の 401 は refresh 対象外 — AC-12
- `AuthController`: `handleUnauthorized` でトークン破棄・`AsyncData(null)`・通知フラグ ON / `build` 中は通知 OFF / logout・deleteAccount で通知 OFF / logout・deleteAccount 処理中に `handleUnauthorized` が呼ばれても通知 OFF — AC-5, AC-9, AC-10, AC-11
- `SessionExpiredController`: `notify` → `consume` で 1 回だけ true
- Router redirect: 未ログイン × 認証必須ルート → `/login` / `/splash`・`/login`・`/signup` はそのまま / ローディング中はそのまま

### 結合テスト

- ログイン → 両トークン保存 → Tab1（AC-1）
- 新規登録 → 両トークン保存 → Tab1（AC-2）
- ログイン後、API が 401 → refresh 成功 → 画面にエラーが出ず表示される（AC-3）
- ログイン後、API が 401 → refresh も 401 → ログイン画面 + SnackBar（AC-5）
- ログイン後、refresh が通信エラー → ログイン状態のままエラー表示（AC-6）
- 起動時、期限切れアクセストークン + 有効リフレッシュトークン → Tab1（AC-8）
- 起動時、無効リフレッシュトークン → ログイン画面・SnackBar なし（AC-9）
- ログアウト → ログイン画面・SnackBar なし（AC-10）

## 10. スコープ外

- 期限前の先回りリフレッシュ（JWT の `exp` を読んで期限前に refresh する）。401 → refresh → 再送でユーザーからは途切れなく見えるため不要とする
- 複数端末での同時ログイン（後勝ち方式はサーバー仕様。アプリ側では変更しない）
- 既にアクセストークンのみを保存している既存端末の移行。リフレッシュトークンが無いため、アクセストークン期限切れ時に一度ログイン画面へ戻る（AC-13 → AC-5 の挙動）ことを許容する
- refresh レスポンスに含まれるユーザー情報での `AuthController` の状態更新

## 11. 未決事項

<!-- approved にする前に空にする（または「実装に影響しない」と合意する） -->

なし（§10 スコープ外の 3 項目は 2026-11-19 にユーザー承認済み。2026-11-20 に API リファレンスとの突き合わせで §2・§5・§7・AC-10/11/13 を追記）
