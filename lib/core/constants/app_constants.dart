class AppConstants {
  const AppConstants._();

  static const splashDuration = Duration(seconds: 2);

  /// API のベース URL。
  /// 注意: Android エミュレータからは `http://10.0.2.2:3000` を使用すること
  /// （iOS シミュレータ / macOS / Web は `localhost` で到達可能）。
  static const apiBaseUrl = 'http://localhost:3000';

  /// 全リクエストに必須の API バージョンヘッダ値。
  static const apiVersion = '1';
}
