import UIKit
import Flutter
import GoogleMaps
import Security

@main
@objc class AppDelegate: FlutterAppDelegate {

    // MARK: - Secret Retrieval

    private func getSecret(key: String) -> String? {
        #if DEBUG
        // In debug mode, check environment variables
        if let value = ProcessInfo.processInfo.environment[key] {
            print("DEBUG: Found secret for \(key) in environment variables")
            return value
        }
        print("DEBUG: No environment variable found for \(key)")
        print("DEBUG: Available environment variables: \(ProcessInfo.processInfo.environment.keys)")
        #endif

        #if PRODUCTION
        // In production, use Keychain
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecAttrService as String: "com.saferyes.healthyconsent",
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        if status == errSecSuccess,
           let data = result as? Data,
           let secret = String(data: data, encoding: .utf8) {
            #if DEBUG
            print("DEBUG: Found secret for \(key) in keychain")
            #endif
            return secret
        }

        #if DEBUG
        print("DEBUG: Secret not found for \(key) in keychain. Status: \(status)")
        #endif
        return nil
        #else
        return nil
        #endif
    }

    private func storeSecretInKeychain(key: String, value: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecAttrService as String: "com.saferyes.healthyconsent",
            kSecValueData as String: value.data(using: .utf8)!,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]

        // First delete any existing item
        SecItemDelete(query as CFDictionary)

        let status = SecItemAdd(query as CFDictionary, nil)
        if status == errSecSuccess {
            print("Successfully stored secret for key: \(key)")
            return true
        } else {
            print("Failed to store secret for key: \(key), status: \(status)")
            return false
        }
    }

    private func clearKeychain() -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.saferyes.healthyconsent"
        ]

        let status = SecItemDelete(query as CFDictionary)
        if status == errSecSuccess {
            print("Successfully cleared keychain")
            return true
        } else {
            print("Failed to clear keychain, status: \(status)")
            return false
        }
    }

    // MARK: - App Launch

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        print("DEBUG: Starting application initialization")

        // Try to get API key from secrets
        if let apiKey = getSecret(key: "GOOGLE_MAPS_API_KEY") {
            print("DEBUG: Attempting to initialize Google Maps with API key")
            GMSServices.provideAPIKey(apiKey)
            #if DEBUG
            print("DEBUG: Successfully initialized Google Maps with API key")
            #endif
        } else {
            print("ERROR: Failed to get GOOGLE_MAPS_API_KEY")
            #if DEBUG
            print("DEBUG: Available environment variables: \(ProcessInfo.processInfo.environment.keys)")
            #endif
        }

        GeneratedPluginRegistrant.register(with: self)

        let controller = window?.rootViewController as! FlutterViewController
        let channel = FlutterMethodChannel(
            name: "com.saferyes.healthyconsent/secrets",
            binaryMessenger: controller.binaryMessenger
        )

        channel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
            guard let self = self else { return }

            switch call.method {
            case "getSecret":
                if let args = call.arguments as? [String: Any],
                   let key = args["key"] as? String {
                    print("DEBUG: Flutter requested secret for key: \(key)")
                    if let value = self.getSecret(key: key) {
                        result(value)
                    } else {
                        print("ERROR: Secret not found for key: \(key)")
                        result(FlutterError(
                            code: "UNKNOWN_KEY",
                            message: "Secret not found for key: \(key)",
                            details: nil
                        ))
                    }
                } else {
                    print("ERROR: Invalid arguments for getSecret")
                    result(FlutterError(
                        code: "INVALID_ARGUMENTS",
                        message: "Invalid arguments provided for getSecret",
                        details: nil
                    ))
                }

            case "initGoogleMaps":
                if let args = call.arguments as? [String: Any],
                   let apiKey = args["GOOGLE_MAPS_API_KEY"] as? String {
                    GMSServices.provideAPIKey(apiKey)
                    result("Google Maps API key provided")
                } else {
                    print("ERROR: Missing or invalid GOOGLE_MAPS_API_KEY in initGoogleMaps call")
                    result(FlutterError(
                        code: "INVALID_ARGUMENTS",
                        message: "Missing or invalid GOOGLE_MAPS_API_KEY",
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
