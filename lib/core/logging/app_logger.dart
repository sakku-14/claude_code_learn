import 'package:logger/logger.dart';

/// アプリ全体で共有する構造化ロガー。
///
/// `print()` の代わりにこれを使う。ネットワーク層・エラー処理・View から参照する。
final appLogger = Logger(
  printer: PrettyPrinter(
    methodCount: 0,
    errorMethodCount: 5,
    lineLength: 80,
    printEmojis: true,
  ),
);
