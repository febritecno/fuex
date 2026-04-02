/// FuexBuilder — reactive widget that subscribes to Rx values
library fuex.widgets.fuex_builder;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import '../core/rx.dart';

/// A widget that rebuilds granularly when [rx] changes.
///
/// Only this widget is rebuilt (not the full parent tree) on state change.
///
/// ```dart
/// final counter = Rx<int>(0);
///
/// FuexBuilder<int>(
///   rx: counter,
///   builder: (context, value) => Text('$value'),
/// )
/// ```
class FuexBuilder<T> extends StatelessWidget {
  const FuexBuilder({
    super.key,
    required this.rx,
    required this.builder,
  });

  final Rx<T> rx;
  final Widget Function(BuildContext context, T value) builder;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<T>(
      valueListenable: rx,
      builder: (context, value, _) => builder(context, value),
    );
  }
}

/// A widget that subscribes to multiple [ValueListenable]s and rebuilds when any changes.
///
/// ```dart
/// FuexMultiBuilder(
///   listenables: [name, age, email],
///   builder: (context) => Text('${name.value} (${age.value})'),
/// )
/// ```
class FuexMultiBuilder extends StatefulWidget {
  const FuexMultiBuilder({
    super.key,
    required this.listenables,
    required this.builder,
  });

  final List<ValueListenable<dynamic>> listenables;
  final Widget Function(BuildContext context) builder;

  @override
  State<FuexMultiBuilder> createState() => _FuexMultiBuilderState();
}

class _FuexMultiBuilderState extends State<FuexMultiBuilder> {
  @override
  void initState() {
    super.initState();
    for (final l in widget.listenables) {
      l.addListener(_onChanged);
    }
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    for (final l in widget.listenables) {
      l.removeListener(_onChanged);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
