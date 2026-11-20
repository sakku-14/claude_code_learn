import 'package:flutter_test/flutter_test.dart';

import 'package:claude_code_learn/dto/requests/refresh_request.dart';
import 'package:claude_code_learn/dto/responses/login_response.dart';
import 'package:claude_code_learn/models/user.dart';

void main() {
  group('LoginResponse.fromJson', () {
    test('refreshToken を含むレスポンスのとき、両トークンとユーザー情報を読み取れる', () {
      final response = LoginResponse.fromJson({
        'token': 'access-1',
        'refreshToken': 'refresh-1',
        'id': 1,
        'name': '山田太郎',
        'email': 'taro@example.com',
      });

      expect(response.token, 'access-1');
      expect(response.refreshToken, 'refresh-1');
      expect(
        response.toDomain(),
        const User(id: 1, name: '山田太郎', email: 'taro@example.com'),
      );
    });
  });

  group('RefreshRequest.toJson', () {
    test('refreshToken をキー refreshToken で出力する', () {
      expect(
        const RefreshRequest(refreshToken: 'refresh-1').toJson(),
        {'refreshToken': 'refresh-1'},
      );
    });
  });
}
