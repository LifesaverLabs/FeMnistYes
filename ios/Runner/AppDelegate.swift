import UIKit
import Flutter
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GMSServices.provideAPIKey("AIzaSyCYXcgz1LGLphtMN07m3kE_Z_UhJVBzi44")
        GeneratedPluginRegistrant.register(with: self)

        let controller: FlutterViewController = window?.rootViewController as! FlutterViewController
        let channel = FlutterMethodChannel(
            name: "com.saferyes.healthyconsent/secrets",
            binaryMessenger: controller.binaryMessenger
        )

        channel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
            if call.method == "getSecret" {
                // Extract the key name passed from Dart
                if let args = call.arguments as? [String: Any],
                   let key = args["key"] as? String,
                   let value = Bundle.main.infoDictionary?[key] as? String {
                    result(value)
                } else {
                    result(FlutterError(
                        code: "UNKNOWN_KEY",
                        message: "Secret not found or invalid arguments",
                        details: nil
                    ))
                }
            } else {
                result(FlutterMethodNotImplemented)
            }
        }

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}
