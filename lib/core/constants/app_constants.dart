class AppConstants {
  const AppConstants._();

  static const splashDuration = Duration(seconds: 2);

  /// API のベース URL。
  /// `flutter run --dart-define-from-file=config/dev.json` で上書きする。
  /// 未指定時は PC 上での実行（macOS / Web / iOS シミュレータ）向けフォールバック。
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000',
  );

  /// 全リクエストに必須の API バージョンヘッダ値。
  static const apiVersion = '1';
}
