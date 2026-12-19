/// Lightweight date formatting helpers (no external dependencies).
library;

const List<String> _weekdays = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const List<String> _weekdaysShort = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

const List<String> _months = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const List<String> _monthsShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Normalize a [DateTime] to midnight of the same local day.
/// Used as a stable map key / comparison value.
DateTime normalizeDay(DateTime d) => DateTime(d.year, d.month, d.day);

String weekdayName(DateTime d, {bool short = false}) =>
    (short ? _weekdaysShort : _weekdays)[d.weekday - 1];

String monthName(DateTime d, {bool short = false}) =>
    (short ? _monthsShort : _months)[d.month - 1];

/// e.g. "Friday, Dec 18"
String formatDateLong(DateTime d) =>
    '${weekdayName(d)}, ${monthName(d, short: true)} ${d.day}';

/// e.g. "Dec 18"
String formatDay(DateTime d) => '${monthName(d, short: true)} ${d.day}';

/// e.g. "18 Dec 2026"
String formatDayFull(DateTime d) => '${d.day} ${monthName(d, short: true)} ${d.year}';

/// e.g. "Friday"
String formatWeekday(DateTime d) => weekdayName(d);

/// Human-readable total duration, e.g. "45 dtk", "12 mnt", "1 jam 20 mnt".
String formatDuration(int totalSeconds) {
  if (totalSeconds < 60) return '$totalSeconds dtk';
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  if (hours == 0) return '$minutes mnt';
  if (minutes == 0) return '$hours jam';
  return '$hours jam $minutes mnt';
}

/// Time-of-day greeting.
String greetingForHour(int hour) {
  if (hour < 5) return 'Selamat malam';
  if (hour < 12) return 'Selamat pagi';
  if (hour < 17) return 'Selamat siang';
  if (hour < 21) return 'Selamat sore';
  return 'Selamat malam';
}

/// Trim a trailing ".0" from a numeric value, e.g. 72.0 -> "72", 72.5 -> "72.5".
String trimTrailingZero(double value) {
  var s = value.toString();
  if (s.contains('.')) {
    s = s.replaceAll(RegExp(r'0+$'), '');
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  }
  return s;
}

/// Human-readable byte size, e.g. 512 -> "512 B", 12800 -> "12.5 KB".
String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const kb = 1024;
  const mb = 1024 * 1024;
  const gb = 1024 * 1024 * 1024;
  if (bytes < mb) return '${trimTrailingZero(_toFixed1(bytes / kb))} KB';
  if (bytes < gb) return '${trimTrailingZero(_toFixed1(bytes / mb))} MB';
  return '${trimTrailingZero(_toFixed1(bytes / gb))} GB';
}

double _toFixed1(double value) => double.parse(value.toStringAsFixed(1));

/// Format minutes-since-midnight as "HH:mm", e.g. 450 -> "07:30".
String formatTimeOfDay(int minutes) {
  final h = (minutes ~/ 60).toString().padLeft(2, '0');
  final m = (minutes % 60).toString().padLeft(2, '0');
  return '$h:$m';
}
