import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key});

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen> {
  final MobileScannerController controller = MobileScannerController();
  bool _scanned = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _handleBarcode(BarcodeCapture capture) {
    if (_scanned) return;

    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null) return;

    try {
      final Map<String, dynamic> data = jsonDecode(code);
      final token = data['token'];
      final deviceName = data['deviceName'];

      if (token is String && deviceName is String) {
        _scanned = true;
        Navigator.of(context).pop({
          'token': token,
          'deviceName': deviceName,
        });
      } else {
        _showError("Invalid QR format");
      }
    } catch (e) {
      _showError("Failed to read QR code");
    }
  }

  void _showError(String message) {
    if (!_scanned) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan Partner's QR Code")),
      body: MobileScanner(
        controller: controller,
        onDetect: _handleBarcode,
      ),
    );
  }
}
