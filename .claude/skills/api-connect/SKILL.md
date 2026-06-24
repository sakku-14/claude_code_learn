---
name: api-connect
description: API エンドポイントを Service → Repository → Controller の3層に繋ぎこむ実装を行う
argument-hint: <エンドポイント概要>  例: "GET /posts/{id} で投稿を取得"
allowed-tools: [Read, Write, Edit, Bash, Glob, Grep]
---

# api-connect skill

このプロジェクトの 4 層 MVC (View → Controller → Repository → Service) アーキテクチャに沿って、API エンドポイントの繋ぎこみを実装する。

## ユーザーの要求

$ARGUMENTS

## 実装手順

以下の順番で実装すること。各ステップ前に関連ファイルを必ず Read してから編集する。

### Step 1: 既存コードを把握する

- `lib/core/network/api_client.dart` — 既存エンドポイント一覧
- `lib/dto/requests/` — 既存 Request DTO
- `lib/dto/responses/` — 既存 Response DTO
- 関連する model (`lib/models/`)
- 関連する service/repository/controller

### Step 2: DTO を作成・更新する

**Request DTO** (`lib/dto/requests/<name>_request.dart`) が必要なら作成:
```dart
@freezed
abstract class XxxRequest with _$XxxRequest {
  const factory XxxRequest({ required Type field }) = _XxxRequest;
  factory XxxRequest.fromJson(Map<String, dynamic> json) => _$XxxRequestFromJson(json);
}
```

**Response DTO** (`lib/dto/responses/<name>_response.dart`) を作成:
- `@freezed` + `fromJson` factory を持つ
- `toDomain()` extension メソッドでドメインモデルに変換する
- `post_response.dart` のパターンを踏襲する

### Step 3: ドメインモデルを確認・更新する

`lib/models/` のドメインモデルが API レスポンスの形に合っているか確認。
必要なら新規作成 (`fromJson` なし、`@freezed abstract class` のみ)。

### Step 4: ApiClient にエンドポイントを追加する

`lib/core/network/api_client.dart` に retrofit アノテーションで追加:
```dart
@GET('/endpoint/{id}')
Future<XxxResponse> getXxx(@Path('id') int id);

@POST('/endpoint')
Future<XxxResponse> createXxx(@Body() XxxRequest req);
```

### Step 5: Service を実装する

`lib/services/<feature>_service.dart` に `DioException → ApiException` 変換付きで実装:
```dart
Future<DomainModel> fetchXxx(int id) async {
  try {
    final response = await _api.getXxx(id);
    return response.toDomain();
  } on DioException catch (e) {
    throw (e.error is ApiException)
        ? e.error as ApiException
        : ApiException.unknown(cause: e);
  }
}
```

### Step 6: Repository を実装する

`lib/repositories/<feature>_repository.dart` で Service に委譲:
```dart
Future<DomainModel> fetchXxx(int id) => _service.fetchXxx(id);
```

### Step 7: Controller を実装・更新する

`lib/controllers/<feature>_controller.dart` で Repository を呼ぶ。
`AsyncValue.guard` パターンを使う。

### Step 8: コード生成を実行する

```bash
fvm dart run build_runner build --delete-conflicting-outputs
```

### Step 9: 静的解析

```bash
fvm flutter analyze
```
エラーがあれば修正してから完了報告する。

## 必ず守るルール

- **import は全て `package:` スタイル** (`../` 相対パスは禁止)
- **DTO は Service 層を越えない** — Controller や View が DTO を直接参照してはいけない
- **Service は `toDomain()` で変換してから返す**
- **`@Riverpod(keepAlive: true)`** を Repository / Service に付ける
- **GoRouter 17.x**: `class XxxRoute extends GoRouteData with $XxxRoute`
- **Freezed 3.x**: `@freezed abstract class X with _$X` (`abstract` 必須)
