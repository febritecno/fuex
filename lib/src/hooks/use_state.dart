/// Fuex useState hook
///
/// Granular reactive state without StatefulWidget.
library fuex.hooks.use_state;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import '../core/rx.dart';

// ─────────────────────────────────────────────
// FuexState — the returned handle
// ─────────────────────────────────────────────

/// The result of calling [useState]. Provides [value] and [setValue].
class FuexState<T> {
  FuexState._(this._rx);

  final Rx<T> _rx;

  /// Current value.
  T get value => _rx.value;

  /// Update the state and trigger a rebuild.
  set value(T newValue) => _rx.value = newValue;

  /// Update using a function.
  void update(T Function(T current) updater) => _rx.update(updater);

  /// Expose the underlying [ValueListenable] for [ValueListenableBuilder].
  ValueListenable<T> get listenable => _rx;
}

// ─────────────────────────────────────────────
// FuexStateWidget — internal StatefulWidget
// ─────────────────────────────────────────────

typedef FuexStateBuilder<T> = Widget Function(
  BuildContext context,
  FuexState<T> state,
);

/// A widget that provides granular reactive state via [useState].
///
/// Only the subtree returned by [builder] is rebuilt when [state] changes.
///
/// ```dart
/// useState<int>(
///   initial: 0,
///   builder: (context, count) => Column(
///     children: [
///       Text('${count.value}'),
///       ElevatedButton(
///         onPressed: () => count.value++,
///         child: const Text('Increment'),
///       ),
///     ],
///   ),
/// )
/// ```
class useState<T> extends StatefulWidget {
  const useState({
    super.key,
    required this.initial,
    required this.builder,
  });

  final T initial;
  final FuexStateBuilder<T> builder;

  @override
  State<useState<T>> createState() => _UseStateWidgetState<T>();
}

class _UseStateWidgetState<T> extends State<useState<T>> {
  late final FuexState<T> _state;

  @override
  void initState() {
    super.initState();
    _state = FuexState<T>._(Rx<T>(widget.initial));
    _state._rx.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    _state._rx.removeListener(_onChanged);
    _state._rx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _state);
  }
}
