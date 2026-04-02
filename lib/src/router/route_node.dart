/// Fuex Route Definitions
library fuex.router.route_node;

import 'package:flutter/widgets.dart';
import '../di/fuex_binding.dart';

// ─────────────────────────────────────────────
// FuexRouteEntry — one route definition
// ─────────────────────────────────────────────

/// A single route entry in the Fuex route table.
class FuexRouteEntry {
  const FuexRouteEntry({
    required this.path,
    required this.builder,
    this.layout,
    this.isProtected = false,
    this.middlewareKey,
    this.binding,
  });

  /// The URL pattern, e.g. `/users/:id` or `/products`.
  final String path;

  /// Widget builder for this route.
  final WidgetBuilder builder;

  /// Optional persistent layout wrapper.
  final Widget Function(BuildContext context, Widget child)? layout;

  /// Whether this route requires authentication.
  final bool isProtected;

  /// Optional middleware identifier string.
  final String? middlewareKey;

  /// Optional route dependency binding.
  final FuexBinding? binding;
}

// ─────────────────────────────────────────────
// FuexRouteMatch — result of URL parsing
// ─────────────────────────────────────────────

/// Result of matching a URL against the route table.
class FuexRouteMatch {
  const FuexRouteMatch({
    required this.entry,
    required this.pathParams,
    required this.queryParams,
  });

  final FuexRouteEntry entry;

  /// Extracted path parameters, e.g. `{id: '123'}`.
  final Map<String, String> pathParams;

  /// Extracted query parameters, e.g. `{sort: 'asc'}`.
  final Map<String, String> queryParams;
}

// ─────────────────────────────────────────────
// FuexRouteParser
// ─────────────────────────────────────────────

/// Parses a URL into a [FuexRouteMatch] from the route table.
class FuexRouteParser {
  const FuexRouteParser(this.routes);

  final List<FuexRouteEntry> routes;

  /// Match [url] against the route table. Returns null if no match.
  FuexRouteMatch? parse(String url) {
    final uri = Uri.parse(url);
    final path = uri.path;
    final query = uri.queryParameters;

    FuexRouteMatch? catchAll;

    for (final entry in routes) {
      // Catch-all route: [...segment]
      if (entry.path.contains('[...') || entry.path == '/*') {
        final params = _extractParams(entry.path, path);
        catchAll = FuexRouteMatch(
          entry: entry,
          pathParams: params,
          queryParams: query,
        );
        continue;
      }

      final params = _matchPath(entry.path, path);
      if (params != null) {
        return FuexRouteMatch(
          entry: entry,
          pathParams: params,
          queryParams: query,
        );
      }
    }

    return catchAll;
  }

  /// Returns path param map if [pattern] matches [path], else null.
  Map<String, String>? _matchPath(String pattern, String path) {
    final patternSegments = _segments(pattern);
    final pathSegments = _segments(path);

    if (patternSegments.length != pathSegments.length) return null;

    final params = <String, String>{};
    for (int i = 0; i < patternSegments.length; i++) {
      final p = patternSegments[i];
      final v = pathSegments[i];
      if (p.startsWith(':')) {
        params[p.substring(1)] = v;
      } else if (p != v) {
        return null;
      }
    }
    return params;
  }

  /// Extract remaining path as a param for catch-all routes.
  Map<String, String> _extractParams(String pattern, String path) {
    final match = RegExp(r'\[\.\.\.(\w+)\]').firstMatch(pattern);
    if (match != null) {
      return {match.group(1)!: path};
    }
    return {'slug': path};
  }

  List<String> _segments(String path) =>
      path.split('/').where((s) => s.isNotEmpty).toList();
}
