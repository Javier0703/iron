/// UTC millisecond clock abstraction for deterministic testing and zero-drift sync timestamps.
abstract interface class IronClock {
  DateTime nowUtc();
  int nowUtcMs();
}

/// Production UTC clock returning `DateTime.now().toUtc()` truncated to epoch milliseconds.
final class SystemIronClock implements IronClock {
  const SystemIronClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();

  @override
  int nowUtcMs() => DateTime.now().toUtc().millisecondsSinceEpoch;
}

final RegExp _strictRfc3339MilliRx = RegExp(
  r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z$',
);

/// Returns true if [raw] matches exact 3-digit millisecond UTC `YYYY-MM-DDTHH:MM:SS.SSSZ`.
bool isValidRfc3339Milli(String raw) => _strictRfc3339MilliRx.hasMatch(raw);

/// Formats [epochMs] as exact 3-digit millisecond UTC ISO-8601 (`YYYY-MM-DDTHH:MM:SS.SSSZ`).
String formatRfc3339Milli(int epochMs) {
  final dt = DateTime.fromMillisecondsSinceEpoch(epochMs, isUtc: true);
  final year = dt.year.toString().padLeft(4, '0');
  final month = dt.month.toString().padLeft(2, '0');
  final day = dt.day.toString().padLeft(2, '0');
  final hour = dt.hour.toString().padLeft(2, '0');
  final minute = dt.minute.toString().padLeft(2, '0');
  final second = dt.second.toString().padLeft(2, '0');
  final milli = dt.millisecond.toString().padLeft(3, '0');
  return '$year-$month-${day}T$hour:$minute:$second.${milli}Z';
}

/// Parses a UTC ISO-8601 cursor string and returns exact UTC epoch milliseconds.
int parseRfc3339MilliToEpochMs(String raw) {
  final trimmed = raw.trim();
  if (!_strictRfc3339MilliRx.hasMatch(trimmed)) {
    throw FormatException('Expected RFC3339Milli UTC timestamp, got: $raw');
  }
  return DateTime.parse(trimmed).toUtc().millisecondsSinceEpoch;
}

/// Formats [dt] as UTC calendar date `YYYY-MM-DD`.
String formatIsoDateUtc(DateTime dt) {
  final utc = dt.toUtc();
  final year = utc.year.toString().padLeft(4, '0');
  final month = utc.month.toString().padLeft(2, '0');
  final day = utc.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
