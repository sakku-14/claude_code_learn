// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_edit_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// プロフィール編集画面の保存処理の状態（送信中 / 成功 / 失敗）を持つ。
/// ユーザー情報そのものは [AuthController] が持ち、保存成功時に更新する。

@ProviderFor(ProfileEditController)
final profileEditControllerProvider = ProfileEditControllerProvider._();

/// プロフィール編集画面の保存処理の状態（送信中 / 成功 / 失敗）を持つ。
/// ユーザー情報そのものは [AuthController] が持ち、保存成功時に更新する。
final class ProfileEditControllerProvider
    extends $AsyncNotifierProvider<ProfileEditController, void> {
  /// プロフィール編集画面の保存処理の状態（送信中 / 成功 / 失敗）を持つ。
  /// ユーザー情報そのものは [AuthController] が持ち、保存成功時に更新する。
  ProfileEditControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileEditControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileEditControllerHash();

  @$internal
  @override
  ProfileEditController create() => ProfileEditController();
}

String _$profileEditControllerHash() =>
    r'f35752aba83c4ce1acdf42cdb3abc1b43b91c60e';

/// プロフィール編集画面の保存処理の状態（送信中 / 成功 / 失敗）を持つ。
/// ユーザー情報そのものは [AuthController] が持ち、保存成功時に更新する。

abstract class _$ProfileEditController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
