/// Shared input-validation helpers for user-entered numeric fields.
///
/// The core rule: an *empty* field means "clear / skip" (returns `value = null`
/// with `ok = true`), while an *unparseable* or *out-of-range* value is an
/// error. This keeps a simple typo from silently wiping previously stored data.
library;

/// Result of parsing a user-entered numeric field.
typedef ParsedNumber = ({bool ok, double? value, String? error});

/// Parses [text], treating empty input as `(ok: true, value: null)` and any
/// unparseable/out-of-range value as `(ok: false, error: …)`.
ParsedNumber parseBoundedNumber(
  String text, {
  required String label,
  required double min,
  required double max,
}) {
  final trimmed = text.trim().replaceAll(',', '.');
  if (trimmed.isEmpty) return (ok: true, value: null, error: null);
  final value = double.tryParse(trimmed);
  if (value == null || value < min || value > max) {
    return (
      ok: false,
      value: null,
      error: '$label harus di antara ${_fmt(min)} dan ${_fmt(max)}.',
    );
  }
  return (ok: true, value: value, error: null);
}

String _fmt(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toString();

/// Reasonable bounds for body metrics (kg / cm).
const double minWeightKg = 20, maxWeightKg = 300;
const double minHeightCm = 80, maxHeightCm = 250;
const double minWaistCm = 30, maxWaistCm = 300;
