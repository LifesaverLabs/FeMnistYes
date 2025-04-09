import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:saferyes/models/partner_profile.dart';
import 'package:saferyes/presentation/widgets/qr_scan.dart';
import 'package:saferyes/service/auth_service.dart';
import 'package:saferyes/service/ecdh_key_service.dart';
import 'package:uuid/uuid.dart';
import 'package:confetti/confetti.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

const MethodChannel _platform = MethodChannel('bluetooth_pairing');

Future<void> setupBluetoothPairingHandler() async {
  if (Platform.isAndroid) {
    const MethodChannel _channel = MethodChannel('bluetooth_pairing');
    await _channel.invokeMethod('setupPairingReceiver');
  } else {
    // iOS doesn't support this; skip it
    print(
      "Bluetooth automated pairing receiver setup not required or possible on iOS.",
    );
  }
}

class BluetoothPairingDialog {
  static Future<void> show(BuildContext context) async {
    return showDialog(
      context: context,
      builder:
          (context) => const Dialog(
            insetPadding: EdgeInsets.all(16.0),
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: BluetoothPairingWidget(),
            ),
          ),
    );
  }
}

class BleConnectionAndAdvertiser {
  static const MethodChannel _channel = MethodChannel('ble_cxn_and_advertiser');

  static Future<void> startAdvertising(
    String pairingToken,
    String deviceName,
  ) async {
    await _channel.invokeMethod('startAdvertising', {
      'pairingToken': pairingToken,
      'deviceName': deviceName,
    });
  }

  static Future<void> stopAdvertising() async {
    await _channel.invokeMethod('stopAdvertising');
  }
}

