import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:claude_code_learn/core/constants/app_constants.dart';
import 'package:claude_code_learn/core/network/dio_client.dart';
import 'package:claude_code_learn/core/network/refresh_api_client.dart';
import 'package:claude_code_learn/dto/requests/refresh_request.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  group('refreshApiClient.refresh', () {
    test('Api-Version ヘッダ付き・Authorization なしで POST /auth/refresh を送り、レスポンスを読み取る', () async {
      final container = ProviderContainer.test();
      final adapter = FakeHttpAdapter((_) async => FakeResponse(200, loginJson()));
      container.read(refreshDioClientProvider).httpClientAdapter = adapter;

      final response = await container
          .read(refreshApiClientProvider)
          .refresh(const RefreshRequest(refreshToken: 'refresh-old'));

      final req = adapter.requests.single;
      expect(req.method, 'POST');
      expect(req.uri.toString(), '${AppConstants.apiBaseUrl}/auth/refresh');
      expect(req.headers['Api-Version'], AppConstants.apiVersion);
      expect(req.headers.containsKey('Authorization'), isFalse);
      expect(jsonDecode(jsonEncode(req.data)), {'refreshToken': 'refresh-old'});
      expect(response.token, 'access-new');
      expect(response.refreshToken, 'refresh-new');
    });
  });
}
