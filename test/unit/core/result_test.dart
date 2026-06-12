import 'package:flutter_test/flutter_test.dart';
import 'package:parkmate/app/core/error/app_exception.dart';
import 'package:parkmate/app/core/error/result.dart';

void main() {
  group('Result', () {
    test('Ok exposes its value and folds via when()', () {
      const result = Result<int>.ok(42);
      expect(result.isOk, isTrue);
      expect(result.isErr, isFalse);
      expect(result.valueOrNull, 42);
      expect(result.errorOrNull, isNull);
      expect(result.when(ok: (v) => v * 2, err: (_) => -1), 84);
    });

    test('Err exposes its error and folds via when()', () {
      const error = StorageException('boom');
      const result = Result<int>.err(error);
      expect(result.isErr, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.errorOrNull, error);
      expect(result.when(ok: (_) => 'ok', err: (e) => e.message), 'boom');
    });

    test('map() transforms Ok and preserves Err', () {
      expect(const Result<int>.ok(2).map((v) => v + 1).valueOrNull, 3);
      const err = Result<int>.err(UnexpectedException());
      expect(err.map((v) => v + 1).isErr, isTrue);
    });
  });

  group('guard', () {
    test('wraps a successful future in Ok', () async {
      final r = await guard(() async => 7);
      expect(r.valueOrNull, 7);
    });

    test('passes AppException through untouched', () async {
      final r = await guard<int>(() async => throw const CameraException('x'));
      expect(r.errorOrNull, isA<CameraException>());
    });

    test('wraps unknown errors as UnexpectedException', () async {
      final r = await guard<int>(() async => throw StateError('nope'));
      expect(r.errorOrNull, isA<UnexpectedException>());
    });
  });

  group('guardSync', () {
    test('wraps a successful value in Ok', () {
      expect(guardSync(() => 1).valueOrNull, 1);
    });

    test('wraps unknown errors as UnexpectedException', () {
      final r = guardSync<int>(() => throw Exception('e'));
      expect(r.errorOrNull, isA<UnexpectedException>());
    });
  });
}
