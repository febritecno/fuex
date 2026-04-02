import 'package:test/test.dart';
import 'package:fuex/fuex.dart';

// Example schema for testing
class LoginRequest extends FuexSchema {
  const LoginRequest({required this.email, required this.password});
  final String email;
  final String password;

  @override
  ValidationResult validate() {
    final errors = <String, String>{};
    FieldValidator('email', email).required().isEmail().validate()
        ?.let((e) => errors['email'] = e);
    FieldValidator('password', password).required().minLength(8).validate()
        ?.let((e) => errors['password'] = e);
    return errors.isEmpty
        ? ValidationResult.valid()
        : ValidationResult.invalid(errors);
  }

  @override
  Map<String, dynamic> toJson() => {'email': email, 'password': password};
}

void main() {
  group('FieldValidator', () {
    test('required — fails on empty string', () {
      final err = FieldValidator('name', '').required().validate();
      expect(err, isNotNull);
      expect(err, contains('required'));
    });

    test('required — passes on non-empty string', () {
      expect(FieldValidator('name', 'John').required().validate(), isNull);
    });

    test('isEmail — passes for valid email', () {
      expect(
          FieldValidator('email', 'user@example.com').isEmail().validate(),
          isNull);
    });

    test('isEmail — fails for invalid email', () {
      final err = FieldValidator('email', 'not-an-email').isEmail().validate();
      expect(err, isNotNull);
    });

    test('minLength — passes when long enough', () {
      expect(
          FieldValidator('pw', 'password123').minLength(8).validate(), isNull);
    });

    test('minLength — fails when too short', () {
      final err = FieldValidator('pw', 'abc').minLength(8).validate();
      expect(err, isNotNull);
      expect(err, contains('8'));
    });

    test('maxLength — passes when short enough', () {
      expect(FieldValidator('bio', 'short').maxLength(100).validate(), isNull);
    });

    test('maxLength — fails when too long', () {
      final err = FieldValidator('bio', 'x' * 101).maxLength(100).validate();
      expect(err, isNotNull);
    });

    test('isNumeric — passes for digit string', () {
      expect(FieldValidator('age', '25').isNumeric().validate(), isNull);
    });

    test('isNumeric — fails for non-numeric', () {
      expect(
          FieldValidator('age', 'abc').isNumeric().validate(), isNotNull);
    });

    test('matches regex — passes', () {
      expect(
        FieldValidator('code', 'ABC123')
            .matches(RegExp(r'^[A-Z]+\d+$'))
            .validate(),
        isNull,
      );
    });

    test('first error wins (chain stops on first fail)', () {
      final err = FieldValidator('email', '')
          .required()
          .isEmail() // should not be evaluated
          .validate();
      expect(err, contains('required'));
    });
  });

  group('FuexSchema.validate()', () {
    test('valid login request passes', () {
      final schema = const LoginRequest(
        email: 'user@example.com',
        password: 'securePass123',
      );
      final result = schema.validate();
      expect(result.isValid, isTrue);
      expect(result.errors, isEmpty);
    });

    test('invalid email fails', () {
      final result = const LoginRequest(
        email: 'bad-email',
        password: 'valid-password',
      ).validate();
      expect(result.isValid, isFalse);
      expect(result.errors.containsKey('email'), isTrue);
    });

    test('short password fails', () {
      final result = const LoginRequest(
        email: 'user@example.com',
        password: 'abc',
      ).validate();
      expect(result.isValid, isFalse);
      expect(result.errors.containsKey('password'), isTrue);
    });

    test('multiple fields fail simultaneously', () {
      final result = const LoginRequest(email: '', password: '').validate();
      expect(result.isValid, isFalse);
      expect(result.errors.length, greaterThanOrEqualTo(2));
    });

    test('errorFor returns correct message', () {
      final result = const LoginRequest(email: 'bad', password: 'short').validate();
      expect(result.errorFor('email'), isNotNull);
      expect(result.errorFor('password'), isNotNull);
      expect(result.errorFor('nonexistent'), isNull);
    });

    test('toJson produces correct map', () {
      const schema = LoginRequest(email: 'a@b.com', password: 'pass1234');
      final json = schema.toJson();
      expect(json['email'], equals('a@b.com'));
      expect(json['password'], equals('pass1234'));
    });
  });
}