Future<Map<String, String>?> showQrScannerModal(BuildContext context) async {
  final controller = MobileScannerController();
  bool hasScanned = false;

  return showDialog<Map<String, String>>(
    context: context,
    barrierDismissible: true,
    builder: (context) {
      return AlertDialog(
        title: const Text("Scan Partner's QR Code"),
        content: SizedBox(
          width: 300,
          height: 300,
          child: MobileScanner(
            controller: controller,
            onDetect: (capture) {
              if (hasScanned) return;
              final barcode = capture.barcodes.first;
              final rawValue = barcode.rawValue;

              if (rawValue != null) {
                try {
                  final parsed = jsonDecode(rawValue);
                  if (parsed is Map<String, dynamic> &&
                      parsed.containsKey('pairingToken') &&
                      parsed.containsKey('deviceName') &&
                      parsed.containsKey('publicKeyBase64')) {
                    hasScanned = true;
                    controller.stop();
                    Navigator.of(context).pop({
                      'pairingToken': parsed['pairingToken'],
                      'deviceName': parsed['deviceName'],
                      'publicKeyBase64': parsed['publicKeyBase64'],
                    });
                  }
                } catch (e) {
                  debugPrint("❌ QR scan error: $e");
                }
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              controller.stop();
              Navigator.of(context).pop();
            },
            child: const Text("Cancel"),
          ),
        ],
      );
    },
  );
}

extension BluetoothPairingWidgetStateQrIntegration
    on _BluetoothPairingWidgetState {
  Future<void> launchQrScanModalAndHandle() async {
    final result = await showQrScannerModal(context);
    debugPrint("📦 Scanned QR result: $result");
    if (result != null) {
      handleScannedQr(result);
    } else {
      debugPrint("QR scan was cancelled or failed.");
    }
  }
}

class BluetoothPairingWidget extends StatefulWidget {
  final void Function(PartnerProfile partner)? onPartnerLinked;

  const BluetoothPairingWidget({this.onPartnerLinked, super.key});

  @override
  State<BluetoothPairingWidget> createState() => _BluetoothPairingWidgetState();
}

class _BluetoothPairingWidgetState extends State<BluetoothPairingWidget>
    with SingleTickerProviderStateMixin {
  bool _isAdvertising = false;
  bool _isScanning = false;
  bool _hasPairedDevice = false;
  String? _advertisedDeviceName;
  String? _pairedDeviceName;
  String? _pairedDeviceId;
  String? _status;
  String? _pairingToken;
  late AnimationController _animationController;
  late ConfettiController _confettiController;
  String? _pairedDeviceNickname;
  final _messageController = TextEditingController();
  String? _incomingMessage;
  QrImageView? _cachedQrImage;
  late EcdhKeyService _keyService;
  SecretKey? _sharedSecret;
  SimplePublicKey? _partnerPublicKey;
  BluetoothCharacteristic? _messagingCharacteristic;

  @override
  void initState() {
    super.initState();
    _status = null;
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );

    _keyService = EcdhKeyService();
    _keyService.generateKeyPair();

    setupBluetoothPairingHandler();
    _attemptAutoReconnect();
    _loadSavedDeviceInfo(); // ✅ updated name
  }

  @override
  void dispose() {
    _animationController.dispose();
    _confettiController.dispose();
    FlutterBluePlus.stopScan();
    _messageController.dispose(); // ✅
    super.dispose();
  }

  Future<QrImageView> generateQrImage() async {
    if (_cachedQrImage != null) return _cachedQrImage!;

    final myPublicKeyBase64 = await _keyService.getPublicKeyBase64();

    final qrPayload = jsonEncode({
      "publicKeyBase64": myPublicKeyBase64,
      "pairingToken": _pairingToken,
      "deviceName": _advertisedDeviceName,
      "timestamp": DateTime.now().millisecondsSinceEpoch,
    });

    _cachedQrImage = QrImageView(
      data: qrPayload,
      version: QrVersions.auto,
      size: 200.0,
    );

    return _cachedQrImage!;
  }

  Future<void> establishSharedSecretFromBase64(
    String partnerPublicKeyBase64,
  ) async {
    final bytes = base64Decode(partnerPublicKeyBase64);
    final partnerKey = SimplePublicKey(bytes, type: KeyPairType.x25519);
    _partnerPublicKey = partnerKey;
    _sharedSecret = await _keyService.deriveSharedSecret(partnerKey);
    debugPrint("🔐 Shared secret established");
  }

  Future<String> encryptMessage(String plainText) async {
    if (_sharedSecret == null) throw Exception("Shared secret not established");
    final algorithm = AesGcm.with256bits();
    final nonce = algorithm.newNonce();
    final secretBox = await algorithm.encrypt(
      utf8.encode(plainText),
      secretKey: _sharedSecret!,
      nonce: nonce,
    );
    return base64Encode(nonce + secretBox.cipherText + secretBox.mac.bytes);
  }

  Future<void> sendEncryptedMessage(
    BluetoothCharacteristic characteristic,
    String message,
  ) async {
    try {
      final encrypted = await encryptMessage(message);
      final bytes = utf8.encode(encrypted);
      await characteristic.write(bytes, withoutResponse: true);
      debugPrint("📤 Sent encrypted message: $message");
    } catch (e) {
      debugPrint("❌ Failed to send encrypted message: $e");
    }
  }

  Future<String> decryptMessage(String encryptedBase64) async {
    if (_sharedSecret == null) throw Exception("Shared secret not established");
    final bytes = base64Decode(encryptedBase64);
    final nonce = bytes.sublist(0, 12);
    final cipherText = bytes.sublist(12, bytes.length - 16);
    final mac = Mac(bytes.sublist(bytes.length - 16));
    final algorithm = AesGcm.with256bits();
    final secretBox = SecretBox(cipherText, nonce: nonce, mac: mac);
    final clearText = await algorithm.decrypt(
      secretBox,
      secretKey: _sharedSecret!,
    );
    return utf8.decode(clearText);
  }

  Future<void> handleIncomingNotification(List<int> value) async {
    try {
      final encrypted = utf8.decode(value);
      final decrypted = await decryptMessage(encrypted);
      debugPrint("📥 Decrypted message from partner: $decrypted");
      setState(() {
        _incomingMessage = decrypted;
      });
    } catch (e) {
      debugPrint("❌ Failed to decrypt incoming message: $e");
    }
  }

  void handleScannedQr(Map<String, String> data) async {
    final scannedToken = data['pairingToken'];
    final partnerKey = data['publicKeyBase64'];
    final deviceName = data['deviceName'];
    if (scannedToken == null || partnerKey == null || deviceName == null)
      return;

    await establishSharedSecretFromBase64(partnerKey);
    setState(() {
      _status =
          "Scanned pairingToken: $scannedToken\nLooking for $deviceName...";
      _isScanning = true;
    });
    await _scanAndPairWithPairingToken(scannedToken, deviceName);
  }

  Future<void> _savePairedDevice(
    String deviceId,
    String pairingToken,
    String deviceName,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('paired_device_id', deviceId);
    await prefs.setString('paired_token', pairingToken);
    await prefs.setString('paired_device_name', deviceName); // 👈 new!
    setState(() {
      _hasPairedDevice = true;
    });
    debugPrint(
      "Saved paired device: $deviceName ($deviceId) with pairingToken $pairingToken",
    );
  }

  Future<void> _loadSavedDeviceInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _pairedDeviceName = prefs.getString('paired_device_name');
      _pairedDeviceId = prefs.getString('paired_device_id');
      _pairedDeviceNickname = prefs.getString('paired_device_nickname');
      _messageController.text = _pairedDeviceNickname ?? '';
    });
  }

  Future<void> forgetPairedDevice() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('paired_device_id');
    await prefs.remove('paired_token');
    setState(() {
      _hasPairedDevice = false;
      _status = "Partner detached. Paired device forgotten.";
      _pairingToken = null;
    });
    debugPrint("Paired device forgotten.");
  }

  Future<void> _attemptAutoReconnect() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDeviceId = prefs.getString('paired_device_id');
    if (savedDeviceId == null) return;

    setState(() {
      _hasPairedDevice = true;
      _status = "Attempting to reconnect to paired device...";
    });

    final devices = await FlutterBluePlus.connectedDevices;
    for (final device in devices) {
      if (device.remoteId.toString() == savedDeviceId) {
        setState(() {
          _status = "Reconnected to $savedDeviceId";
        });
        return;
      }
    }

    await safeStartScan();
    FlutterBluePlus.scanResults.listen((results) async {
      for (ScanResult result in results) {
        if (result.device.remoteId.toString() == savedDeviceId) {
          if (result.device.isConnected == false) {
            await result.device.connect(timeout: const Duration(seconds: 15));
          }
          await result.device.connectionState.firstWhere(
            (s) => s == BluetoothConnectionState.connected,
          );
          FlutterBluePlus.stopScan();
          setState(() {
            _status = "Reconnected to $savedDeviceId";
          });
          return;
        }
      }
    });
  }

  Future<void> _requestBluetoothPermissions() async {
    final permissions = [
      Permission.bluetoothConnect,
      Permission.bluetoothAdvertise,
      Permission.bluetoothScan,
      Permission.locationWhenInUse,
    ];

    for (final permission in permissions) {
      if (await permission.isDenied || await permission.isPermanentlyDenied) {
        await permission.request();
      }
    }
  }

  Future<void> safeStartScan() async {
    await _requestBluetoothPermissions();

    try {
      final state = await FlutterBluePlus.adapterState.first.timeout(
        const Duration(seconds: 5),
      );

      if (state == BluetoothAdapterState.on) {
        await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));
      } else {
        showBluetoothDialogIfNeeded(context);
        debugPrint("Bluetooth not ready: $state");
      }
    } catch (e) {
      debugPrint("⏳ Timed out waiting for adapter state: $e");
      showBluetoothDialogIfNeeded(context);
    }
  }

  Future<void> showBluetoothDialogIfNeeded(BuildContext context) async {
    final state = await FlutterBluePlus.adapterState.first;

    if (state != BluetoothAdapterState.on) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            title: const Text("Bluetooth Required"),
            content: Text(
              state == BluetoothAdapterState.off
                  ? "Please turn on Bluetooth to continue pairing."
                  : "Bluetooth is not available. State: $state",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // dismiss dialog
                  showBluetoothDialogIfNeeded(context); // try again
                },
                child: const Text("Retry"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Cancel"),
              ),
            ],
          );
        },
      );
    }
  }

  Future<void> _startPairingAdvertisement() async {
    final pairingToken = const Uuid().v4();
    final shortCode = pairingToken.split("-").first;
    final deviceName = "SaferYes-$shortCode";

    if (pairingToken.isEmpty || deviceName.isEmpty) {
      debugPrint(
        "❌ Cannot start advertising: invalid pairingToken or deviceName",
      );
      return;
    }

    setState(() {
      _pairingToken = pairingToken;
      _advertisedDeviceName = deviceName;
      _status = "Advertising as $deviceName";
      _isAdvertising = true;
      _cachedQrImage = null; // Clear QR cache so it regenerates
    });

    await _requestBluetoothPermissions();
    try {
      await BleConnectionAndAdvertiser.startAdvertising(
        pairingToken,
        deviceName,
      );
      debugPrint("Started advertising with pairingToken: $pairingToken");
    } catch (e) {
      debugPrint("❌ Failed to start advertising: $e");
      setState(() {
        _status = "Failed to advertise";
        _isAdvertising = false;
      });
    }
  }

  Future<void> _scanAndPairWithPairingToken(
    String pairingToken,
    String expectedDeviceName,
  ) async {
    setState(() {
      _status = "Scanning for $expectedDeviceName...";
      _isScanning = true;
    });

    await safeStartScan();

    late StreamSubscription<List<ScanResult>> subscription;
    subscription = FlutterBluePlus.scanResults.listen((results) async {
      for (ScanResult r in results) {
        final discoveredName = r.device.name ?? r.advertisementData.advName;

        if (discoveredName == expectedDeviceName) {
          try {
            await r.device.connect(timeout: const Duration(seconds: 10));
            await r.device.connectionState.firstWhere(
              (s) => s == BluetoothConnectionState.connected,
            );

            final services = await r.device.discoverServices();
            for (final service in services) {
              for (final c in service.characteristics) {
                if (c.properties.notify) {
                  await c.setNotifyValue(true);
                  c.onValueReceived.listen(handleIncomingNotification);
                  _messagingCharacteristic = c;
                }
              }
            }

            setState(() {
              _isScanning = false;
              _status = "Pairing complete with $expectedDeviceName";
            });
            FlutterBluePlus.stopScan();
            await subscription.cancel();
            return;
          } catch (e) {
            debugPrint("❌ Connection failed: $e");
          }
        }
      }
    });
  }

  Future<void> _scanAndPair() async {
    setState(() {
      _isScanning = true;
      _status = "Scanning for devices...";
    });

    await safeStartScan();

    FlutterBluePlus.scanResults.listen((results) async {
      for (ScanResult r in results) {
        debugPrint(
          "📡 Found BLE device: ${r.device.name} AdvName: (${r.device.advName}) RemoteId: (${r.device.remoteId.toString()})",
        );
        if (r.device.name.contains("SaferYes")) {
          if (r.device.isConnected == false) {
            await r.device.connect();
          }

          await Future.delayed(const Duration(milliseconds: 500));

          final services = await r.device.discoverServices();

          for (final s in services) {
            for (final c in s.characteristics) {
              if (c.properties.read) {
                final value = await c.read();

                String? pairingToken;
                try {
                  pairingToken = utf8.decode(value);
                  debugPrint("📦 UTF-8 decoded value: $pairingToken");
                } catch (e) {
                  debugPrint("❌ Failed to decode UTF-8: $e. Raw bytes: $value");
                  continue;
                }

                setState(() {
                  _pairingToken = pairingToken;
                  _status = "Discovered pairing token: $pairingToken";
                });

                final deviceId = r.device.remoteId.toString();

                final response = await authService.authorizedPost(
                  "https://saferyes-api-995449297107.us-central1.run.app/pairing",
                  {
                    "deviceId": deviceId,
                    "publicKey": "mock-public-key",
                    "timestamp": DateTime.now().millisecondsSinceEpoch,
                    "oneTimeToken": pairingToken,
                  },
                );

                debugPrint("Pairing POST response: ${response.statusCode}");
                FlutterBluePlus.stopScan();
                setState(() {
                  _isScanning = false;
                  _status =
                      response.statusCode == 200
                          ? "Pairing successful!"
                          : "Pairing failed. Status: ${response.statusCode}";
                });
                if (response.statusCode == 200) {
                  _confettiController.play();
                  await _savePairedDevice(
                    deviceId,
                    pairingToken,
                    r.device.name,
                  );
                }
                return;
              }
            }
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: _isAdvertising ? null : _startPairingAdvertisement,
              icon: const Icon(Icons.bluetooth_audio),
              label: const Text("Advertise My Device for Pairing"),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: launchQrScanModalAndHandle,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text("Scan Partner's QR Code"),
            ),
            const SizedBox(height: 12),
            if (_hasPairedDevice)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _pairedDeviceNickname != null &&
                              _pairedDeviceNickname!.isNotEmpty
                          ? "Paired with: $_pairedDeviceNickname"
                          : (_pairedDeviceName != null
                              ? "Paired with $_pairedDeviceName"
                              : "Paired with device $_pairedDeviceId"),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            decoration: const InputDecoration(
                              labelText: "Send messages",
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.send),
                          onPressed:
                              _messagingCharacteristic != null
                                  ? () {
                                    final text = _messageController.text.trim();
                                    if (text.isNotEmpty) {
                                      sendEncryptedMessage(
                                        _messagingCharacteristic!,
                                        text,
                                      );
                                      _messageController.clear();
                                    }
                                  }
                                  : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            if (_hasPairedDevice)
              ElevatedButton.icon(
                onPressed: forgetPairedDevice,
                icon: const Icon(Icons.cancel),
                label: const Text("Forget Paired Device"),
              ),
            const SizedBox(height: 24),
            if ((_isScanning || _isAdvertising) && _pairingToken != null) ...[
              const Text(
                "Show this QR to your partner:",
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Center(
                child: FutureBuilder<QrImageView>(
                  future: generateQrImage(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const CircularProgressIndicator();
                    } else if (snapshot.hasError) {
                      return Text("⚠️ QR generation error: \${snapshot.error}");
                    } else if (snapshot.hasData) {
                      return snapshot.data!;
                    } else {
                      return const Text("Something went wrong.");
                    }
                  },
                ),
              ),
            ],
            if (_status != null)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Text(_status!, textAlign: TextAlign.center),
              ),
            const SizedBox(height: 20),
          ],
        ),
        if (_incomingMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Text(
              "📨 Message from partner: $_incomingMessage",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
        ConfettiWidget(
          confettiController: _confettiController,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          numberOfParticles: 30,
        ),
      ],
    );
  }
}
