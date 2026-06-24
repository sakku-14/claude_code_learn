import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'token_storage.g.dart';

/// 認証トークン（JWT）の永続化を担う。
///
/// I/O はサービス層の責務のため、トークンの保存・取得・破棄をここに集約する。
class TokenStorage {
  const TokenStorage(this._storage);

  static const _tokenKey = 'auth_token';

  final FlutterSecureStorage _storage;

  Future<void> save(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<String?> read() => _storage.read(key: _tokenKey);

  Future<void> clear() => _storage.delete(key: _tokenKey);
}

@Riverpod(keepAlive: true)
TokenStorage tokenStorage(Ref ref) =>
    const TokenStorage(FlutterSecureStorage());
