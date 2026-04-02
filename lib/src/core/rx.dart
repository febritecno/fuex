/// Fuex Reactive Primitives
///
/// Provides [Rx], [RxList], [RxMap] — lightweight reactive wrappers
/// built on top of Flutter's [ValueNotifier].
library fuex.core.rx;

import 'package:flutter/foundation.dart';
import '../widgets/fuex_obx.dart';

// ─────────────────────────────────────────────
// Rx<T>  —  scalar reactive value
// ─────────────────────────────────────────────

/// A reactive wrapper around any value of type [T].
///
/// ```dart
/// final count = Rx<int>(0);
/// count.value++;              // triggers listeners
/// count.value = 42;
/// ```
class Rx<T> extends ValueNotifier<T> {
  Rx(super.value);

  /// Shorthand read.
  T get val => value;

  /// Shorthand write.
  set val(T v) => value = v;

  /// Update with a function, then notify.
  void update(T Function(T current) updater) {
    value = updater(value);
  }

  @override
  String toString() => 'Rx<$T>(${value.toString()})';
}

// ─────────────────────────────────────────────
// RxList<T>
// ─────────────────────────────────────────────

/// A reactive [List] that automatically notifies listeners on mutation.
class RxList<T> extends ValueNotifier<List<T>> {
  RxList([List<T>? initial]) : super(initial ?? []);

  @override
  List<T> get value {
    FuexTracker.reportRead(this);
    return super.value;
  }

  void add(T item) {
    value = [...value, item];
  }

  void addAll(Iterable<T> items) {
    value = [...value, ...items];
  }

  void remove(T item) {
    final list = [...value];
    list.remove(item);
    value = list;
  }

  void removeAt(int index) {
    final list = [...value];
    list.removeAt(index);
    value = list;
  }

  void update(int index, T item) {
    final list = [...value];
    list[index] = item;
    value = list;
  }

  void clear() {
    value = [];
  }

  void sort([int Function(T a, T b)? compare]) {
    final list = [...value]..sort(compare);
    value = list;
  }

  int get length => value.length;

  T operator [](int index) => value[index];

  bool get isEmpty => value.isEmpty;

  bool get isNotEmpty => value.isNotEmpty;

  @override
  String toString() => 'RxList<$T>(${value.toString()})';
}

// ─────────────────────────────────────────────
// RxMap<K, V>
// ─────────────────────────────────────────────

/// A reactive [Map] that automatically notifies listeners on mutation.
class RxMap<K, V> extends ValueNotifier<Map<K, V>> {
  RxMap([Map<K, V>? initial]) : super(initial ?? {});

  @override
  Map<K, V> get value {
    FuexTracker.reportRead(this);
    return super.value;
  }

  void set(K key, V val) {
    value = {...value, key: val};
  }

  void remove(K key) {
    final map = {...value};
    map.remove(key);
    value = map;
  }

  V? get(K key) => value[key];

  bool containsKey(K key) => value.containsKey(key);

  void clear() {
    value = {};
  }

  @override
  String toString() => 'RxMap<$K,$V>(${value.toString()})';
}

// ─────────────────────────────────────────────
// Extension helpers  (.obs)
// ─────────────────────────────────────────────

extension RxIntExt on int {
  Rx<int> get obs => Rx<int>(this);
}

extension RxDoubleExt on double {
  Rx<double> get obs => Rx<double>(this);
}

extension RxStringExt on String {
  Rx<String> get obs => Rx<String>(this);
}

extension RxBoolExt on bool {
  Rx<bool> get obs => Rx<bool>(this);
}

extension RxNullableExt<T> on T {
  Rx<T> get obs => Rx<T>(this);
}
