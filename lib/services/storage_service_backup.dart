part of 'storage_service.dart';

/// Exports every persisted key/value as a typed, JSON-safe list of entries.
///
/// Each entry records the original value type so [importEntriesInto] can
/// restore it losslessly (SharedPreferences is type-agnostic at the raw API
/// level, so an explicit tag is required to distinguish int/double/bool/string).
List<Map<String, dynamic>> exportPrefsEntries(SharedPreferences prefs) {
  final entries = <Map<String, dynamic>>[];
  for (final key in prefs.getKeys()) {
    entries.add(encodeBackupEntry(key, prefs.get(key)));
  }
  return entries;
}

/// Encodes a single prefs value into a typed backup entry.
Map<String, dynamic> encodeBackupEntry(String key, Object? value) {
  if (value is String) return {'key': key, 'type': 'string', 'value': value};
  if (value is int) return {'key': key, 'type': 'int', 'value': value};
  if (value is double) return {'key': key, 'type': 'double', 'value': value};
  if (value is bool) return {'key': key, 'type': 'bool', 'value': value};
  if (value is List<String>) {
    return {'key': key, 'type': 'stringList', 'value': value};
  }
  // Unknown type — fall back to a best-effort string representation.
  return {'key': key, 'type': 'string', 'value': value.toString()};
}

/// Validates a raw backup entry into a typed, normalized value, throwing a
/// [FormatException] with a user-facing message when the entry is malformed.
///
/// This is the safety gate that lets [importEntriesInto] and [replaceAllIn]
/// fail *before* any data is written, so a corrupt backup can never partially
/// overwrite the user's data.
({String key, String type, Object value}) validateBackupEntry(
  Map<String, dynamic> entry,
) {
  final key = entry['key'];
  if (key is! String || key.isEmpty) {
    throw const FormatException(
      'Entri cadangan tidak memiliki kunci yang valid.',
    );
  }
  final value = entry['value'];
  switch (entry['type']) {
    case 'int':
      if (value is! num) {
        throw const FormatException('Nilai cadangan tidak valid.');
      }
      return (key: key, type: 'int', value: value.toInt());
    case 'double':
      if (value is! num) {
        throw const FormatException('Nilai cadangan tidak valid.');
      }
      return (key: key, type: 'double', value: value.toDouble());
    case 'bool':
      if (value is! bool) {
        throw const FormatException('Nilai cadangan tidak valid.');
      }
      return (key: key, type: 'bool', value: value);
    case 'stringList':
      if (value is! List || value.any((e) => e is! String)) {
        throw const FormatException('Nilai cadangan tidak valid.');
      }
      return (key: key, type: 'stringList', value: List<String>.from(value));
    case 'string':
      if (value is! String) {
        throw const FormatException('Nilai cadangan tidak valid.');
      }
      return (key: key, type: 'string', value: value);
    default:
      // Unknown types degrade to a string representation (backward compatible
      // with backups produced by older versions).
      return (key: key, type: 'string', value: value.toString());
  }
}

Future<void> writeBackupEntry(
  SharedPreferences prefs,
  String key,
  String type,
  Object value,
) async {
  switch (type) {
    case 'int':
      await prefs.setInt(key, value as int);
      break;
    case 'double':
      await prefs.setDouble(key, value as double);
      break;
    case 'bool':
      await prefs.setBool(key, value as bool);
      break;
    case 'stringList':
      await prefs.setStringList(key, (value as List).cast<String>());
      break;
    default:
      await prefs.setString(key, value.toString());
      break;
  }
}

/// Writes the given typed entries into storage.
///
/// Every entry is validated up front so the write is all-or-nothing: a
/// malformed entry causes a [FormatException] before any value is written.
Future<void> importEntriesInto(
  SharedPreferences prefs,
  List<Map<String, dynamic>> entries,
) async {
  final validated = entries.map(validateBackupEntry).toList();
  for (final entry in validated) {
    await writeBackupEntry(prefs, entry.key, entry.type, entry.value);
  }
}

/// Replaces the entire persisted state with [entries] (validate, then clear,
/// then write), so a corrupt backup never wipes existing data.
Future<void> replaceAllIn(
  SharedPreferences prefs,
  List<Map<String, dynamic>> entries,
) async {
  final validated = entries.map(validateBackupEntry).toList();
  await prefs.clear();
  for (final entry in validated) {
    await writeBackupEntry(prefs, entry.key, entry.type, entry.value);
  }
}

/// Estimated size (in bytes) of all data currently persisted by the app.
///
/// Walks every key in SharedPreferences and sums the UTF-8 byte length of
/// string values plus fixed sizes for primitives, so it reflects the actual
/// app data footprint without needing platform file access.
int estimateDataSizeBytes(SharedPreferences prefs) {
  var bytes = 0;
  for (final key in prefs.getKeys()) {
    final value = prefs.get(key);
    if (value == null) continue;
    if (value is String) {
      bytes += utf8.encode(value).length;
    } else if (value is int) {
      bytes += 8;
    } else if (value is double) {
      bytes += 8;
    } else if (value is bool) {
      bytes += 1;
    } else if (value is List<String>) {
      for (final item in value) {
        bytes += utf8.encode(item).length;
      }
    }
  }
  return bytes;
}
