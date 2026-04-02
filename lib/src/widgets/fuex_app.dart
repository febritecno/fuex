/// FuexApp — root widget
library fuex.widgets.fuex_app;

import 'package:flutter/material.dart';
import '../router/fuex_router.dart';
import '../router/route_node.dart';
import '../router/middleware_interface.dart';
import 'fuex_responsive.dart';

/// The root widget that powers a Fuex application.
///
/// Replaces [MaterialApp] and wires up routing and DI automatically.
///
/// ```dart
/// void main() {
///   runApp(
///     FuexApp(
///       routes: [
///         FuexRouteEntry(path: '/', builder: (ctx) => const HomePage()),
///         FuexRouteEntry(
///           path: '/dashboard',
///           builder: (ctx) => const DashboardPage(),
///           isProtected: true,
///         ),
///         FuexRouteEntry(path: '/login', builder: (ctx) => const LoginPage()),
///       ],
///       middleware: AuthMiddleware(),
///       theme: ThemeData.dark(),
///     ),
///   );
/// }
/// ```
class FuexApp extends StatefulWidget {
  const FuexApp({
    super.key,
    required this.routes,
    this.middleware,
    this.notFoundBuilder,
    this.theme,
    this.darkTheme,
    this.themeMode = ThemeMode.system,
    this.initialPath = '/',
    this.title = 'Fuex App',
    this.debugShowCheckedModeBanner = false,
  });

  final List<FuexRouteEntry> routes;
  final FuexMiddleware? middleware;
  final WidgetBuilder? notFoundBuilder;
  final ThemeData? theme;
  final ThemeData? darkTheme;
  final ThemeMode themeMode;
  final String initialPath;
  final String title;
  final bool debugShowCheckedModeBanner;

  @override
  State<FuexApp> createState() => _FuexAppState();
}

class _FuexAppState extends State<FuexApp> {
  late final FuexRouterDelegate _routerDelegate;
  static const _routeInfoParser = FuexRouteInformationParser();

  @override
  void initState() {
    super.initState();
    FuexRouter.init(
      routes: widget.routes,
      middleware: widget.middleware,
      notFoundBuilder: widget.notFoundBuilder,
    );
    _routerDelegate = FuexRouter.delegate;
    // Navigate to initial path
    Future.microtask(() => _routerDelegate.pushPath(widget.initialPath));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: widget.title,
      theme: widget.theme,
      darkTheme: widget.darkTheme,
      themeMode: widget.themeMode,
      debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
      routerDelegate: _routerDelegate,
      routeInformationParser: _routeInfoParser,
      builder: (context, child) {
        FuexResponsive.init(context);
        return child ?? const SizedBox.shrink();
      },
    );
  }
}
