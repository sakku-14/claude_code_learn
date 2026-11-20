import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';

import 'package:claude_code_learn/core/logging/app_logger.dart';

void main() {
  final printer = AppLogPrinter();

  List<String> render(Level level, String message) =>
      printer.log(LogEvent(level, message));

  group('AppLogPrinter', () {
    test('debug ログは、枠内の 1 行目に 🐛 を 10 個並べ、本文の各行には絵文字を付けない', () {
      final lines = render(Level.debug, '→ POST /auth/login\nheaders:\n  Api-Version: 1');

      final content = lines.where((l) => l.startsWith('│')).toList();
      expect(content.first, '│ ${'🐛' * 10}');
      expect(content.skip(1), [
        '│ → POST /auth/login',
        '│ headers:',
        '│   Api-Version: 1',
      ]);
    });

    test('debug 以外のレベルは従来どおり行頭に絵文字を付ける', () {
      final lines = render(Level.warning, 'Login failed');

      expect(lines.where((l) => l.contains('Login failed')).single, contains('⚠️ Login failed'));
      expect(lines.join('\n'), isNot(contains('⚠️' * 10)));
    });
  });
}
