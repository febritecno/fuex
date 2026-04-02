import 'package:test/test.dart';
import 'package:flutter/widgets.dart';
import 'package:fuex/fuex.dart';
void main() {
  group('FuexRouteParser', () {
    final routes = [
      FuexRouteEntry(path: '/', builder: (_) => const SizedBox()),
      FuexRouteEntry(path: '/login', builder: (_) => const SizedBox()),
      FuexRouteEntry(path: '/users/:id', builder: (_) => const SizedBox()),
      FuexRouteEntry(
          path: '/products/:pid/reviews/:rid',
          builder: (_) => const SizedBox()),
      FuexRouteEntry(path: '/dashboard', builder: (_) => const SizedBox()),
      FuexRouteEntry(path: '/[...not-found]', builder: (_) => const SizedBox()),
    ];

    final parser = FuexRouteParser(routes);

    test('exact match root', () {
      final match = parser.parse('/');
      expect(match, isNotNull);
      expect(match!.entry.path, equals('/'));
    });

    test('exact match /login', () {
      final match = parser.parse('/login');
      expect(match, isNotNull);
      expect(match!.entry.path, equals('/login'));
      expect(match.pathParams, isEmpty);
    });

    test('path parameter :id', () {
      final match = parser.parse('/users/42');
      expect(match, isNotNull);
      expect(match!.pathParams['id'], equals('42'));
    });

    test('multiple path parameters', () {
      final match = parser.parse('/products/99/reviews/7');
      expect(match, isNotNull);
      expect(match!.pathParams['pid'], equals('99'));
      expect(match.pathParams['rid'], equals('7'));
    });

    test('query parameters extracted', () {
      final match = parser.parse('/dashboard?sort=asc&page=2');
      expect(match, isNotNull);
      expect(match!.queryParams['sort'], equals('asc'));
      expect(match.queryParams['page'], equals('2'));
    });

    test('path param + query param together', () {
      final match = parser.parse('/users/123?role=admin');
      expect(match, isNotNull);
      expect(match!.pathParams['id'], equals('123'));
      expect(match.queryParams['role'], equals('admin'));
    });

    test('catch-all route for unknown paths', () {
      final match = parser.parse('/some/unknown/path');
      expect(match, isNotNull);
      expect(match!.entry.path, contains('[...'));
    });
  });
}
