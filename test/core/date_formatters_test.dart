import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:link4launches/core/presentation/date_formatters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => initializeDateFormatting());

  test('parses an API timestamp into local time', () {
    final date = parseApiTimestamp('2026-12-14T12:00:00Z');

    expect(date, isNotNull);
    expect(date!.isUtc, isFalse);
    expect(date.toUtc(), DateTime.utc(2026, 12, 14, 12));
  });

  test('formats dates with the locale date order', () {
    final date = DateTime(2026, 12, 14);
    expect(formatLocalDate(date, 'en_US'), '12/14/2026');
    expect(formatLocalDate(date, 'it_IT'), '14/12/2026');
  });

  test('formats times with the locale convention', () {
    final date = DateTime(2026, 12, 14, 18, 47);
    final englishTime = formatLocalTime(date, 'en_US');
    expect(englishTime, contains('6:47'));
    expect(englishTime, contains('PM'));
    expect(formatLocalTime(date, 'it_IT'), '18:47');
  });

  test('returns an empty time for a malformed timestamp', () {
    expect(formatTime('not-a-date', locale: 'en_US'), '');
  });

  test('keeps the original text when a date cannot be parsed', () {
    expect(formatDate('not-a-date', locale: 'en_US'), 'not-a-date');
  });
}
