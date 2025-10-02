import UIKit
import Flutter
import GoogleMaps
import Security
import CoreBluetooth
import Firebase
import AVFoundation

@main
@objc class AppDelegate: FlutterAppDelegate, CBPeripheralManagerDelegate {

  var peripheralManager: CBPeripheralManager?
  var pairingCharacteristic: CBMutableCharacteristic?
  var tokenValue: String = ""

  let serviceUUID = CBUUID(string: "0000feed-0000-1000-8000-00805f9b34fb")
  var notifyCharacteristic: CBMutableCharacteristic?

  var hasAlreadySetupService = false

  var isReadyToAdvertise = false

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

    func startPeripheralMode() {
        isReadyToAdvertise = true
        peripheralManager = CBPeripheralManager(delegate: self, queue: nil)
    }

    func stopPeripheralMode() {
        peripheralManager?.stopAdvertising()
        peripheralManager?.removeAllServices()
        peripheralManager = nil
        hasAlreadySetupService = false
    }

    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        if peripheral.state == .poweredOn && isReadyToAdvertise {
            setupService()
            isReadyToAdvertise = false // prevent re-entry
        } else {
            print("Peripheral not powered on: \(peripheral.state.rawValue)")
        }
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didReceiveWrite requests: [CBATTRequest]) {
        for request in requests {
            if request.characteristic.uuid == serviceUUID {
                if let value = request.value {
                    let receivedString = String(data: value, encoding: .utf8) ?? "<non-UTF8 data>"
                    print("📥 Received data over BLE: \(receivedString)")

                    // You can update the characteristic's value (optional)
                    pairingCharacteristic?.value = value

                    // Respond to the request
                    peripheralManager?.respond(to: request, withResult: .success)
                }
            }
        }
    }

    func setupService() {
        guard !hasAlreadySetupService else {
            print("🛑 setupService already called")
            return
        }
        hasAlreadySetupService = true

        notifyCharacteristic = CBMutableCharacteristic(
            type: serviceUUID,
            properties: [.notify, .write, .read],
            value: nil,
            permissions: [.writeable, .readable]
        )

        let cccd = CBMutableDescriptor(
            type: CBUUID(string: CBUUIDClientCharacteristicConfigurationString),
            value: nil
        )
        notifyCharacteristic?.descriptors = [cccd]

        let service = CBMutableService(type: serviceUUID, primary: true)
        service.characteristics = [notifyCharacteristic!]
        peripheralManager?.add(service)

        let tokenData = tokenValue.data(using: .utf8) ?? Data()
        let advertisementData: [String: Any] = [
            CBAdvertisementDataLocalNameKey: "Safeword Partner",
            CBAdvertisementDataServiceUUIDsKey: [serviceUUID],
            CBAdvertisementDataServiceDataKey: [serviceUUID: tokenData]
        ]

        peripheralManager?.startAdvertising(advertisementData)

        print("🔁 Advertising BLE with service data: \(tokenValue)")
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

        let controller = window?.rootViewController as! FlutterViewController

        // BLE Channel
        let bleChannel = FlutterMethodChannel(name: "ble_cxn_and_advertiser", binaryMessenger: controller.binaryMessenger)
        bleChannel.setMethodCallHandler { [weak self] call, result in
            guard let self = self else { return }

            switch call.method {
            case "startAdvertising":
                if let args = call.arguments as? [String: Any],
                let token = args["pairingToken"] as? String {
                    self.tokenValue = token
                    self.startPeripheralMode()
                    result(nil)
                } else {
                    result(FlutterError(code: "INVALID_ARGUMENT", message: "Missing pairingToken", details: nil))
                }

            case "stopAdvertising":
                self.stopPeripheralMode()
                result(nil)
            
            case "sendDataOverBle":
                if let args = call.arguments as? [String: Any],
                let message = args["message"] as? String {
                    if let characteristic = self.notifyCharacteristic {
                        let data = message.data(using: .utf8)!
                        let success = self.peripheralManager?.updateValue(
                            data,
                            for: characteristic,
                            onSubscribedCentrals: nil
                        ) ?? false

                        print("📤 Sent to Android: \(message), success: \(success)")
                        result(success)
                    } else {
                        result(FlutterError(code: "NO_CHARACTERISTIC", message: "Notify characteristic not initialized", details: nil))
                    }
                } else {
                    result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing message to send", details: nil))
                }

            default:
                result(FlutterMethodNotImplemented)
            }
        }

        // Secret Channel
        let secretChannel = FlutterMethodChannel(
            name: "app.safeword.mobile/secrets",
            binaryMessenger: controller.binaryMessenger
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
            binaryMessenger: controller.binaryMessenger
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
