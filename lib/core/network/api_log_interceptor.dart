import 'dart:convert';

import 'package:dio/dio.dart';

import 'package:claude_code_learn/core/logging/app_logger.dart';

/// API 通信のログを、1 回のリクエスト・レスポンスごとに 1 件へまとめて出力するインターセプタ。
///
/// Dio 標準の `LogInterceptor` は 1 行ずつ出力するため、ロガーの枠が行ごとに分かれて
/// コピペしづらい。ここでは複数行の文字列を組み立ててから 1 回だけ出力する。
class ApiLogInterceptor extends Interceptor {
  ApiLogInterceptor({void Function(String message)? log})
      : _log = log ?? appLogger.d;

  final void Function(String message) _log;

  static const _startedAtKey = 'apiLogInterceptor.startedAt';

  static const _encoder = JsonEncoder.withIndent('  ', _toEncodable);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startedAtKey] = DateTime.now();
    final buffer = StringBuffer('→ ${options.method} ${options.uri}');
    if (options.headers.isNotEmpty) {
      buffer.write('\nheaders:');
      options.headers.forEach((key, value) => buffer.write('\n  $key: $value'));
    }
    if (options.data != null) {
      buffer.write('\nbody:\n${_format(options.data)}');
    }
    _log(buffer.toString());
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _log(_describeResponse(response));
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;
    if (response != null) {
      _log(_describeResponse(response));
    } else {
      final options = err.requestOptions;
      _log(
        '✕ ${options.method} ${options.uri}${_elapsed(options)}\n'
        '${err.type.name}: ${err.message ?? err.error}',
      );
    }
    handler.next(err);
  }

  String _describeResponse(Response<dynamic> response) {
    final options = response.requestOptions;
    final buffer = StringBuffer(
      '← ${response.statusCode} ${options.method} ${options.uri}${_elapsed(options)}',
    );
    final data = response.data;
    if (data != null && data != '') {
      buffer.write('\nbody:\n${_format(data)}');
    }
    return buffer.toString();
  }

  String _elapsed(RequestOptions options) {
    final startedAt = options.extra[_startedAtKey];
    if (startedAt is! DateTime) return '';
    return ' (${DateTime.now().difference(startedAt).inMilliseconds}ms)';
  }

  static String _format(Object? data) {
    if (data is String) return data;
    try {
      return _encoder.convert(data);
    } on Object {
      return '$data';
    }
  }

  /// Freezed の DTO など `toJson()` を持つオブジェクトを JSON として整形する。
  static Object? _toEncodable(Object? value) {
    try {
      return (value as dynamic).toJson();
    } on NoSuchMethodError {
      return '$value';
    }
  }
}
