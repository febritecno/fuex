/// Fuex Global In-Memory Store
///
/// Central key-value store shared by the DI container and route scope manager.
library fuex.core.store;

/// Internal singleton store backing both DI and state scopes.
class FuexStore {
  FuexStore._();

  static final FuexStore instance = FuexStore._();

  final _data = <String, dynamic>{};
  final _routeDependencies = <String, Set<String>>{};

  void tagRouteDependency(String routeId, String key) {
    _routeDependencies.putIfAbsent(routeId, () => {}).add(key);
  }

  void clearRouteScope(String routeId) {
    _routeDependencies.remove(routeId);
  }

  Set<String>? takeRouteScope(String routeId) {
    return _routeDependencies.remove(routeId);
  }

  void set<T>(String key, T value) {
    _data[key] = value;
  }

  T? get<T>(String key) {
    final v = _data[key];
    if (v is T) return v;
    return null;
  }

  bool has(String key) => _data.containsKey(key);

  void delete(String key) => _data.remove(key);

  void clear() => _data.clear();

  /// Returns all keys that start with [prefix].
  List<String> keysWithPrefix(String prefix) =>
      _data.keys.where((k) => k.startsWith(prefix)).toList();

  int get size => _data.length;
}
