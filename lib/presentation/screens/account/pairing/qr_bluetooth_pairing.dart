import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class QRCodePairingScreen extends StatefulWidget {
  @override
  _QRCodePairingScreenState createState() => _QRCodePairingScreenState();
}

class _QRCodePairingScreenState extends State<QRCodePairingScreen> {
  String? qrData;

  @override
  void initState() {
    super.initState();
    generatePairingInfo();
  }

  Future<void> generatePairingInfo() async {
    final token = Uuid().v4();
    final publicKey = await loadOrGeneratePublicKey(); // Replace with real key logic

    final pairingPayload = {
      "deviceId": "DEVICE_ID_HERE", // Get from device info
      "publicKey": publicKey,
      "timestamp": DateTime.now().millisecondsSinceEpoch ~/ 1000,
      "oneTimeToken": token,
    };

    // Send to server
    final response = await http.post(
      Uri.parse("https://yourserver.com/pairing"),
      body: jsonEncode(pairingPayload),
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode == 200) {
      setState(() {
        qrData = token;
      });
    } else {
      // Handle error
      print("Failed to upload pairing data");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Show QR to Pair")),
      body: Center(
        child: qrData == null
            ? CircularProgressIndicator()
            : QrImageView(
                data: qrData!,
                version: QrVersions.auto,
                size: 250.0,
              ),
      ),
    );
  }

  Future<String> loadOrGeneratePublicKey() async {
    // TODO: use a real public key. For now:
    return base64Encode(utf8.encode("fake-public-key"));
  }
}
