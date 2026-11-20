import 'package:flutter_test/flutter_test.dart';

import 'package:claude_code_learn/core/validators/profile_validators.dart';

void main() {
  group('profileValidators.name', () {
    test('空・空白のみはエラー', () {
      expect(profileValidators.name(null), '名前を入力してください');
      expect(profileValidators.name(''), '名前を入力してください');
      expect(profileValidators.name('  　 '), '名前を入力してください');
    });

    test('前後の空白を除去して 1〜50 文字なら OK', () {
      expect(profileValidators.name('a'), isNull);
      expect(profileValidators.name('  ${'あ' * 50}  '), isNull);
    });

    test('前後の空白を除去して 51 文字以上はエラー', () {
      expect(profileValidators.name('あ' * 51), '50文字以内で入力してください');
    });
  });
}
