// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_expired_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// セッション切れで強制的に未ログインへ戻されたことを、ログイン画面に 1 回だけ伝える通知。
///
/// 自分でのログアウト・退会や、起動時のセッション復元失敗では立てない。

@ProviderFor(SessionExpiredController)
final sessionExpiredControllerProvider = SessionExpiredControllerProvider._();

/// セッション切れで強制的に未ログインへ戻されたことを、ログイン画面に 1 回だけ伝える通知。
///
/// 自分でのログアウト・退会や、起動時のセッション復元失敗では立てない。
final class SessionExpiredControllerProvider
    extends $NotifierProvider<SessionExpiredController, bool> {
  /// セッション切れで強制的に未ログインへ戻されたことを、ログイン画面に 1 回だけ伝える通知。
  ///
  /// 自分でのログアウト・退会や、起動時のセッション復元失敗では立てない。
  SessionExpiredControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionExpiredControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionExpiredControllerHash();

  @$internal
  @override
  SessionExpiredController create() => SessionExpiredController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$sessionExpiredControllerHash() =>
    r'ea6acf09aeb158606d18bc466b0aa160c382e2dc';

/// セッション切れで強制的に未ログインへ戻されたことを、ログイン画面に 1 回だけ伝える通知。
///
/// 自分でのログアウト・退会や、起動時のセッション復元失敗では立てない。

abstract class _$SessionExpiredController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
