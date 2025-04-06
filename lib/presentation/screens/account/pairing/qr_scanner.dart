import 'package:flutter/material.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class QRScanPairingScreen extends StatefulWidget {
  @override
  _QRScanPairingScreenState createState() => _QRScanPairingScreenState();
}

class _QRScanPairingScreenState extends State<QRScanPairingScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  bool scanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Scan QR to Pair")),
      body: QRView(
        key: qrKey,
        onQRViewCreated: (ctrl) {
          controller = ctrl;
          controller!.scannedDataStream.listen((scanData) {
            if (!scanned) {
              scanned = true;
              fetchPairingInfo(scanData.code);
            }
          });
        },
      ),
    );
  }

  Future<void> fetchPairingInfo(String token) async {
    final response = await http.get(
      Uri.parse("https://yourserver.com/pairing/$token"),
    );

    if (response.statusCode == 200) {
      final pairingData = jsonDecode(response.body);
      print("Got pairing data: $pairingData");
      // TODO: proceed to verify public key, and Bluetooth pairing
    } else {
      print("Pairing not found or expired.");
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }
}