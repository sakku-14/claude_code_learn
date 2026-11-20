import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:claude_code_learn/controllers/auth_controller.dart';
import 'package:claude_code_learn/models/user.dart';

import 'package:claude_code_learn/views/auth/login_screen.dart';
import 'package:claude_code_learn/views/auth/signup_screen.dart';
import 'package:claude_code_learn/views/splash/splash_screen.dart';
import 'package:claude_code_learn/views/main/main_shell.dart';
import 'package:claude_code_learn/views/tab1/tab1_screen.dart';
import 'package:claude_code_learn/views/tab2/tab2_screen.dart';
import 'package:claude_code_learn/views/tab3/tab3_screen.dart';
import 'package:claude_code_learn/views/tab4/tab4_screen.dart';
import 'package:claude_code_learn/views/post/post_screen.dart';
import 'package:claude_code_learn/views/profile/profile_edit_screen.dart';
import 'package:claude_code_learn/views/profile/profile_screen.dart';

part 'app_router.g.dart';

@TypedGoRoute<SplashRoute>(path: '/splash')
@immutable
class SplashRoute extends GoRouteData with $SplashRoute {
  const SplashRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const SplashScreen();
}

@TypedStatefulShellRoute<MainShellRoute>(
  branches: [
    TypedStatefulShellBranch<Tab1Branch>(
      routes: [TypedGoRoute<Tab1Route>(path: '/tab1')],
    ),
    TypedStatefulShellBranch<Tab2Branch>(
      routes: [TypedGoRoute<Tab2Route>(path: '/tab2')],
    ),
    TypedStatefulShellBranch<Tab3Branch>(
      routes: [TypedGoRoute<Tab3Route>(path: '/tab3')],
    ),
    TypedStatefulShellBranch<Tab4Branch>(
      routes: [TypedGoRoute<Tab4Route>(path: '/tab4')],
    ),
  ],
)
@immutable
class MainShellRoute extends StatefulShellRouteData {
  const MainShellRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) => MainShellView(navigationShell: navigationShell);
}

class Tab1Branch extends StatefulShellBranchData {
  const Tab1Branch();
}

class Tab2Branch extends StatefulShellBranchData {
  const Tab2Branch();
}

class Tab3Branch extends StatefulShellBranchData {
  const Tab3Branch();
}

class Tab4Branch extends StatefulShellBranchData {
  const Tab4Branch();
}

@immutable
class Tab1Route extends GoRouteData with $Tab1Route {
  const Tab1Route();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Tab1Screen();
}

@immutable
class Tab2Route extends GoRouteData with $Tab2Route {
  const Tab2Route();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Tab2Screen();
}

@immutable
class Tab3Route extends GoRouteData with $Tab3Route {
  const Tab3Route();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Tab3Screen();
}

@immutable
class Tab4Route extends GoRouteData with $Tab4Route {
  const Tab4Route();

  @override
  Widget build(BuildContext context, GoRouterState state) => const Tab4Screen();
}

@TypedGoRoute<LoginRoute>(path: '/login')
@immutable
class LoginRoute extends GoRouteData with $LoginRoute {
  const LoginRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const LoginScreen();
}

@TypedGoRoute<SignUpRoute>(path: '/signup')
@immutable
class SignUpRoute extends GoRouteData with $SignUpRoute {
  const SignUpRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SignUpScreen();
}

@TypedGoRoute<PostRoute>(path: '/posts/:id')
@immutable
class PostRoute extends GoRouteData with $PostRoute {
  const PostRoute({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, GoRouterState state) => PostScreen(id: id);
}

@TypedGoRoute<ProfileRoute>(
  path: '/profile',
  routes: [TypedGoRoute<ProfileEditRoute>(path: 'edit')],
)
@immutable
class ProfileRoute extends GoRouteData with $ProfileRoute {
  const ProfileRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProfileScreen();
}

@immutable
class ProfileEditRoute extends GoRouteData with $ProfileEditRoute {
  const ProfileEditRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProfileEditScreen();
}

/// 未ログインでも表示できるルート。スプラッシュは自身で遷移先を決めるため対象外にする。
const _publicLocations = {'/splash', '/login', '/signup'};

/// 未ログインが確定している（`AsyncData(null)`）かどうか。
/// [authRedirect] の判定はこの値だけで決まる。
bool isLoggedOut(AsyncValue<User?> auth) =>
    auth is AsyncData<User?> && auth.value == null;

/// 認証状態に応じたリダイレクト先を返す。リダイレクト不要なら null。
///
/// 未ログイン（`AsyncData(null)`）で認証必須ルートにいれば `/login` へ戻す。
/// ローディング中・エラー中は判定しない（各画面の処理に任せる）。
String? authRedirect(String location, AsyncValue<User?> auth) {
  if (isLoggedOut(auth) && !_publicLocations.contains(location)) {
    return const LoginRoute().location;
  }
  return null;
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  // redirect の判定（未ログインかどうか）が変わったときだけ GoRouter を refresh する。
  // ユーザー情報の更新（名前変更など）でも refresh すると、push した画面の pop と
  // refresh が競合し、pop が打ち消されて画面が戻らなくなるため。
  final loggedOut = ValueNotifier<bool>(false);
  ref.listen<AsyncValue<User?>>(
    authControllerProvider,
    (_, next) => loggedOut.value = isLoggedOut(next),
    fireImmediately: true,
  );
  ref.onDispose(loggedOut.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: loggedOut,
    redirect: (context, state) => authRedirect(
      state.matchedLocation,
      ref.read(authControllerProvider),
    ),
    routes: [
      $splashRoute,
      $loginRoute,
      $signUpRoute,
      $mainShellRoute,
      $postRoute,
      $profileRoute,
    ],
  );
}
