import 'package:test/test.dart';
import 'package:fuex/fuex.dart';

void main() {
  group('Rx<T>', () {
    test('initial value is set correctly', () {
      final rx = Rx<int>(42);
      expect(rx.value, equals(42));
    });

    test('value update notifies listeners', () {
      final rx = Rx<int>(0);
      int notified = 0;
      rx.addListener(() => notified++);
      rx.value = 5;
      expect(notified, equals(1));
      expect(rx.value, equals(5));
    });

    test('update with function', () {
      final rx = Rx<int>(10);
      rx.update((v) => v * 2);
      expect(rx.value, equals(20));
    });

    test('.obs extension creates Rx', () {
      final rx = 99.obs;
      expect(rx, isA<Rx<int>>());
      expect(rx.value, equals(99));
    });

    test('val getter/setter', () {
      final rx = Rx<String>('hello');
      rx.val = 'world';
      expect(rx.val, equals('world'));
    });
  });

  group('RxList<T>', () {
    test('initial list', () {
      final list = RxList<int>([1, 2, 3]);
      expect(list.value, equals([1, 2, 3]));
      expect(list.length, equals(3));
    });

    test('add notifies listeners', () {
      final list = RxList<int>();
      int changes = 0;
      list.addListener(() => changes++);
      list.add(1);
      expect(changes, equals(1));
      expect(list.value, equals([1]));
    });

    test('remove', () {
      final list = RxList<String>(['a', 'b', 'c']);
      list.remove('b');
      expect(list.value, equals(['a', 'c']));
    });

    test('clear', () {
      final list = RxList<int>([1, 2, 3]);
      list.clear();
      expect(list.isEmpty, isTrue);
    });

    test('sort', () {
      final list = RxList<int>([3, 1, 2]);
      list.sort((a, b) => a.compareTo(b));
      expect(list.value, equals([1, 2, 3]));
    });
  });

  group('RxMap<K,V>', () {
    test('set and get', () {
      final map = RxMap<String, int>();
      map.set('count', 7);
      expect(map.get('count'), equals(7));
    });

    test('containsKey', () {
      final map = RxMap<String, String>({'k': 'v'});
      expect(map.containsKey('k'), isTrue);
      expect(map.containsKey('x'), isFalse);
    });

    test('remove and clear', () {
      final map = RxMap<String, int>({'a': 1, 'b': 2});
      map.remove('a');
      expect(map.containsKey('a'), isFalse);
      map.clear();
      expect(map.value, isEmpty);
    });

    test('set notifies listeners', () {
      final map = RxMap<String, int>();
      int changes = 0;
      map.addListener(() => changes++);
      map.set('x', 10);
      expect(changes, equals(1));
    });
  });
}
