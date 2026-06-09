// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  final MobileScannerController controller = MobileScannerController();
  bool _hasScanned = false;

  void _handleBarcode(final BarcodeCapture capture) {
    if (_hasScanned) {
      return;
    }

    final barcode = capture.barcodes.first;
    final rawValue = barcode.rawValue;

    if (rawValue != null) {
      try {
        final parsed = jsonDecode(rawValue) as Map<String, String>;

        if (parsed.containsKey('pairingToken') &&
            parsed.containsKey('deviceName') &&
            parsed.containsKey('publicKeyBase64')) {
          _hasScanned = true;
          controller.stop();
          Navigator.of(context).pop({
            'pairingToken': parsed['pairingToken'],
            'deviceName': parsed['deviceName'],
            'publicKeyBase64': parsed['publicKeyBase64'],
          });
        } else {
          debugPrint('❌ Invalid QR format: missing keys');
        }
      } catch (e) {
        debugPrint('❌ Failed to decode QR: $e');
      }
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Scan QR Code')),
    body: MobileScanner(controller: controller, onDetect: _handleBarcode),
  );
}
