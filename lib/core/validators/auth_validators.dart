import 'package:flutter/material.dart';

class AuthValidators {
  static const AuthValidators instance = AuthValidators._();

  const AuthValidators._();

  String? username(String? value) {
    if (value == null || value.isEmpty) return 'ユーザー名を入力してください';
    return null;
  }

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

  String? firstName(String? value) {
    if (value == null || value.isEmpty) return '名を入力してください';
    return null;
  }

  String? lastName(String? value) {
    if (value == null || value.isEmpty) return '姓を入力してください';
    return null;
  }

  String? age(String? value) {
    if (value == null || value.isEmpty) return '年齢を入力してください';
    final parsed = int.tryParse(value);
    if (parsed == null) return '数値で入力してください';
    if (parsed < 0 || parsed > 150) return '有効な年齢を入力してください';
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
