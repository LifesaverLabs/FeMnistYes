import UIKit
import Flutter
import GoogleMaps
import Security

@main
@objc class AppDelegate: FlutterAppDelegate {
    private func getSecretFromKeychain(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess,
           let data = result as? Data,
           let secret = String(data: data, encoding: .utf8) {
            return secret
        }
        return nil
    }
    
    private func storeSecretInKeychain(key: String, value: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: value.data(using: .utf8)!,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]
        
        // First try to delete any existing item
        SecItemDelete(query as CFDictionary)
        
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    private func clearKeychain() -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess
    }
    
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // Initialize Google Maps with API key from keychain
        if let apiKey = getSecretFromKeychain(key: "GOOGLE_MAPS_API_KEY") {
            GMSServices.provideAPIKey(apiKey)
        } else {
            print("Warning: GOOGLE_MAPS_API_KEY not found in keychain")
        }
        
        GeneratedPluginRegistrant.register(with: self)

        let controller: FlutterViewController = window?.rootViewController as! FlutterViewController
        let channel = FlutterMethodChannel(
            name: "com.saferyes.healthyconsent/secrets",
            binaryMessenger: controller.binaryMessenger
        )

        channel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
            switch call.method {
            case "getSecret":
                if let args = call.arguments as? [String: Any],
                  let key = args["key"] as? String {
                    if let value = self.getSecretFromKeychain(key: key) {
                        result(value)
                    } else {
                        result(FlutterError(
                            code: "UNKNOWN_KEY",
                            message: "Secret not found in keychain",
                            details: nil
                        ))
                    }
                } else {
                    result(FlutterError(
                        code: "INVALID_ARGUMENTS",
                        message: "Invalid arguments provided",
                        details: nil
                    ))
                }
                
            case "storeSecret":
                if let args = call.arguments as? [String: Any],
                  let key = args["key"] as? String,
                  let value = args["value"] as? String {
                    if self.storeSecretInKeychain(key: key, value: value) {
                        result(true)
                    } else {
                        result(FlutterError(
                            code: "STORAGE_ERROR",
                            message: "Failed to store secret in keychain",
                            details: nil
                        ))
                    }
                } else {
                    result(FlutterError(
                        code: "INVALID_ARGUMENTS",
                        message: "Invalid arguments provided",
                        details: nil
                    ))
                }
                
            case "clearSecrets":
                if self.clearKeychain() {
                    result(true)
                } else {
                    result(FlutterError(
                        code: "CLEAR_ERROR",
                        message: "Failed to clear keychain",
                        details: nil
                    ))
                }
                
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}
