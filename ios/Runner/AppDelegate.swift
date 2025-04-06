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

        print("MY_SECRET_API_KEY:", ProcessInfo.processInfo.environment["MY_SECRET_API_KEY"] ?? "Not found")

        channel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
            if call.method == "getSecret" {
                if let args = call.arguments as? [String: Any],
                  let key = args["key"] as? String,
                  let value = ProcessInfo.processInfo.environment[key] {
                    result(value)
                } else {
                    result(FlutterError(
                        code: "UNKNOWN_KEY",
                        message: "Secret not found or invalid arguments",
                        details: nil
                    ))
                    print("Process env keys: \(ProcessInfo.processInfo.environment.keys)")
                }
            } else {
                result(FlutterMethodNotImplemented)
            }
        }

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}
