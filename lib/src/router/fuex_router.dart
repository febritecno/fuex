/// Fuex Router — Navigator 2.0 based routing engine
library fuex.router;

import 'package:flutter/material.dart';
import '../di/fuex_di.dart';
import 'route_node.dart';
import 'middleware_interface.dart';

// ─────────────────────────────────────────────
// FuexRouterDelegate
// ─────────────────────────────────────────────

/// The Fuex Navigator 2.0 RouterDelegate.
///
/// Maintained as a singleton through [FuexRouter].
class FuexRouterDelegate extends RouterDelegate<String>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<String> {
  FuexRouterDelegate({
    required this.routes,
    required this.parser,
    this.middleware,
    this.notFoundBuilder,
  });

  final List<FuexRouteEntry> routes;
  final FuexRouteParser parser;
  final FuexMiddleware? middleware;
  final WidgetBuilder? notFoundBuilder;

  @override
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  final List<_FuexPage> _stack = [];
  Object? _extra;

  // Navigation state
  Map<String, String> _currentPathParams = {};
  Map<String, String> _currentQueryParams = {};

  Map<String, String> get currentPathParams => _currentPathParams;
  Map<String, String> get currentQueryParams => _currentQueryParams;
  Object? get currentExtra => _extra;

  @override
  String? get currentConfiguration =>
      _stack.isNotEmpty ? _stack.last.name : '/';

  // ── Navigate ──────────────────────────────

  Future<void> pushPath(String path, {Object? extra}) async {
    _extra = extra;
    final match = parser.parse(path);
    if (match == null) {
      _pushPage(_buildNotFound(path), path);
    } else {
      _currentPathParams = match.pathParams;
      _currentQueryParams = match.queryParams;
      final allowed = await _runMiddleware(path, match.entry);
      if (allowed) {
        match.entry.binding?.dependencies();
        Widget child = Builder(builder: match.entry.builder);
        if (match.entry.layout != null) {
          child = Builder(
            builder: (ctx) => match.entry.layout!(ctx, child),
          );
        }
        _pushPage(child, path);
      }
    }
  }

  void replacePath(String path, {Object? extra}) {
    if (_stack.isNotEmpty) _stack.removeLast();
    pushPath(path, extra: extra);
  }

  void offAllPath(String path, {Object? extra}) {
    _stack.clear();
    pushPath(path, extra: extra);
  }

  void goBack() {
    if (_stack.length > 1) {
      final removed = _stack.removeLast();
      FuexDI.clearActiveRouteScope(removed.routeId);
      notifyListeners();
    }
  }

  // ── Internals ─────────────────────────────

  void _pushPage(Widget child, String name) {
    final routeId = '${name}_${DateTime.now().microsecondsSinceEpoch}';
    _stack.add(_FuexPage(child: child, name: name, routeId: routeId));
    notifyListeners();
  }

  Widget _buildNotFound(String path) {
    return notFoundBuilder != null
        ? Builder(builder: notFoundBuilder!)
        : Scaffold(
            body: Center(
              child: Text(
                '404 — Page "$path" not found.',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          );
  }

  Future<bool> _runMiddleware(String path, FuexRouteEntry entry) async {
    if (!entry.isProtected || middleware == null) return true;
    bool allow = true;
    await middleware!.onBeforeRoute(
      navigatorKey.currentContext!,
      path,
      (redirect) {
        allow = false;
        pushPath(redirect);
      },
    );
    return allow;
  }

  @override
  Widget build(BuildContext context) {
    if (_stack.isEmpty) {
      // Default: push whichever is first defined as '/' or '/home'
      Future.microtask(() => pushPath('/'));
    }
    return Navigator(
      key: navigatorKey,
      pages: _stack.isEmpty
          ? [
              const MaterialPage(
                child: Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                ),
              )
            ]
          : List.unmodifiable(_stack),
      onPopPage: (route, result) {
        if (!route.didPop(result)) return false;
        if (_stack.isNotEmpty) {
          final removed = _stack.removeLast();
          FuexDI.clearActiveRouteScope(removed.routeId);
          notifyListeners();
        }
        return true;
      },
    );
  }

  @override
  Future<void> setNewRoutePath(String configuration) async {
    await pushPath(configuration);
  }
}

// ─────────────────────────────────────────────
// FuexRouteInformationParser
// ─────────────────────────────────────────────

class FuexRouteInformationParser extends RouteInformationParser<String> {
  const FuexRouteInformationParser();

  @override
  Future<String> parseRouteInformation(
      RouteInformation routeInformation) async {
    return routeInformation.uri.toString();
  }

  @override
  RouteInformation? restoreRouteInformation(String configuration) {
    return RouteInformation(uri: Uri.parse(configuration));
  }
}

// ─────────────────────────────────────────────
// _FuexPage — MaterialPage wrapper
// ─────────────────────────────────────────────

class _FuexPage extends MaterialPage<void> {
  final String routeId;
  _FuexPage({required Widget child, required String name, required this.routeId})
      : super(child: child, name: name, key: ValueKey(routeId));
}

// ─────────────────────────────────────────────
// FuexRouter — central singleton
// ─────────────────────────────────────────────

/// Central Fuex router. Holds the [FuexRouterDelegate] singleton.
class FuexRouter {
  FuexRouter._();

  static FuexRouterDelegate? _delegate;

  static void init({
    required List<FuexRouteEntry> routes,
    FuexMiddleware? middleware,
    WidgetBuilder? notFoundBuilder,
  }) {
    final parser = FuexRouteParser(routes);
    _delegate = FuexRouterDelegate(
      routes: routes,
      parser: parser,
      middleware: middleware,
      notFoundBuilder: notFoundBuilder,
    );
  }

  static FuexRouterDelegate get delegate {
    assert(
      _delegate != null,
      'FuexRouter is not initialized. Call FuexRouter.init() inside FuexApp.',
    );
    return _delegate!;
  }

  /// Returns the internal unique ID of the currently active route page
  static String? get activeRouteId {
    try {
      if (_delegate != null && _delegate!._stack.isNotEmpty) {
        return _delegate!._stack.last.routeId;
      }
    } catch (_) {}
    return null;
  }
}
