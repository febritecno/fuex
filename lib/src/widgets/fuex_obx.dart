import 'package:flutter/widgets.dart';

/// Central tracking mechanism for the [Fuex] reactive widget.
abstract class FuexTracker {
  static _ObxState? _current;

  /// Called by `Rx` instances whenever their value is read.
  static void reportRead(Listenable listenable) {
    _current?.addListenable(listenable);
  }
}

/// A reactive widget that automatically tracks `Rx` values.
/// Similar to GetX's `Obx()`.
///
/// ```dart
/// final count = Rx<int>(0);
/// 
/// Obx(() => Text('Count: ${count.value}'))
/// ```
class Obx extends StatefulWidget {
  final Widget Function() builder;
  const Obx(this.builder, {super.key});

  @override
  State<Obx> createState() => _ObxState();
}

class _ObxState extends State<Obx> {
  final Set<Listenable> _listenables = {};
  
  void addListenable(Listenable listenable) {
    if (!_listenables.contains(listenable)) {
      _listenables.add(listenable);
      listenable.addListener(_handleChange);
    }
  }

  void _handleChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final l in _listenables) {
      l.removeListener(_handleChange);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final previous = FuexTracker._current;
    FuexTracker._current = this;
    final result = widget.builder();
    FuexTracker._current = previous;
    return result;
  }
}
