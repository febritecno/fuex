/// Fuex context-less navigation API
///
/// Provides [Fuex.push], [Fuex.replace], [Fuex.offAll], [Fuex.pop],
/// [Fuex.params], [Fuex.queryParams], [Fuex.extra].
library fuex.navigation;

import '../router/fuex_router.dart';
import '../di/fuex_di.dart';

// ─────────────────────────────────────────────
// Fuex — public static API facade
// ─────────────────────────────────────────────

/// The main Fuex API surface.
///
/// All navigation, DI, and state operations are available via static methods.
///
/// ```dart
/// // Navigation
/// Fuex.push('/detail', extra: product);
/// Fuex.replace('/home');
/// Fuex.offAll('/login');
/// Fuex.pop();
///
/// // Path / query parameters
/// final id = Fuex.params['id'];
/// final sort = Fuex.queryParams['sort'];
///
/// // Extra object
/// final product = Fuex.extra as Product;
///
/// // Dependency Injection
/// Fuex.put<AuthService>(AuthService());
/// final auth = Fuex.find<AuthService>();
/// ```
class Fuex {
  Fuex._();

  // ── Navigation ────────────────────────────

  /// Push a new route onto the stack.
  static Future<void> push(String path, {Object? extra}) async {
    await FuexRouter.delegate.pushPath(path, extra: extra);
  }

  /// Replace the current route.
  static Future<void> replace(String path, {Object? extra}) async {
    FuexRouter.delegate.replacePath(path, extra: extra);
  }

  /// Clear the entire back-stack and navigate to [path].
  static Future<void> offAll(String path, {Object? extra}) async {
    FuexRouter.delegate.offAllPath(path, extra: extra);
  }

  /// Pop the current route.
  static void pop() {
    FuexRouter.delegate.goBack();
  }

  // ── Route parameters ──────────────────────

  /// Current path parameters (e.g. `{id: '123'}` for `/users/:id`).
  static Map<String, String> get params =>
      FuexRouter.delegate.currentPathParams;

  /// Current query parameters (e.g. `{sort: 'asc'}` for `?sort=asc`).
  static Map<String, String> get queryParams =>
      FuexRouter.delegate.currentQueryParams;

  /// Extra object passed via [push] or [replace].
  static Object? get extra => FuexRouter.delegate.currentExtra;

  // ── Dependency Injection ─────────────────

  /// Register a dependency.
  static void put<T>(T value, {String? tag}) =>
      FuexDI.instance.put<T>(value, tag: tag);

  /// Retrieve a registered dependency.
  static T find<T>({String? tag}) => FuexDI.instance.find<T>(tag: tag);

  /// Try to retrieve — returns null if not found.
  static T? tryFind<T>({String? tag}) => FuexDI.instance.tryFind<T>(tag: tag);

  /// Check if a type is registered.
  static bool isRegistered<T>({String? tag}) =>
      FuexDI.instance.isRegistered<T>(tag: tag);

  /// Remove a dependency registration.
  static void delete<T>({String? tag}) =>
      FuexDI.instance.delete<T>(tag: tag);

  /// Manually dispose and clear ALL dependencies from memory.
  static void clearAll() => FuexDI.instance.clearAll();
}
