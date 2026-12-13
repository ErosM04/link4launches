/// Formats an ISO-8601 timestamp like `2023-08-24T06:47:59Z`
/// into `24 / 08 / 2023`.
String formatDate(String timestamp) {
  final date = timestamp.split('T').first.split('-').reversed.join(' / ');
  return date.trim();
}

/// Formats an ISO-8601 timestamp like `2023-08-24T06:47:59Z`
/// into `06 : 47`.
String formatTime(String timestamp) {
  final parts = timestamp.split('T');
  if (parts.length < 2) return '';
  final time = parts[1].split(':').take(2).join(' : ');
  return time.trim();
}
