// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import Flutter
import Foundation
import HealthKit

/// Reads the user's clinical **lab result** records from Apple Health (HealthKit
/// Health Records / clinical records) and hands the raw FHIR JSON back to Dart,
/// which identifies the STD tests and classifies results (FhirStiParser).
///
/// Clinical records are read-only and surface FHIR resources the user has synced
/// from a connected provider. Nothing is written; the data is processed
/// on-device and never leaves the phone.
///
/// Channel `app.saferyes/health_records`:
/// - `isAvailable`        → Bool (HealthKit + clinical records available)
/// - `requestAuthorization` → Bool (read access granted)
/// - `readStiResults`    → [String] (FHIR JSON for every lab record on file)
public class HealthRecordsPlugin: NSObject, FlutterPlugin {
  private static let channelName = "app.saferyes/health_records"
  private let store = HKHealthStore()

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName, binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(HealthRecordsPlugin(), channel: channel)
  }

  private var labResultType: HKClinicalType? {
    HKObjectType.clinicalType(forIdentifier: .labResultRecord)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isAvailable":
      result(HKHealthStore.isHealthDataAvailable() && labResultType != nil)
    case "requestAuthorization":
      requestAuthorization(result: result)
    case "readStiResults":
      readLabRecords(result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func requestAuthorization(result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable(), let type = labResultType else {
      result(false)
      return
    }
    // Clinical records are read-only: request read access, share nothing.
    store.requestAuthorization(toShare: nil, read: [type]) { granted, _ in
      DispatchQueue.main.async { result(granted) }
    }
  }

  private func readLabRecords(result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable(), let type = labResultType else {
      result([String]())
      return
    }
    let query = HKSampleQuery(
      sampleType: type,
      predicate: nil,
      limit: HKObjectQueryNoLimit,
      sortDescriptors: nil
    ) { _, samples, _ in
      var fhir: [String] = []
      for case let record as HKClinicalRecord in samples ?? [] {
        if let data = record.fhirResource?.data,
          let json = String(data: data, encoding: .utf8) {
          fhir.append(json)
        }
      }
      DispatchQueue.main.async { result(fhir) }
    }
    store.execute(query)
  }
}
