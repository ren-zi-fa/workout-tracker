import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'instagram_stories.dart';

/// Renders the share card to a PNG and dispatches it to a share target.
class ShareService {
  ShareService._();

  static final ShareService instance = ShareService._();

  /// Captures the widget subtree behind [boundaryKey] as PNG bytes.
  ///
  /// The card is laid out at a logical 9:16 size and rendered at
  /// [pixelRatio] (default 3x) so the resulting image is high-resolution
  /// (1080×1920) for Instagram Stories.
  Future<Uint8List> capturePng(
    GlobalKey boundaryKey, {
    double pixelRatio = 3.0,
  }) async {
    final renderObject = boundaryKey.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) {
      throw StateError('Kartu share belum siap untuk dirender.');
    }
    final image = await renderObject.toImage(pixelRatio: pixelRatio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) {
        throw StateError('Gagal menyandikan gambar share.');
      }
      return data.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  Future<File> _writePng(Uint8List bytes, String name) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  /// Opens the Instagram Stories composer. Throws [ShareUnavailableException]
  /// when Instagram is not installed.
  Future<void> shareToInstagramStory(Uint8List bytes) async {
    final file = await _writePng(bytes, 'myworkout_story.png');
    final launched = await InstagramStories.share(file.path);
    if (!launched) {
      throw const ShareUnavailableException(
        'Instagram tidak terpasang atau tidak mendukung fitur Stories.',
      );
    }
  }

  /// Shares the image + caption through the native share sheet (WhatsApp and
  /// any other app).
  Future<void> shareGeneric(Uint8List bytes, String caption) async {
    final file = await _writePng(bytes, 'myworkout_share.png');
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text: caption,
        subject: 'Latihan Saya',
        title: 'Bagikan Latihan',
      ),
    );
  }

  /// Saves the image to the device gallery.
  Future<void> saveToGallery(Uint8List bytes) async {
    await Gal.putImageBytes(
      bytes,
      name: 'myworkout_${DateTime.now().millisecondsSinceEpoch}',
    );
  }
}

/// Thrown when a share target cannot be used (e.g. Instagram missing).
class ShareUnavailableException implements Exception {
  final String message;

  const ShareUnavailableException(this.message);

  @override
  String toString() => message;
}
