import 'package:flutter/services.dart';

/// Thin wrapper around the platform channel that hands an image off to
/// Instagram Stories.
///
/// Instagram (unlike the generic share sheet) requires a dedicated intent on
/// Android (`com.instagram.share.ADD_TO_STORY`) and the `instagram-stories`
/// URL scheme on iOS, so this is implemented natively in `MainActivity.kt`
/// and `AppDelegate.swift`.
class InstagramStories {
  InstagramStories._();

  static const MethodChannel _channel =
      MethodChannel('myworkout/instagram_stories');

  /// Opens the Instagram Stories composer with [imagePath] as the background
  /// image. Returns `true` when Instagram was launched, `false` otherwise
  /// (e.g. Instagram is not installed, or the platform is unsupported).
  static Future<bool> share(String imagePath) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'shareToStory',
        {'imagePath': imagePath},
      );
      return result ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
