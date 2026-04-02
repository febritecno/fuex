/// Fuex Schema Validation Engine
///
/// Base class and validation rules for the Super Schema system.
library fuex.schema;

// ─────────────────────────────────────────────
// ValidationResult
// ─────────────────────────────────────────────

/// The result of calling [FuexSchema.validate].
class ValidationResult {
  const ValidationResult._({
    required this.isValid,
    required this.errors,
  });

  final bool isValid;

  /// Field-level error messages. Key = field name, Value = error message.
  final Map<String, String> errors;

  factory ValidationResult.valid() =>
      const ValidationResult._(isValid: true, errors: {});

  factory ValidationResult.invalid(Map<String, String> errors) =>
      ValidationResult._(isValid: false, errors: errors);

  String? errorFor(String field) => errors[field];

  @override
  String toString() =>
      'ValidationResult(isValid:$isValid, errors:$errors)';
}

// ─────────────────────────────────────────────
// FieldValidator — fluent builder
// ─────────────────────────────────────────────

/// Fluent validator for a single field.
///
/// ```dart
/// FieldValidator('email', value)
///   .required()
///   .isEmail()
///   .validate();
/// ```
class FieldValidator {
  FieldValidator(this.fieldName, this.value);

  final String fieldName;
  final dynamic value;
  String? _error;

  bool get _failed => _error != null;

  FieldValidator required({String? message}) {
    if (_failed) return this;
    if (value == null ||
        (value is String && (value as String).trim().isEmpty)) {
      _error = message ?? '$fieldName is required';
    }
    return this;
  }

  FieldValidator isEmail({String? message}) {
    if (_failed) return this;
    final regex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (value is String && !regex.hasMatch(value as String)) {
      _error = message ?? '$fieldName must be a valid email';
    }
    return this;
  }

  FieldValidator minLength(int min, {String? message}) {
    if (_failed) return this;
    if (value is String && (value as String).length < min) {
      _error = message ?? '$fieldName must be at least $min characters';
    }
    return this;
  }

  FieldValidator maxLength(int max, {String? message}) {
    if (_failed) return this;
    if (value is String && (value as String).length > max) {
      _error = message ?? '$fieldName must be at most $max characters';
    }
    return this;
  }

  FieldValidator isNumeric({String? message}) {
    if (_failed) return this;
    if (value is String && double.tryParse(value as String) == null) {
      _error = message ?? '$fieldName must be a number';
    }
    return this;
  }

  FieldValidator matches(RegExp pattern, {String? message}) {
    if (_failed) return this;
    if (value is String && !pattern.hasMatch(value as String)) {
      _error = message ?? '$fieldName has an invalid format';
    }
    return this;
  }

  FieldValidator min(num minValue, {String? message}) {
    if (_failed) return this;
    if (value is num && (value as num) < minValue) {
      _error = message ?? '$fieldName must be at least $minValue';
    }
    return this;
  }

  FieldValidator max(num maxValue, {String? message}) {
    if (_failed) return this;
    if (value is num && (value as num) > maxValue) {
      _error = message ?? '$fieldName must be at most $maxValue';
    }
    return this;
  }

  /// Returns the error message or null if valid.
  String? validate() => _error;
}

// ─────────────────────────────────────────────
// FuexSchema — base class for all models
// ─────────────────────────────────────────────

/// Abstract base class for all Super Schema data models.
///
/// Subclasses must implement [validate] and [toJson].
///
/// ```dart
/// class LoginRequest extends FuexSchema {
///   final String email;
///   final String password;
///
///   const LoginRequest({required this.email, required this.password});
///
///   @override
///   ValidationResult validate() {
///     final errors = <String, String>{};
///     FieldValidator('email', email).required().isEmail().validate()
///         ?.let((e) => errors['email'] = e);
///     FieldValidator('password', password).required().minLength(8).validate()
///         ?.let((e) => errors['password'] = e);
///     return errors.isEmpty
///         ? ValidationResult.valid()
///         : ValidationResult.invalid(errors);
///   }
///
///   @override
///   Map<String, dynamic> toJson() => {'email': email, 'password': password};
/// }
/// ```
abstract class FuexSchema {
  const FuexSchema();

  /// Validate the model fields. Returns [ValidationResult].
  ValidationResult validate();

  /// Serialize to JSON map.
  Map<String, dynamic> toJson();
}

extension StringNullExt on String? {
  /// Invoke [fn] only if this string is non-null.
  T? let<T>(T Function(String) fn) {
    if (this != null) return fn(this!);
    return null;
  }
}
