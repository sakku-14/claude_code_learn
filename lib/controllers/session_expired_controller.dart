import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_expired_controller.g.dart';

/// セッション切れで強制的に未ログインへ戻されたことを、ログイン画面に 1 回だけ伝える通知。
///
/// 自分でのログアウト・退会や、起動時のセッション復元失敗では立てない。
@Riverpod(keepAlive: true)
class SessionExpiredController extends _$SessionExpiredController {
  @override
  bool build() => false;

  void notify() => state = true;

  /// 通知が立っていれば true を返して下ろす。
  bool consume() {
    final notified = state;
    state = false;
    return notified;
  }
}
