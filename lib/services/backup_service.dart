import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';

import 'storage_service.dart';

/// A single decoded backup document ready to be applied to storage.
class BackupDocument {
  const BackupDocument({
    required this.entries,
    this.exportedAt,
  });

  /// Typed key/value entries restored via [StorageService.importEntries].
  final List<Map<String, dynamic>> entries;

  /// When the backup was created (informational only).
  final DateTime? exportedAt;
}

/// Creates, compresses, saves and reads backup files.
///
/// A backup is a standard `.zip` archive containing a single `backup.json`
/// file that captures every entry currently stored in [StorageService]. ZIP
/// (deflate) keeps the file small while remaining openable with any archive
/// tool.
class BackupService {
  BackupService._();

  static final BackupService instance = BackupService._();

  static const String _appId = 'myworkout';
  static const int _schemaVersion = 1;

  /// Name of the JSON file stored inside the backup archive.
  static const String _payloadName = 'backup.json';

  /// File extension (without dot) used for backup files.
  static const String extension = 'zip';

  /// Builds the zip-compressed backup bytes for the current data.
  Future<Uint8List> buildBackup() async {
    final doc = <String, dynamic>{
      'app': _appId,
      'schema': _schemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'entries': StorageService.instance.exportAll(),
    };
    final json = jsonEncode(doc);
    final archive = Archive()..add(ArchiveFile.string(_payloadName, json));
    return ZipEncoder().encodeBytes(archive);
  }

  /// Opens a save dialog and writes a compressed backup, returning the chosen
  /// file name (or null when the user cancels).
  Future<String?> saveBackup() async {
    final bytes = await buildBackup();
    final fileName = 'myworkout-backup-${_timestamp()}.$extension';
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: 'application/zip',
      dialogTitle: 'Simpan cadangan data',
    );
    return uri == null ? null : fileName;
  }

  /// Opens a picker dialog and reads the selected backup, returning the decoded
  /// document (or null when the user cancels).
  Future<BackupDocument?> pickBackup() async {
    final result = await FilePicker.pickFiles(
      dialogTitle: 'Pilih file cadangan',
      type: FileType.custom,
      allowedExtensions: const [extension, 'json'],
    );
    if (result.isEmpty) return null;
    final bytes = await result.single.readAsBytes();
    return decodeBackup(bytes);
  }

  /// Decodes and validates raw backup bytes (zip or plain JSON).
  ///
  /// Throws [FormatException] with a user-facing message when the data is not
  /// a valid MyWorkout backup.
  BackupDocument decodeBackup(Uint8List bytes) {
    return _decodeJson(_extractJson(bytes));
  }

  /// Extracts the JSON payload from a zip archive, falling back to a plain
  /// JSON body when the data is not a zip.
  String _extractJson(Uint8List bytes) {
    try {
      // Our own backups are zip archives containing backup.json.
      final archive = ZipDecoder().decodeBytes(bytes);
      for (final file in archive.files) {
        if (file.name == _payloadName) {
          final data = file.readBytes();
          if (data != null) return utf8.decode(data);
        }
      }
      // It's a zip, but not one of ours.
      throw const FormatException(
        'Arsip tidak berisi data cadangan MyWorkout.',
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      // Fall back to a plain (uncompressed) JSON body for convenience.
      return utf8.decode(bytes, allowMalformed: true);
    }
  }

  BackupDocument _decodeJson(String text) {
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } catch (_) {
      throw const FormatException(
        'File bukan cadangan MyWorkout yang valid.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Format cadangan tidak dikenali.');
    }

    final app = decoded['app'];
    if (app != _appId) {
      throw const FormatException(
        'File ini bukan cadangan data MyWorkout.',
      );
    }

    final entriesRaw = decoded['entries'];
    if (entriesRaw is! List) {
      throw const FormatException('Data cadangan tidak lengkap.');
    }

    final entries = entriesRaw
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    if (entries.isEmpty) {
      throw const FormatException('Data cadangan kosong.');
    }

    final exportedAt = DateTime.tryParse(decoded['exportedAt'] as String? ?? '');

    return BackupDocument(entries: entries, exportedAt: exportedAt);
  }

  /// Compact timestamp for file names, e.g. "20261219-1430".
  String _timestamp() {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${now.year}${two(now.month)}${two(now.day)}'
        '-${two(now.hour)}${two(now.minute)}';
  }
}
