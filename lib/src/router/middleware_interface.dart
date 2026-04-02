/// Fuex Middleware Interface
library fuex.router.middleware;

import 'package:flutter/widgets.dart';

/// Called before a route is rendered.
///
/// Return `true` to allow navigation, `false` to deny it.
/// Optionally call the `redirect` callback to navigate to another route instead.
abstract class FuexMiddleware {
  const FuexMiddleware();

  /// Override to implement custom route guard logic.
  ///
  /// - [context] — current BuildContext
  /// - [targetPath] — the path the user is trying to navigate to
  /// - [redirect] — call this to redirect the user to a different path
  ///
  /// Returns `true` to proceed, `false` to block.
  Future<bool> onBeforeRoute(
    BuildContext context,
    String targetPath,
    void Function(String redirectPath) redirect,
  );
}

/// A simple auth guard middleware. Override [isAuthenticated] to check auth.
///
/// ```dart
/// class AuthMiddleware extends FuexAuthGuard {
///   @override
///   bool get isAuthenticated => Fuex.find<AuthService>().isLoggedIn;
/// }
/// ```
abstract class FuexAuthGuard extends FuexMiddleware {
  const FuexAuthGuard();

  bool get isAuthenticated;

  String get loginPath => '/login';

  @override
  Future<bool> onBeforeRoute(
    BuildContext context,
    String targetPath,
    void Function(String) redirect,
  ) async {
    if (!isAuthenticated) {
      redirect(loginPath);
      return false;
    }
    return true;
  }
}
