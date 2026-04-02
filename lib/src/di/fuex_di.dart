/// Fuex Dependency Injection Container
///
/// Context-less DI powered by the [FuexStore] global registry.
/// Supports an optional tag for multiple instances of the same type.
library fuex.di;

import '../core/fuex_store.dart';
import '../router/fuex_router.dart';

/// Internal disposable interface. Implement this to receive dispose callbacks
/// when the active route pops and route-scoped registrations are cleared.
abstract class FuexDisposable {
  void onDispose();
}

/// The Fuex DI container.
///
/// ```dart
/// // Register
/// Fuex.put<AuthService>(AuthService());
///
/// // Retrieve
/// final auth = Fuex.find<AuthService>();
///
/// // Scoped (tagged)
/// Fuex.put<UserModel>(data, tag: 'draft');
/// final draft = Fuex.find<UserModel>(tag: 'draft');
///
/// // Delete
/// Fuex.delete<AuthService>();
/// ```
class FuexDI {
  FuexDI._();

  static final FuexDI instance = FuexDI._();

  static String _key<T>(String? tag) =>
      tag != null ? '${T.toString()}@$tag' : T.toString();

  /// Register an instance, optionally with a [tag].
  /// If [permanent] is false (default), it will be auto-deleted when the active route pops.
  void put<T>(T value, {String? tag, bool permanent = false}) {
    final key = _key<T>(tag);
    FuexStore.instance.set<T>(key, value);
    if (!permanent) {
      final routeId = FuexRouter.activeRouteId;
      if (routeId != null) {
        FuexStore.instance.tagRouteDependency(routeId, key);
      }
    }
  }

  /// Find a registered instance. Throws [FuexNotFoundException] if absent.
  T find<T>({String? tag}) {
    final value = FuexStore.instance.get<T>(_key<T>(tag));
    if (value == null) {
      throw FuexNotFoundException(
        'No instance of ${T.toString()} found'
        '${tag != null ? ' with tag "$tag"' : ''}. '
        'Did you forget to call Fuex.put<${T.toString()}>(...)?',
      );
    }
    return value;
  }

  /// Find or return null if absent.
  T? tryFind<T>({String? tag}) {
    return FuexStore.instance.get<T>(_key<T>(tag));
  }

  /// Returns true if the type is registered.
  bool isRegistered<T>({String? tag}) =>
      FuexStore.instance.has(_key<T>(tag));

  /// Delete a specific registration. Disposes instances that implement [FuexDisposable].
  void delete<T>({String? tag}) {
    final key = _key<T>(tag);
    final value = FuexStore.instance.get<dynamic>(key);
    if (value is FuexDisposable) {
      value.onDispose();
    }
    FuexStore.instance.delete(key);
  }

  /// Delete ALL registrations whose key starts with a route scope prefix.
  void deleteScope(String scopePrefix) {
    final keys = FuexStore.instance.keysWithPrefix(scopePrefix);
    for (final k in keys) {
      _disposeAndDelete(k);
    }
  }

  /// Delete ALL registrations entirely. Executing dispose protocols if implemented.
  void clearAll() {
    final keys = FuexStore.instance.keysWithPrefix('');
    for (final k in keys) {
      _disposeAndDelete(k);
    }
  }

  /// Called automatically by FuexRouter when a route pops
  static void clearActiveRouteScope(String routeId) {
    final keys = FuexStore.instance.takeRouteScope(routeId);
    if (keys != null) {
      for (final k in keys) {
        instance._disposeAndDelete(k);
      }
    }
  }

  void _disposeAndDelete(String key) {
    final value = FuexStore.instance.get<dynamic>(key);
    if (value is FuexDisposable) {
      value.onDispose();
    }
    FuexStore.instance.delete(key);
  }
}

class FuexNotFoundException implements Exception {
  final String message;
  const FuexNotFoundException(this.message);

  @override
  String toString() => 'FuexNotFoundException: $message';
}
