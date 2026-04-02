/// Fuex useMutation hook
///
/// Async mutation state for POST/PUT/DELETE operations.
library fuex.hooks.use_mutation;

import 'package:flutter/widgets.dart';
import '../models/query_state.dart';

// ─────────────────────────────────────────────
// MutationController<TData, TVariables>
// ─────────────────────────────────────────────

typedef MutationFn<TData, TVariables> = Future<TData> Function(
    TVariables variables);

/// Controller returned by [useMutation]. Call [mutate] to trigger.
class MutationController<TData, TVariables> extends ChangeNotifier {
  MutationController._(this._fn) : state = MutationState.idle();

  final MutationFn<TData, TVariables> _fn;

  MutationState<TData> state;

  bool get isLoading => state.isLoading;
  bool get isSuccess => state.isSuccess;
  bool get isError => state.isError;
  bool get isIdle => state.isIdle;
  TData? get data => state.data;
  Object? get error => state.error;

  /// Execute the mutation with [variables].
  Future<TData?> mutate(
    TVariables variables, {
    void Function(TData data)? onSuccess,
    void Function(Object error)? onError,
  }) async {
    state = MutationState.loading();
    notifyListeners();
    try {
      final result = await _fn(variables);
      state = MutationState.success(result);
      notifyListeners();
      onSuccess?.call(result);
      return result;
    } catch (e, st) {
      state = MutationState.error(e, st);
      notifyListeners();
      onError?.call(e);
      return null;
    }
  }

  /// Reset mutation back to idle state.
  void reset() {
    state = MutationState.idle();
    notifyListeners();
  }
}

// ─────────────────────────────────────────────
// useMutation widget
// ─────────────────────────────────────────────

typedef MutationBuilder<TData, TVariables> = Widget Function(
  BuildContext context,
  MutationController<TData, TVariables> controller,
);

/// A widget that wraps an async mutation function.
///
/// ```dart
/// useMutation<void, LoginRequest>(
///   mutationFn: (req) => authService.login(req),
///   builder: (context, mutation) => ElevatedButton(
///     onPressed: mutation.isLoading
///         ? null
///         : () => mutation.mutate(loginRequest),
///     child: mutation.isLoading
///         ? const CircularProgressIndicator()
///         : const Text('Login'),
///   ),
/// )
/// ```
class useMutation<TData, TVariables> extends StatefulWidget {
  const useMutation({
    super.key,
    required this.mutationFn,
    required this.builder,
  });

  final MutationFn<TData, TVariables> mutationFn;
  final MutationBuilder<TData, TVariables> builder;

  @override
  State<useMutation<TData, TVariables>> createState() =>
      _UseMutationState<TData, TVariables>();
}

class _UseMutationState<TData, TVariables>
    extends State<useMutation<TData, TVariables>> {
  late final MutationController<TData, TVariables> _controller;

  @override
  void initState() {
    super.initState();
    _controller = MutationController<TData, TVariables>._(widget.mutationFn);
    _controller.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _controller);
}
