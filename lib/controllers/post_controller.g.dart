// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(PostController)
final postControllerProvider = PostControllerFamily._();

final class PostControllerProvider
    extends $AsyncNotifierProvider<PostController, Post> {
  PostControllerProvider._({
    required PostControllerFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'postControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$postControllerHash();

  @override
  String toString() {
    return r'postControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PostController create() => PostController();

  @override
  bool operator ==(Object other) {
    return other is PostControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$postControllerHash() => r'4319785872586f0d41fd5e7d876af965cc84686d';

final class PostControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          PostController,
          AsyncValue<Post>,
          Post,
          FutureOr<Post>,
          int
        > {
  PostControllerFamily._()
    : super(
        retry: null,
        name: r'postControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PostControllerProvider call(int id) =>
      PostControllerProvider._(argument: id, from: this);

  @override
  String toString() => r'postControllerProvider';
}

abstract class _$PostController extends $AsyncNotifier<Post> {
  late final _$args = ref.$arg as int;
  int get id => _$args;

  FutureOr<Post> build(int id);
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Post>, Post>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Post>, Post>,
              AsyncValue<Post>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, () => build(_$args));
  }
}
