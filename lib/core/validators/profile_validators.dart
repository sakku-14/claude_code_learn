class ProfileValidators {
  static const ProfileValidators instance = ProfileValidators._();

  const ProfileValidators._();

  /// 名前の最大文字数（前後の空白を除去したあとの文字数）。
  static const nameMaxLength = 50;

  /// サーバーと同じく前後の空白を除去したうえで 1〜50 文字かを検証する。
  String? name(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return '名前を入力してください';
    if (trimmed.length > nameMaxLength) {
      return '$nameMaxLength文字以内で入力してください';
    }
    return null;
  }
}

const profileValidators = ProfileValidators.instance;
