import 'package:flutter/material.dart';

import 'package:claude_code_learn/core/network/api_error_type.dart';
import 'package:claude_code_learn/core/network/api_exception.dart';

class ApiErrorView extends StatelessWidget {
  const ApiErrorView({required this.error, this.onRetry, super.key});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final message = _messageFor(error);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_outline, size: 48, color: Colors.red),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center),
        if (onRetry != null) ...[
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ],
    );
  }

  String _messageFor(Object error) {
    if (error is! ApiException) return '予期せぬエラーが発生しました';
    return switch (error) {
      NetworkApiException() => 'ネットワーク接続を確認してください',
      TimeoutApiException() => '通信がタイムアウトしました',
      ServerApiException(:final statusCode, :final errorType) => switch (errorType) {
          ApiErrorType.notFound => 'データが見つかりませんでした',
          ApiErrorType.unknown => 'エラーが発生しました（$statusCode）',
        },
      UnknownApiException() => '予期せぬエラーが発生しました',
    };
  }
}
