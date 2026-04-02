library fuex.di.fuex_binding;

/// Base classes for auto-loading Route dependencies.
/// Equivalent to GetX's Bindings.
abstract class FuexBinding {
  /// Defines dependencies to be injected when the route loads
  void dependencies();
}
