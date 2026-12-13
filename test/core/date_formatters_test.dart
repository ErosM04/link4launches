import 'package:flutter_test/flutter_test.dart';
import 'package:link4launches/core/presentation/date_formatters.dart';

void main() {
  test('formats an API timestamp as date', () {
    expect(formatDate('2026-12-14T02:10:00Z'), '14 / 12 / 2026');
  });

  test('formats an API timestamp as time', () {
    expect(formatTime('2026-12-14T02:10:59Z'), '02 : 10');
  });

  test('returns an empty time for a malformed timestamp', () {
    expect(formatTime('2026-12-14'), '');
  });
}
