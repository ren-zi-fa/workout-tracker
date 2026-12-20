import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    guard
      let registrar = engineBridge.pluginRegistry.registrar(
        forPlugin: "MyWorkoutInstagramStories"
      )
    else { return }

    let channel = FlutterMethodChannel(
      name: "myworkout/instagram_stories",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "shareToStory" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard
        let args = call.arguments as? [String: Any],
        let imagePath = args["imagePath"] as? String
      else {
        result(false)
        return
      }
      result(self?.shareToInstagramStory(imagePath: imagePath) ?? false)
    }
  }

  /// Hands the image at `imagePath` to the Instagram Stories composer via the
  /// `instagram-stories://share` URL scheme. Returns true when launched.
  private func shareToInstagramStory(imagePath: String) -> Bool {
    guard let url = URL(string: "instagram-stories://share") else { return false }
    guard UIApplication.shared.canOpenURL(url) else { return false }
    guard let image = UIImage(contentsOfFile: imagePath) else { return false }

    let pasteboardItems: [[String: Any]] = [
      ["com.instagram.sharedSticker.backgroundImage": image]
    ]
    UIPasteboard.general.setItems(
      pasteboardItems,
      options: [.expirationDate: Date().addingTimeInterval(5 * 60)]
    )
    UIApplication.shared.open(url, options: [:], completionHandler: nil)
    return true
  }
}
