import 'package:logger/logger.dart';

/// アプリ全体で共有する構造化ロガー。
///
/// `print()` の代わりにこれを使う。ネットワーク層・エラー処理・View から参照する。
final appLogger = Logger(printer: AppLogPrinter());

/// [PrettyPrinter] の表示を調整したプリンタ。
///
/// debug ログ（API 通信ログなど複数行になるもの）は、行ごとに絵文字を付けると
/// 縦に並んで本文をコピーしづらいため、枠内の 1 行目に 🐛 を 10 個並べる見出しにする。
/// それ以外のレベルは [PrettyPrinter] の既定どおり行頭に絵文字を付ける。
class AppLogPrinter extends LogPrinter {
  static const _debugHeader = '${PrettyPrinter.verticalLine} 🐛🐛🐛🐛🐛🐛🐛🐛🐛🐛';

  final _pretty = _printer(printEmojis: true);
  final _debugPretty = _printer(printEmojis: false);

  static PrettyPrinter _printer({required bool printEmojis}) => PrettyPrinter(
        methodCount: 0,
        errorMethodCount: 5,
        lineLength: 80,
        printEmojis: printEmojis,
      );

  @override
  List<String> log(LogEvent event) {
    if (event.level != Level.debug) return _pretty.log(event);

    // 先頭は枠の上辺。その直後に見出しを差し込む。
    final lines = _debugPretty.log(event);
    return [lines.first, _debugHeader, ...lines.skip(1)];
  }
}
