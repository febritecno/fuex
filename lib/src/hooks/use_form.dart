/// Fuex useForm hook
///
/// Form state management with schema-based validation.
library fuex.hooks.use_form;

import 'package:flutter/widgets.dart';
import '../schema/fuex_schema.dart';

// ─────────────────────────────────────────────
// FormController
// ─────────────────────────────────────────────

/// Manages form field state, validation errors, and submission.
///
/// Returned by [useForm] for use in form UI.
class FormController<T extends FuexSchema> extends ChangeNotifier {
  FormController._();

  final _fields = <String, dynamic>{};
  final _errors = <String, String>{};
  bool _submitted = false;

  // ── Field control ─────────────────────────

  void setField(String name, dynamic value) {
    _fields[name] = value;
    if (_submitted) _clearError(name);
    notifyListeners();
  }

  dynamic getField(String name) => _fields[name];

  // ── Error control ─────────────────────────

  void setError(String field, String message) {
    _errors[field] = message;
    notifyListeners();
  }

  void _clearError(String field) {
    _errors.remove(field);
  }

  void clearErrors() {
    _errors.clear();
    notifyListeners();
  }

  String? errorFor(String field) => _errors[field];
  bool hasError(String field) => _errors.containsKey(field);

  Map<String, String> get errors => Map.unmodifiable(_errors);

  bool get isValid => _errors.isEmpty;

  bool get isSubmitted => _submitted;

  // ── TextEditingController convenience ─────

  final _textControllers = <String, TextEditingController>{};

  TextEditingController controllerFor(String field, {String? initialValue}) {
    return _textControllers.putIfAbsent(
      field,
      () {
        final ctrl = TextEditingController(text: initialValue ?? '');
        ctrl.addListener(() => setField(field, ctrl.text));
        return ctrl;
      },
    );
  }

  void disposeControllers() {
    for (final c in _textControllers.values) {
      c.dispose();
    }
    _textControllers.clear();
  }

  // ── Submit ────────────────────────────────

  /// Validate [schema] and call [onValid] if no errors.
  Future<void> submit(
    T schema, {
    required Future<void> Function(T data) onValid,
    void Function(Map<String, String> errors)? onInvalid,
  }) async {
    _submitted = true;
    final result = schema.validate();
    if (result.isValid) {
      _errors.clear();
      notifyListeners();
      await onValid(schema);
    } else {
      _errors
        ..clear()
        ..addAll(result.errors);
      notifyListeners();
      onInvalid?.call(result.errors);
    }
  }
}

// ─────────────────────────────────────────────
// useForm widget
// ─────────────────────────────────────────────

typedef FormBuilder<T extends FuexSchema> = Widget Function(
  BuildContext context,
  FormController<T> form,
);

/// A widget that provides form state management via [FormController].
///
/// ```dart
/// useForm<LoginRequest>(
///   builder: (context, form) => Column(
///     children: [
///       TextField(
///         controller: form.controllerFor('email'),
///         decoration: InputDecoration(
///           errorText: form.errorFor('email'),
///         ),
///       ),
///       ElevatedButton(
///         onPressed: () => form.submit(
///           LoginRequest(
///             email: form.getField('email') ?? '',
///             password: form.getField('password') ?? '',
///           ),
///           onValid: (data) async => Fuex.push('/dashboard'),
///         ),
///         child: const Text('Login'),
///       ),
///     ],
///   ),
/// )
/// ```
class useForm<T extends FuexSchema> extends StatefulWidget {
  const useForm({super.key, required this.builder});

  final FormBuilder<T> builder;

  @override
  State<useForm<T>> createState() => _UseFormState<T>();
}

class _UseFormState<T extends FuexSchema> extends State<useForm<T>> {
  late final FormController<T> _controller;

  @override
  void initState() {
    super.initState();
    _controller = FormController<T>._();
    _controller.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.disposeControllers();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _controller);
}
