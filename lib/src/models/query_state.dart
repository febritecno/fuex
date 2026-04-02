/// Fuex QueryState models
///
/// Immutable state containers for async `useQuery` / `useMutation` flows.
library fuex.models.query_state;

// ─────────────────────────────────────────────
// QueryState<T>
// ─────────────────────────────────────────────

/// Represents the full lifecycle of an async query.
class QueryState<T> {
  const QueryState._({
    required this.isLoading,
    required this.hasData,
    required this.hasError,
    this.data,
    this.error,
    this.stackTrace,
  });

  /// True while initial fetch is in progress.
  final bool isLoading;

  /// True once data has been successfully fetched.
  final bool hasData;

  /// True if the last fetch threw an error.
  final bool hasError;

  /// The fetched data, if available.
  final T? data;

  /// The error thrown, if any.
  final Object? error;

  final StackTrace? stackTrace;

  /// Initial loading state.
  factory QueryState.loading() => const QueryState._(
        isLoading: true,
        hasData: false,
        hasError: false,
      );

  /// Successful data state.
  factory QueryState.data(T value) => QueryState._(
        isLoading: false,
        hasData: true,
        hasError: false,
        data: value,
      );

  /// Error state.
  factory QueryState.error(Object err, [StackTrace? st]) => QueryState._(
        isLoading: false,
        hasData: false,
        hasError: true,
        error: err,
        stackTrace: st,
      );

  QueryState<T> copyWith({
    bool? isLoading,
    bool? hasData,
    bool? hasError,
    T? data,
    Object? error,
    StackTrace? stackTrace,
  }) =>
      QueryState._(
        isLoading: isLoading ?? this.isLoading,
        hasData: hasData ?? this.hasData,
        hasError: hasError ?? this.hasError,
        data: data ?? this.data,
        error: error ?? this.error,
        stackTrace: stackTrace ?? this.stackTrace,
      );

  @override
  String toString() =>
      'QueryState(isLoading:$isLoading, hasData:$hasData, hasError:$hasError)';
}

// ─────────────────────────────────────────────
// MutationState<T>
// ─────────────────────────────────────────────

/// Represents the lifecycle of an async mutation (POST/PUT/DELETE).
class MutationState<T> {
  const MutationState._({
    required this.isLoading,
    required this.isSuccess,
    required this.isError,
    required this.isIdle,
    this.data,
    this.error,
    this.stackTrace,
  });

  final bool isLoading;
  final bool isSuccess;
  final bool isError;
  final bool isIdle;
  final T? data;
  final Object? error;
  final StackTrace? stackTrace;

  factory MutationState.idle() => const MutationState._(
        isLoading: false,
        isSuccess: false,
        isError: false,
        isIdle: true,
      );

  factory MutationState.loading() => const MutationState._(
        isLoading: true,
        isSuccess: false,
        isError: false,
        isIdle: false,
      );

  factory MutationState.success(T value) => MutationState._(
        isLoading: false,
        isSuccess: true,
        isError: false,
        isIdle: false,
        data: value,
      );

  factory MutationState.error(Object err, [StackTrace? st]) => MutationState._(
        isLoading: false,
        isSuccess: false,
        isError: true,
        isIdle: false,
        error: err,
        stackTrace: st,
      );

  @override
  String toString() =>
      'MutationState(isLoading:$isLoading, isSuccess:$isSuccess, isError:$isError)';
}
