# claude_code_learn

REST API と連携する Flutter 製モバイルアプリ。
JWT 認証（リフレッシュトークンによるセッション自動延長を含む）、プロフィール管理、投稿表示を実装している。

**設計・実装のポイント**

- View → Controller → Repository → Service の 4 層構成で責務を分離し、層をまたぐ依存を一方向に限定
- Riverpod 3.x による状態管理と依存注入。認証状態を 1 つの Controller に集約し、画面間で共有
- 型付きルート（go_router_builder）と認証状態に連動したリダイレクトによる画面遷移制御
- 401 検知 → トークン再発行 → リクエスト再送をインターセプターで透過的に処理（並行リクエスト時の多重リフレッシュも防止）
- API エラーを型付き例外に正規化し、ユーザー向けメッセージへの変換を 1 か所に集約
- ドメインモデルと DTO を分離し、API の形式変更の影響を Service 層に閉じ込める
- Unit / Widget / 結合テストによる品質担保

## 目次

- [機能一覧](#機能一覧)
- [技術スタック](#技術スタック)
- [前提条件](#前提条件)
- [セットアップ](#セットアップ)
- [開発コマンド](#開発コマンド)
- [実機での動作確認（Tailscale）](#実機での動作確認tailscale)
- [アーキテクチャ](#アーキテクチャ)
  - [全体像](#全体像)
  - [レイヤー構成](#レイヤー構成)
  - [ディレクトリ構成](#ディレクトリ構成)
  - [Provider の依存関係](#provider-の依存関係)
  - [データの流れ（Model と DTO）](#データの流れmodel-と-dto)
  - [画面構成とルーティング](#画面構成とルーティング)
  - [認証状態の管理](#認証状態の管理)
  - [通信とトークンリフレッシュ](#通信とトークンリフレッシュ)
  - [エラーハンドリング](#エラーハンドリング)
- [テスト構成](#テスト構成)
- [コーディング規約](#コーディング規約)
- [開発プロセス](#開発プロセス)
- [ドキュメント](#ドキュメント)
- [トラブルシューティング](#トラブルシューティング)

## 機能一覧

| 機能 | 内容 | 画面 / ルート | API |
|---|---|---|---|
| スプラッシュ | 起動時に一定時間表示し、認証状態に応じてメイン画面かログイン画面へ遷移 | `/splash` | — |
| 自動ログイン | 起動時に保存済みトークンでセッションを復元。失敗時は未ログイン扱い | （スプラッシュ中） | `GET /users/me` |
| 新規登録 | 名前・メールアドレス・パスワードで登録し、そのままログイン | `/signup` | `POST /auth/register` |
| ログイン | メールアドレス・パスワードでログイン | `/login` | `POST /auth/login` |
| セッション自動延長 | アクセストークン期限切れ（401）時にリフレッシュトークンで再発行し、リクエストを自動で再送 | — | `POST /auth/refresh` |
| セッション切れ通知 | リフレッシュできない場合はログイン画面へ戻し、セッション切れを 1 回だけ通知 | `/login` | — |
| タブナビゲーション | ボトムタブ 4 つのメイン画面（タブごとに画面スタックを保持） | `/tab1` 〜 `/tab4` | — |
| 投稿表示 | 投稿の詳細（本文・タグ・閲覧数など）を表示 | `/posts/:id` | `GET /posts/{id}` |
| プロフィール表示 | ログイン中ユーザーの名前・メールアドレスを表示 | `/profile` | — |
| 名前の編集 | プロフィールの名前を変更し、保存後に前の画面へ戻る | `/profile/edit` | `PATCH /users/me` |
| ログアウト | API の成否にかかわらずトークンを破棄して未ログインにする | `/profile` | `POST /auth/logout` |
| 退会 | 確認ダイアログの後にアカウントを削除し、未ログインにする | `/profile` | `DELETE /users/me` |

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

## アーキテクチャ

**View → Controller → Repository → Service** の 4 層 MVC。状態管理と依存注入は Riverpod、画面遷移は GoRouter で行う。

> [!TIP]
> 以下の図は [Mermaid](https://mermaid.js.org/) で書いている。GitHub や Android Studio / VS Code の Markdown プレビューでそのまま図として表示される。

### 全体像

```mermaid
flowchart TB
    subgraph Presentation["Presentation（lib/views, core/router）"]
        Router["GoRouter<br/>appRouterProvider"]
        Views["Screens<br/>HookConsumerWidget"]
    end

    subgraph State["State（lib/controllers）"]
        Controllers["Controllers<br/>AsyncNotifier / 関数 Provider"]
    end

    subgraph Data["Data（lib/repositories）"]
        Repos["Repositories"]
    end

    subgraph Infra["Infrastructure（lib/services, core/network）"]
        Services["Services<br/>DTO → Model 変換"]
        ApiClient["ApiClient（Retrofit）<br/>+ Dio + Interceptors"]
        Storage["TokenStorage"]
    end

    subgraph External["外部"]
        API[("REST API<br/>:3000")]
        Secure[("Keychain /<br/>Keystore")]
    end

    Router --> Views
    Views -- "ref.watch / ref.read" --> Controllers
    Router -. "認証状態を監視" .-> Controllers
    Controllers --> Repos
    Repos --> Services
    Repos --> Storage
    Services --> ApiClient
    Services --> Storage
    ApiClient -- "HTTP（JSON）" --> API
    Storage --> Secure
```

### レイヤー構成

```mermaid
flowchart LR
    V["View<br/>画面描画・入力"] --> C["Controller<br/>画面の状態"]
    C --> R["Repository<br/>データアクセスの窓口"]
    R --> S["Service<br/>外部 I/O"]
    S --> E[("API / Storage")]
```

依存は **左から右への一方向のみ**。逆方向や層の飛び越し（View → Repository など）は禁止。

| レイヤー | 責務 | 参照してよい | 参照してはいけない | 主なクラス |
|---|---|---|---|---|
| View | 描画・ユーザー入力・画面遷移 | Controller の状態・公開メソッド | Repository, Service | `LoginScreen`, `ProfileScreen` |
| Controller | 画面が使う状態（`AsyncValue`）の保持と更新 | Repository | Service, Widget | `AuthController`, `PostController` |
| Repository | Controller に見せるデータ操作の窓口 | Service, Model | View, Controller | `AuthRepository`, `PostRepository` |
| Service | HTTP / ストレージ I/O、DTO → Model 変換、例外の正規化 | Model, DTO | View, Controller, Repository | `AuthService`, `TokenRefreshService`, `TokenStorage` |

- Controller は画面単位ではなく **状態の責務単位** で分割する（例: 認証状態は `AuthController` に集約し、ログイン画面・プロフィール画面などから共有する）。
- Provider のライフサイクル:
  - `@Riverpod(keepAlive: true)` … Repository / Service / Router / アプリ全体で共有する Controller（`AuthController`, `SessionExpiredController`）
  - `@riverpod`（autoDispose） … 画面スコープの Controller（`PostController`, `ProfileEditController`, `splashInit`）

### ディレクトリ構成

```
lib/
├── main.dart              # ProviderScope + runApp
├── app.dart               # MaterialApp.router
├── models/                # ドメインモデル（@freezed、fromJson なし）      … User, Post
├── dto/
│   ├── requests/          # API リクエストボディ（1 ファイル 1 クラス）    … LoginRequest など
│   ├── responses/         # API レスポンス（fromJson + toDomain()）       … LoginResponse など
│   └── shared/            # requests / responses の共通クラス
├── views/                 # 画面（HookConsumerWidget）
│   ├── splash/            #   スプラッシュ
│   ├── auth/              #   ログイン・新規登録
│   ├── main/              #   ボトムタブのシェル
│   ├── tab1/ 〜 tab4/      #   各タブの画面
│   ├── post/              #   投稿詳細
│   ├── profile/           #   プロフィール・名前編集
│   └── widgets/           #   共通ウィジェット（ApiErrorView）
├── controllers/           # @riverpod Notifier / 関数 Provider
├── repositories/          # Service をラップするデータアクセス層
├── services/              # 外部 I/O（HTTP / トークン保存 / トークンリフレッシュ）
└── core/
    ├── constants/         # 定数（API 接続先・スプラッシュ時間など）
    ├── logging/           # ロガー（app_logger.dart）
    ├── network/           # Dio / Retrofit クライアント・インターセプター・API 例外
    ├── router/            # @TypedGoRoute + GoRouter（認証リダイレクト含む）
    ├── theme/             # テーマ
    └── validators/        # 入力バリデーター（純粋関数）
```

### Provider の依存関係

Riverpod の Provider 同士の依存（`ref.watch` / `ref.read`）。上から下へ依存する。

```mermaid
flowchart TB
    subgraph Controllers
        authC["authControllerProvider<br/>keepAlive"]
        sessC["sessionExpiredControllerProvider<br/>keepAlive"]
        profC["profileEditControllerProvider"]
        postC["postControllerProvider(id)"]
        splash["splashInitProvider"]
    end

    subgraph Repositories
        authR["authRepositoryProvider"]
        postR["postRepositoryProvider"]
    end

    subgraph Services
        authS["authServiceProvider"]
        postS["postServiceProvider"]
        refreshS["tokenRefreshServiceProvider"]
        tokenS["tokenStorageProvider"]
    end

    subgraph Network["core/network"]
        api["apiClientProvider"]
        refreshApi["refreshApiClientProvider"]
        dio["dioClientProvider<br/>Auth / Error / Log Interceptor"]
        refreshDio["refreshDioClientProvider<br/>Error / Log Interceptor"]
    end

    router["appRouterProvider"]

    router -.-> authC
    authC --> authR
    authC --> sessC
    profC --> authR
    profC --> authC
    postC --> postR

    authR --> authS
    authR --> tokenS
    postR --> postS

    authS --> api
    authS --> tokenS
    postS --> api
    refreshS --> refreshApi
    refreshS --> tokenS

    api --> dio
    refreshApi --> refreshDio
    dio -. "401 時" .-> refreshS
    dio -. "セッション切れ時" .-> authC
```

> [!NOTE]
> リフレッシュ用の `refreshDioClientProvider` は `AuthInterceptor` を持たない別の Dio。リフレッシュ要求自体が 401 になったときに、再びリフレッシュを呼んで無限ループするのを防ぐため。

### データの流れ（Model と DTO）

- `models/` … ドメインモデル。Controller の State が参照する。`fromJson` を持たない（JSON は API の都合でありドメインの関心ではない）。
- `dto/` … API の入出力の形。`responses/` は `fromJson` と `toDomain()` を持つ。
- **DTO は Service 層の外に出さない。** Service 内で `toDomain()` によりドメインモデルへ変換してから返す。

ログインを例にした処理の流れ:

```mermaid
sequenceDiagram
    autonumber
    actor U as ユーザー
    participant V as LoginScreen
    participant C as AuthController
    participant R as AuthRepository
    participant S as AuthService
    participant A as ApiClient
    participant T as TokenStorage

    U->>V: メール・パスワードを入力して送信
    V->>V: validators でフォーム検証
    V->>C: login(email, password)
    C->>C: state = AsyncLoading
    C->>R: login(LoginRequest)
    R->>S: login(LoginRequest)
    S->>A: POST /auth/login
    A-->>S: LoginResponse（DTO）
    S->>T: saveTokens(access, refresh)
    S->>S: toDomain() で User に変換
    S-->>R: User（Model）
    R-->>C: User
    C->>C: state = AsyncData(User)
    C-->>V: 状態変化を通知
    V->>V: Tab1Route().go(context)
```

### 画面構成とルーティング

ルートは `go_router_builder` の型付きルート（`@TypedGoRoute`）で `lib/core/router/app_router.dart` に定義している。

```mermaid
flowchart LR
    Start((起動)) --> Splash["/splash<br/>SplashScreen"]
    Splash -- "ログイン済み" --> Shell
    Splash -- "未ログイン" --> Login["/login<br/>LoginScreen"]
    Login -- "push" --> SignUp["/signup<br/>SignUpScreen"]
    Login -- "ログイン成功" --> Shell
    SignUp -- "登録成功" --> Shell

    subgraph Shell["MainShellRoute（ボトムタブ）"]
        direction TB
        Tab1["/tab1"]
        Tab2["/tab2"]
        Tab3["/tab3"]
        Tab4["/tab4"]
    end

    Tab1 -- "push" --> Post["/posts/:id<br/>PostScreen"]
    Tab4 -- "push" --> Profile["/profile<br/>ProfileScreen"]
    Profile -- "push" --> Edit["/profile/edit<br/>ProfileEditScreen"]
    Profile -- "ログアウト / 退会" --> Login
```

| ルート | クラス | 種別 | 備考 |
|---|---|---|---|
| `/splash` | `SplashRoute` | トップレベル | 初期ルート |
| `/login`, `/signup` | `LoginRoute`, `SignUpRoute` | トップレベル | タブバーなし。未ログインでも表示可 |
| `/tab1` 〜 `/tab4` | `Tab1Route` 〜 `Tab4Route` | `StatefulShellRoute` の各ブランチ | タブごとに画面スタックを保持 |
| `/posts/:id` | `PostRoute` | トップレベル | タブの上に push |
| `/profile`, `/profile/edit` | `ProfileRoute`, `ProfileEditRoute` | トップレベル（edit は子ルート） | タブの上に push |

**認証ガード:** `GoRouter.redirect` で、未ログイン（`AsyncData(null)`）のときに `/splash` `/login` `/signup` 以外へアクセスすると `/login` へリダイレクトする。ログアウト・退会・セッション切れのいずれでも、このリダイレクトでログイン画面へ戻る。

> [!NOTE]
> `refreshListenable` は「未ログインかどうか」が変わったときだけ発火させ、ユーザー情報の更新（名前変更など）ではルーターを再評価しない。不要な再評価を避け、push した画面の pop と競合しないようにするため。

### 認証状態の管理

認証状態は `AuthController`（`@Riverpod(keepAlive: true)`）が `AsyncValue<User?>` として一元管理する。

```mermaid
stateDiagram-v2
    [*] --> Restoring: アプリ起動（build）
    Restoring: AsyncLoading（セッション復元中）
    Restoring --> LoggedIn: 保存済みトークンで GET /users/me 成功
    Restoring --> LoggedOut: トークンなし / 復元失敗

    LoggedOut: AsyncData(null)（未ログイン）
    LoggedIn: AsyncData(User)（ログイン中）
    Loading: AsyncLoading
    Failed: AsyncError（ログイン・登録失敗）

    LoggedOut --> Loading: login() / signUp()
    Failed --> Loading: 再試行
    Loading --> LoggedIn: 成功
    Loading --> Failed: 失敗

    LoggedIn --> LoggedIn: updateUser()（名前変更）
    LoggedIn --> Ending: logout() / deleteAccount()
    Ending: AsyncLoading（終了処理中）
    Ending --> LoggedOut: API の成否にかかわらず
    LoggedIn --> LoggedOut: handleUnauthorized()（セッション切れ）
```

| 状態 | 意味 | 画面への影響 |
|---|---|---|
| `AsyncLoading` | 復元・ログイン・ログアウト処理中 | ボタンを無効化、インジケーター表示 |
| `AsyncData(null)` | 未ログイン | Router が `/login` へリダイレクト |
| `AsyncData(User)` | ログイン中 | メイン画面・プロフィールを表示 |
| `AsyncError` | ログイン・登録の失敗 | SnackBar でエラーメッセージを表示 |

- スプラッシュは `splashInitProvider`（一定時間の待機）と `authControllerProvider`（セッション復元）の **両方が完了してから** 遷移先を決める。
- セッション切れのときだけ `SessionExpiredController` が通知を立て、ログイン画面が 1 回だけメッセージを表示する（自分でのログアウト・退会では表示しない）。

### 通信とトークンリフレッシュ

HTTP 通信は Retrofit（`ApiClient`）+ Dio。Dio には次のインターセプターをこの順で登録している。

```mermaid
flowchart LR
    Req["リクエスト"] --> Auth["AuthInterceptor<br/>Bearer 付与 / 401 時にリフレッシュして再送"]
    Auth --> Err["ApiErrorInterceptor<br/>DioException → ApiException"]
    Err --> Log["ApiLogInterceptor<br/>1 リクエスト 1 ログに集約"]
    Log --> API[("API")]
```

アクセストークンの期限切れ（401）を検知すると、リフレッシュトークンで新しいトークンを取得し、元のリクエストを 1 回だけ自動で再送する。

```mermaid
sequenceDiagram
    autonumber
    participant S as Service
    participant I as AuthInterceptor
    participant API as API
    participant RS as TokenRefreshService
    participant T as TokenStorage
    participant C as AuthController

    S->>I: リクエスト
    I->>T: readAccessToken()
    I->>API: Authorization: Bearer 旧トークン
    API-->>I: 401 Unauthorized
    I->>RS: refresh()
    Note over RS: 実行中の refresh があれば同じ Future を共有<br/>（リフレッシュトークンは使い捨てのため）
    RS->>API: POST /auth/refresh（別の Dio）
    alt リフレッシュ成功
        API-->>RS: 新しいアクセス・リフレッシュトークン
        RS->>T: saveTokens()
        RS-->>I: 新しいアクセストークン
        I->>API: 元のリクエストを再送（1 回だけ）
        API-->>I: 200 OK
        I-->>S: レスポンス
    else リフレッシュトークンが無効（401 / 未保存）
        RS-->>I: RefreshTokenInvalidException
        I->>C: handleUnauthorized()
        C->>C: トークン破棄 → AsyncData(null)<br/>セッション切れを通知
        I-->>S: 元の 401 エラー
    else 通信エラー・5xx など
        RS-->>I: 元の例外
        I-->>S: 元のエラー（セッションは維持）
    end
```

- `/auth/login` `/auth/register` `/auth/refresh` は Bearer を付けず、401 でもリフレッシュしない（資格情報の誤りとして扱う）。
- 再送したリクエストも 401 の場合は、リフレッシュを繰り返さずにセッション切れとする。

### エラーハンドリング

```mermaid
flowchart LR
    D["DioException"] -- "ApiErrorInterceptor" --> AE["ApiException<br/>network / timeout / server / unknown"]
    AE -- "Service の _guard で throw" --> Ctrl["Controller<br/>AsyncValue.guard → AsyncError"]
    Ctrl --> View["View"]
    View -- "apiErrorMessage(e)" --> Msg["ユーザー向け文言<br/>SnackBar / ApiErrorView"]
```

- `ApiException.server` はバックエンドのエラー形式 `{ code, detail }` を `ApiErrorType`（`VALIDATION_ERROR`, `UNAUTHORIZED`, `CONFLICT` など）と項目別エラーに変換して保持する。
- ユーザー向け文言への変換は `apiErrorMessage()` に集約し、画面ごとに文言を書かない。

詳細なルールは [CLAUDE.md](CLAUDE.md) を参照。

## テスト構成

```
test/
├── controllers/     # Controller の状態遷移（AuthController など）
├── core/            # ロガー・ネットワーク（インターセプター）・ルーター・バリデーター
├── dto/             # DTO の fromJson / toDomain
├── repositories/    # Repository
├── services/        # Service（AuthService, TokenRefreshService, TokenStorage）
├── views/           # 画面単体のウィジェットテスト
├── integration/     # 画面フローの結合テスト（仕様書の受け入れ基準を検証）
└── helpers/         # テスト用フェイク（FakeApiClient, FakeHttpAdapter など）
```

外部 I/O は `helpers/` のフェイクに差し替え、Provider の `overrides` で注入してテストする。

## コーディング規約

- `lib/` 内の import はすべて `package:claude_code_learn/...` 形式（相対パス禁止）
- Freezed 3.x では `@freezed abstract class X with _$X`（`abstract` 必須）
- GoRouter のルートは `class FooRoute extends GoRouteData with $FooRoute`（mixin 必須）
- ログは `app_logger.dart` 経由で出力し、`print()` は使わない
- コミット前に `fvm flutter analyze` と `fvm flutter test` が通ることを確認する

## 開発プロセス

新機能は仕様駆動で開発している。仕様書に受け入れ基準（AC）を定義し、実装・テスト・レビューのすべてをその基準に照らして進める。

```mermaid
flowchart LR
    Spec["1. 仕様書作成<br/>要件・受け入れ基準を定義<br/>docs/specs/"] --> Impl["2. 実装<br/>TDD で実装 + Unit テスト"]
    Impl --> IT["3. 結合テスト<br/>受け入れ基準を<br/>画面フローで検証"]
    IT --> Review["4. レビュー<br/>仕様と実装の突き合わせ"]
```

各工程の手順は Claude Code のスキル（`.claude/skills/`）として定型化し、仕様書の書式・テストの粒度・レイヤー境界のチェックを毎回同じ基準で行えるようにしている。

## ドキュメント

| パス | 内容 |
|---|---|
| [CLAUDE.md](CLAUDE.md) | アーキテクチャ・コーディング規約の詳細 |
| [docs/global-release-best-practices.md](docs/global-release-best-practices.md) | 全世界配信に向けたベストプラクティス導入方針 |
| [docs/tasks/](docs/tasks/) | リリース準備タスク（環境分離・Crashlytics・セキュリティ・ダークモード/a11y・テスト） |
| [docs/specs/](docs/specs/) | 機能ごとの仕様書。例: [リフレッシュトークン対応](docs/specs/2026-11-19-refresh-token.md) |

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
