import 'package:appflowy_result/appflowy_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FlowyResult.guard', () {
    test('returns success when the computation does not throw', () {
      final result = FlowyResult<int, String>.guard(
        () => 42,
        onError: (error, _) => error.toString(),
      );

      expect(result.isSuccess, isTrue);
      expect(result.getOrThrow(), 42);
    });

    test('returns failure when the computation throws', () {
      final result = FlowyResult<int, String>.guard(
        () => throw const FormatException('boom'),
        onError: (error, _) => error.toString(),
      );

      expect(result.isFailure, isTrue);
      expect(result.getFailure(), contains('boom'));
    });

    test('forwards the stack trace to onError', () {
      StackTrace? captured;
      FlowyResult<int, String>.guard(
        () => throw Exception('x'),
        onError: (_, stackTrace) {
          captured = stackTrace;
          return 'error';
        },
      );

      expect(captured, isNotNull);
    });
  });

  group('Future.guard', () {
    test('resolves to success when the future completes', () async {
      final result = await Future.value(7).guard(
        onError: (error, _) => error.toString(),
      );

      expect(result.isSuccess, isTrue);
      expect(result.getOrThrow(), 7);
    });

    test('resolves to failure when the future throws', () async {
      final result = await Future<int>.error(const FormatException('nope'))
          .guard(onError: (error, _) => error.toString());

      expect(result.isFailure, isTrue);
      expect(result.getFailure(), contains('nope'));
    });

    test('chains with the async result helpers', () async {
      final result = await Future.value(2)
          .guard(onError: (error, _) => error.toString())
          .then((r) => r.map((v) => v * 3));

      expect(result.getOrThrow(), 6);
    });
  });
}
