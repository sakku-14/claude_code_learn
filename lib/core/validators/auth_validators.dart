import 'package:flutter/material.dart';

class AuthValidators {
  static const AuthValidators instance = AuthValidators._();

  const AuthValidators._();

  String? email(String? value) {
    if (value == null || value.isEmpty) return 'メールアドレスを入力してください';
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value)) return 'メール形式が正しくありません';
    return null;
  }

  String? password(String? value) {
    if (value == null || value.isEmpty) return 'パスワードを入力してください';
    if (value.length < 8) return 'パスワードは8文字以上で入力してください';
    return null;
  }

  String? name(String? value) {
    if (value == null || value.isEmpty) return '表示名を入力してください';
    return null;
  }

  String? Function(String?) confirmPassword(
    TextEditingController passwordController,
  ) {
    return (String? value) {
      if (value == null || value.isEmpty) return 'パスワード（確認）を入力してください';
      if (value.length < 8) return 'パスワードは8文字以上で入力してください';
      if (value != passwordController.text) return 'パスワードが一致しません';
      return null;
    };
  }
}

const authValidators = AuthValidators.instance;
