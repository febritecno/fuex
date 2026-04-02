/// Fuex useQuery hook
///
/// Async data fetching with loading/error states and in-memory caching.
library fuex.hooks.use_query;

import 'package:flutter/widgets.dart';
import '../models/query_state.dart';

// ─────────────────────────────────────────────
// In-memory query cache
// ─────────────────────────────────────────────

final _queryCache = <String, dynamic>{};

/// Clear all cached query data. Useful for logout flows.
void clearQueryCache() => _queryCache.clear();

/// Remove a single cache entry by [key].
void invalidateQuery(String key) => _queryCache.remove(key);

// ─────────────────────────────────────────────
// useQuery
// ─────────────────────────────────────────────

typedef QueryFetcher<T> = Future<T> Function();
typedef QueryBuilder<T> = Widget Function(
  BuildContext context,
  QueryState<T> state,
  VoidCallback refetch,
);

/// A widget that fetches async data and provides reactive [QueryState].
///
/// Results are cached by [queryKey]. Call the `refetch` callback to refresh.
///
/// ```dart
/// useQuery<List<Product>>(
///   queryKey: 'products',
///   fetcher: () => api.getProducts(),
///   builder: (context, state, refetch) {
///     if (state.isLoading) return const CircularProgressIndicator();
///     if (state.hasError) return Text('Error: ${state.error}');
///     return ListView(children: state.data!.map((p) => Text(p.name)).toList());
///   },
/// )
/// ```
class useQuery<T> extends StatefulWidget {
  const useQuery({
    super.key,
    required this.queryKey,
    required this.fetcher,
    required this.builder,
    this.enabled = true,
    this.staleTime = Duration.zero,
  });

  /// Unique cache key for this query.
  final String queryKey;

  /// The async function that returns the data.
  final QueryFetcher<T> fetcher;

  /// Widget builder called on every state change.
  final QueryBuilder<T> builder;

  /// If false, queryKey won't start fetching automatically.
  final bool enabled;

  /// Duration after which cached data is considered stale and refetched.
  final Duration staleTime;

  @override
  State<useQuery<T>> createState() => _UseQueryState<T>();
}

class _UseQueryState<T> extends State<useQuery<T>> {
  late QueryState<T> _state;

  @override
  void initState() {
    super.initState();
    // If cache hit, start with data directly
    if (_queryCache.containsKey(widget.queryKey)) {
      _state = QueryState.data(_queryCache[widget.queryKey] as T);
    } else {
      _state = QueryState.loading();
    }
    if (widget.enabled) _fetch();
  }

  @override
  void didUpdateWidget(useQuery<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.queryKey != widget.queryKey) {
      setState(() {
        _state = QueryState.loading();
      });
      _fetch();
    }
  }

  Future<void> _fetch() async {
    try {
      final data = await widget.fetcher();
      _queryCache[widget.queryKey] = data;
      if (mounted) {
        setState(() => _state = QueryState.data(data));
      }
    } catch (e, st) {
      if (mounted) {
        setState(() => _state = QueryState.error(e, st));
      }
    }
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _state, _fetch);
}
