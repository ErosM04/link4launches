import 'package:intl/intl.dart';

/// Parses an API timestamp and converts it to the device time zone.
///
/// Returns `null` when [timestamp] is not a valid ISO-8601 date.
DateTime? parseApiTimestamp(String timestamp) {
  return DateTime.tryParse(timestamp)?.toLocal();
}

/// Formats an API timestamp as a localized date.
String formatDate(String timestamp, {required String locale}) {
  final date = parseApiTimestamp(timestamp);
  return date == null ? timestamp : formatLocalDate(date, locale);
}

/// Formats an API timestamp as a localized time.
String formatTime(String timestamp, {required String locale}) {
  final date = parseApiTimestamp(timestamp);
  return date == null ? '' : formatLocalTime(date, locale);
}

/// Formats a local [date] using the date order of [locale].
String formatLocalDate(DateTime date, String locale) =>
    DateFormat.yMd(locale).format(date);

/// Formats a local [date] using the 12/24-hour convention of [locale].
String formatLocalTime(DateTime date, String locale) =>
    DateFormat.jm(locale).format(date);
