// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import AVFoundation
import Flutter
import Foundation

/// Configures the audio session so on-device safeword listening keeps running
/// while a session is active and the app is backgrounded.
///
/// iOS keeps a recording app alive in the background when (a) the `audio`
/// UIBackgroundMode is declared (see Info.plist) and (b) an active
/// `playAndRecord` session is running — which the `record` plugin establishes
/// when it starts capturing. This handler additionally sets the category to a
/// background- and Bluetooth-friendly configuration with `.mixWithOthers`, so it
/// coexists with the mic pipeline rather than fighting it. It never force-
/// activates/deactivates the session (the `record` plugin owns activation), so
/// it can't interrupt a live recording.
///
/// NOTE: iOS does not permit an app to bring itself to the foreground. The
/// front-and-center reaction to a backgrounded safeword is delivered as a
/// time-sensitive local notification from Dart (see PlatformSessionForegroundService).
public class SessionAudioPlugin: NSObject, FlutterPlugin {
  private static let channelName = "com.saferyes/session_service"

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName, binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(SessionAudioPlugin(), channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "start":
      configureCategory()
      result(nil)
    case "stop":
      // The `record` plugin deactivates its own session when capture stops;
      // nothing to tear down here.
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func configureCategory() {
    do {
      try AVAudioSession.sharedInstance().setCategory(
        .playAndRecord,
        mode: .default,
        options: [.mixWithOthers, .allowBluetooth, .allowBluetoothA2DP, .defaultToSpeaker])
    } catch {
      // Non-fatal: fall back to whatever category the mic pipeline sets.
    }
  }
}
