library fuex.hooks.use_infinite_query;

import 'package:flutter/widgets.dart';
import '../core/rx.dart';
import '../widgets/fuex_builder.dart';

class InfiniteQueryState<T> {
  final List<T> pages;
  final bool isLoading;
  final bool isFetchingNextPage;
  final String? error;
  final bool hasNextPage;

  const InfiniteQueryState({
    required this.pages,
    this.isLoading = false,
    this.isFetchingNextPage = false,
    this.error,
    this.hasNextPage = true,
  });

  InfiniteQueryState<T> copyWith({
    List<T>? pages,
    bool? isLoading,
    bool? isFetchingNextPage,
    String? error,
    bool? hasNextPage,
  }) {
    return InfiniteQueryState<T>(
      pages: pages ?? this.pages,
      isLoading: isLoading ?? this.isLoading,
      isFetchingNextPage: isFetchingNextPage ?? this.isFetchingNextPage,
      error: error ?? this.error,
      hasNextPage: hasNextPage ?? this.hasNextPage,
    );
  }
}

/// A cache for infinite queries
final Map<String, Rx<InfiniteQueryState<dynamic>>> _infiniteQueryCache = {};

Widget useInfiniteQuery<T>({
  required String queryKey,
  required Future<List<T>> Function(int pageIndex) fetcher,
  required Widget Function(BuildContext context, InfiniteQueryState<T> state, VoidCallback fetchNextPage) builder,
}) {
  if (!_infiniteQueryCache.containsKey(queryKey)) {
    final state = Rx<InfiniteQueryState<T>>(InfiniteQueryState(pages: <T>[], isLoading: true));
    _infiniteQueryCache[queryKey] = state as Rx<InfiniteQueryState<dynamic>>;

    // Initial fetch
    _fetchPage(queryKey, fetcher, 0, state);
  }

  final stateRx = _infiniteQueryCache[queryKey]! as Rx<InfiniteQueryState<T>>;

  return FuexBuilder<InfiniteQueryState<T>>(
    rx: stateRx,
    builder: (context, state) {
      return builder(
        context,
        state,
        () {
          if (!state.isLoading && !state.isFetchingNextPage && state.hasNextPage) {
            _fetchPage(queryKey, fetcher, state.pages.length, stateRx);
          }
        },
      );
    },
  );
}

Future<void> _fetchPage<T>(
  String key,
  Future<List<T>> Function(int) fetcher,
  int pageIndex,
  Rx<InfiniteQueryState<T>> stateRx,
) async {
  if (pageIndex == 0) {
    stateRx.value = stateRx.value.copyWith(isLoading: true, error: null);
  } else {
    stateRx.value = stateRx.value.copyWith(isFetchingNextPage: true, error: null);
  }

  try {
    final newItems = await fetcher(pageIndex);
    final allPages = List<T>.from(stateRx.value.pages)..addAll(newItems);
    
    stateRx.value = stateRx.value.copyWith(
      pages: allPages,
      isLoading: false,
      isFetchingNextPage: false,
      hasNextPage: newItems.isNotEmpty,
    );
  } catch (e) {
    stateRx.value = stateRx.value.copyWith(
      isLoading: false,
      isFetchingNextPage: false,
      error: e.toString(),
    );
  }
}
