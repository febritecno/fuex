import 'package:flutter/foundation.dart';
import 'package:test/test.dart';
import 'package:fuex/fuex.dart';

void main() {
  group('FuexDI', () {
    setUp(() {
      // Clean state before each test
      FuexStore.instance.clear();
    });

    test('put and find basic type', () {
      FuexDI.instance.put<String>('hello world');
      expect(FuexDI.instance.find<String>(), equals('hello world'));
    });

    test('put with tag', () {
      FuexDI.instance.put<int>(1, tag: 'alpha');
      FuexDI.instance.put<int>(2, tag: 'beta');
      expect(FuexDI.instance.find<int>(tag: 'alpha'), equals(1));
      expect(FuexDI.instance.find<int>(tag: 'beta'), equals(2));
    });

    test('isRegistered returns correct result', () {
      expect(FuexDI.instance.isRegistered<double>(), isFalse);
      FuexDI.instance.put<double>(3.14);
      expect(FuexDI.instance.isRegistered<double>(), isTrue);
    });

    test('tryFind returns null when absent', () {
      final result = FuexDI.instance.tryFind<bool>();
      expect(result, isNull);
    });

    test('delete removes dependency', () {
      FuexDI.instance.put<String>('to-delete');
      FuexDI.instance.delete<String>();
      expect(FuexDI.instance.isRegistered<String>(), isFalse);
    });

    test('delete calls onDispose on FuexDisposable', () {
      bool disposed = false;
      final disposable = _TestDisposable(() => disposed = true);
      FuexDI.instance.put<_TestDisposable>(disposable);
      FuexDI.instance.delete<_TestDisposable>();
      expect(disposed, isTrue);
    });

    test('find throws FuexNotFoundException when absent', () {
      expect(
        () => FuexDI.instance.find<List<int>>(),
        throwsA(isA<FuexNotFoundException>()),
      );
    });

    test('Fuex static facade put/find', () {
      Fuex.put<String>('facade-test', tag: 'test');
      expect(Fuex.find<String>(tag: 'test'), equals('facade-test'));
      Fuex.delete<String>(tag: 'test');
    });
  });
}

class _TestDisposable implements FuexDisposable {
  _TestDisposable(this._onDispose);
  final VoidCallback _onDispose;

  @override
  void onDispose() => _onDispose();
}
