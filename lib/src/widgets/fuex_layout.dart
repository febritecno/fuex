/// FuexLayout — persistent layout wrapper (Sidebar / BottomNav stays alive during navigation)
library fuex.widgets.fuex_layout;

import 'package:flutter/material.dart';

import '../router/route_node.dart';

/// A persistent layout widget that wraps a page with a shell UI
/// (e.g. BottomNavigationBar, Drawer, Sidebar) that persists across route changes.
///
/// Pass [FuexLayout.wrap] as the `layout` argument of a [FuexRouteEntry].
///
/// ```dart
/// FuexRouteEntry(
///   path: '/dashboard',
///   builder: (ctx) => const DashboardPage(),
///   layout: FuexLayout.wrap(
///     bottomNavigationBar: MyBottomNav(),
///   ),
/// )
/// ```
class FuexLayout extends StatelessWidget {
  const FuexLayout({
    super.key,
    required this.child,
    this.appBar,
    this.bottomNavigationBar,
    this.drawer,
    this.endDrawer,
    this.floatingActionButton,
    this.backgroundColor,
  });

  final Widget child;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final Widget? endDrawer;
  final Widget? floatingActionButton;
  final Color? backgroundColor;

  /// Convenience factory — returns a layout builder function for use
  /// in [FuexRouteEntry.layout].
  static Widget Function(BuildContext, Widget) wrap({
    PreferredSizeWidget? appBar,
    Widget? bottomNavigationBar,
    Widget? drawer,
    Widget? endDrawer,
    Widget? floatingActionButton,
    Color? backgroundColor,
  }) {
    return (context, child) => FuexLayout(
          appBar: appBar,
          bottomNavigationBar: bottomNavigationBar,
          drawer: drawer,
          endDrawer: endDrawer,
          floatingActionButton: floatingActionButton,
          backgroundColor: backgroundColor,
          child: child,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      drawer: drawer,
      endDrawer: endDrawer,
      floatingActionButton: floatingActionButton,
      backgroundColor: backgroundColor,
      body: child,
    );
  }
}
