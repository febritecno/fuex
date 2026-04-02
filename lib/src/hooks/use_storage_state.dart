/// Fuex useStorage hook
///
/// Persistent state backed by [SharedPreferences].
library fuex.hooks.use_storage_state;

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─────────────────────────────────────────────
// FuexStorageState
// ─────────────────────────────────────────────

/// Typed persistent state handles for [useStorage].
class FuexStorageState<T> extends ChangeNotifier {
  FuexStorageState._({
    required T initial,
    required String key,
    required SharedPreferences prefs,
  })  : _key = key,
        _prefs = prefs,
        _value = _read<T>(prefs, key) ?? initial;

  final String _key;
  final SharedPreferences _prefs;
  T _value;

  T get value => _value;

  set value(T newValue) {
    _value = newValue;
    _persist(newValue);
    notifyListeners();
  }

  static T? _read<T>(SharedPreferences prefs, String key) {
    if (T == int) return prefs.getInt(key) as T?;
    if (T == double) return prefs.getDouble(key) as T?;
    if (T == bool) return prefs.getBool(key) as T?;
    if (T == String) return prefs.getString(key) as T?;
    if (T == List<String>) return prefs.getStringList(key) as T?;
    return null;
  }

  void _persist(T newValue) {
    if (newValue is int) {
      _prefs.setInt(_key, newValue);
    } else if (newValue is double) {
      _prefs.setDouble(_key, newValue);
    } else if (newValue is bool) {
      _prefs.setBool(_key, newValue);
    } else if (newValue is String) {
      _prefs.setString(_key, newValue);
    } else if (newValue is List<String>) {
      _prefs.setStringList(_key, newValue);
    }
  }
}

// ─────────────────────────────────────────────
// useStorage widget
// ─────────────────────────────────────────────

typedef StorageStateBuilder<T> = Widget Function(
  BuildContext context,
  FuexStorageState<T> state,
);

/// A widget that provides persistent reactive state via [SharedPreferences].
///
/// Supported types: [int], [double], [bool], [String], [List<String>].
///
/// ```dart
/// useStorage<int>(
///   storageKey: 'counter',
///   initial: 0,
///   builder: (context, count) => Text('${count.value}'),
/// )
/// ```
class useStorage<T> extends StatefulWidget {
  const useStorage({
    super.key,
    required this.storageKey,
    required this.initial,
    required this.builder,
    this.loadingWidget,
  });

  final String storageKey;
  final T initial;
  final StorageStateBuilder<T> builder;
  final Widget? loadingWidget;

  @override
  State<useStorage<T>> createState() => _useStorageState<T>();
}

class _useStorageState<T> extends State<useStorage<T>> {
  FuexStorageState<T>? _state;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    _state = FuexStorageState<T>._(
      initial: widget.initial,
      key: widget.storageKey,
      prefs: prefs,
    );
    _state!.addListener(_onChanged);
    setState(() => _loading = false);
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    _state?.removeListener(_onChanged);
    _state?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return widget.loadingWidget ?? const SizedBox.shrink();
    }
    return widget.builder(context, _state!);
  }
}
