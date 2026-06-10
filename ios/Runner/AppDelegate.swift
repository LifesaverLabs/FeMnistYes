import UIKit
import Flutter
import GoogleMaps
import Security
import Firebase
import AVFoundation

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
            kSecAttrService as String: "app.safeword.mobile",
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
            kSecAttrService as String: "app.safeword.mobile",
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
            kSecAttrService as String: "app.safeword.mobile"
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

        FirebaseApp.configure()
        GeneratedPluginRegistrant.register(with: self)

        // UIScene lifecycle: window/rootViewController are NOT set during
        // didFinishLaunchingWithOptions anymore. Register our channels via
        // the plugin registry, which is valid in both lifecycles.
        guard let registrar = self.registrar(forPlugin: "SafewordNativeChannels") else {
            print("ERROR: Could not obtain plugin registrar for native channels")
            return super.application(application, didFinishLaunchingWithOptions: launchOptions)
        }
        let messenger = registrar.messenger()

        // Note: Bluetooth pairing (advertising, GATT server, central role) is
        // handled entirely by the bluetooth_low_energy Flutter plugin; no
        // custom BLE code is needed here.

        // Secret Channel
        let secretChannel = FlutterMethodChannel(
            name: "app.safeword.mobile/secrets",
            binaryMessenger: messenger
        )

        secretChannel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
            guard let self = self else { return }

            switch call.method {
            case "getSecret":
                if let args = call.arguments as? [String: Any],
                let key = args["key"] as? String {
                    if let value = self.getSecret(key: key) {
                        result(value)
                    } else {
                        result(FlutterError(
                            code: "UNKNOWN_KEY",
                            message: "Secret not found for key: \(key)",
                            details: nil
                        ))
                    }
                } else {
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

        // Background Audio Channel
        let backgroundAudioChannel = FlutterMethodChannel(
            name: "com.healthyconsent.safeword/background_audio",
            binaryMessenger: messenger
        )

        backgroundAudioChannel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
            guard let self = self else { return }

            switch call.method {
            case "setupIOSBackgroundAudio":
                self.setupIOSBackgroundAudio(result: result)

            case "bringToForeground":
                self.bringToForeground(result: result)

            default:
                result(FlutterMethodNotImplemented)
            }
        }

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    // MARK: - Background Audio

    private func setupIOSBackgroundAudio(result: @escaping FlutterResult) {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
            try audioSession.setActive(true)
            print("✅ iOS background audio session configured")
            result(nil)
        } catch {
            print("❌ Failed to setup iOS background audio: \(error)")
            result(FlutterError(
                code: "AUDIO_SESSION_ERROR",
                message: "Failed to setup background audio: \(error.localizedDescription)",
                details: nil
            ))
        }
    }

    private func bringToForeground(result: @escaping FlutterResult) {
        // On iOS, we can't programmatically bring the app to foreground
        // But we can trigger a local notification that the user can tap
        DispatchQueue.main.async {
            print("🔔 iOS: Requesting foreground via notification (user must tap)")
            // The app should use UNUserNotificationCenter to send a notification
            // This is handled in Flutter via flutter_local_notifications
            result(nil)
        }
    }
}
