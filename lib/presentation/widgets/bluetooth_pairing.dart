import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:saferyes/presentation/widgets/qr_scan.dart';
import 'package:saferyes/service/auth_service.dart';
import 'package:uuid/uuid.dart';
import 'package:confetti/confetti.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

class BleAdvertiser {
  static const MethodChannel _channel = MethodChannel('ble_advertiser');

  static Future<void> startAdvertising(String token, String deviceName) async {
    await _channel.invokeMethod('startAdvertising', {
      'token': token,
      'deviceName': deviceName,
    });
  }

  static Future<void> stopAdvertising() async {
    await _channel.invokeMethod('stopAdvertising');
  }
}

class BluetoothPairingWidget extends StatefulWidget {
  const BluetoothPairingWidget({super.key});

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
  final _nicknameController = TextEditingController();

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

    _attemptAutoReconnect();
    _loadSavedDeviceInfo(); // ✅ updated name
  }

  @override
  void dispose() {
    _animationController.dispose();
    _confettiController.dispose();
    FlutterBluePlus.stopScan();
    _nicknameController.dispose(); // ✅
    super.dispose();
  }

  Future<void> _savePairedDevice(
    String deviceId,
    String token,
    String deviceName,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('paired_device_id', deviceId);
    await prefs.setString('paired_token', token);
    await prefs.setString('paired_device_name', deviceName); // 👈 new!
    setState(() {
      _hasPairedDevice = true;
    });
    debugPrint(
      "Saved paired device: $deviceName ($deviceId) with token $token",
    );
  }

  Future<void> _loadSavedDeviceInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _pairedDeviceName = prefs.getString('paired_device_name');
      _pairedDeviceId = prefs.getString('paired_device_id');
      _pairedDeviceNickname = prefs.getString('paired_device_nickname');
      _nicknameController.text = _pairedDeviceNickname ?? '';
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
          await result.device.connect();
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
    final state = await FlutterBluePlus.adapterState.first;
    if (state == BluetoothAdapterState.on) {
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));
    } else {
      showBluetoothDialogIfNeeded(context);
      debugPrint("Bluetooth not ready: $state");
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
    final token = const Uuid().v4();
    final shortCode = token.split("-").first;
    final deviceName = "SaferYes-$shortCode";

    setState(() {
      _pairingToken = token;
      _advertisedDeviceName = deviceName;
      _status = "Advertising as $deviceName";
      _isAdvertising = true;
    });

    await _requestBluetoothPermissions();
    await BleAdvertiser.startAdvertising(token, deviceName);

    debugPrint("Started real advertising with token: $token");
  }

  Future<void> _scanAndPairWithToken(
    String scannedToken,
    String expectedDeviceName,
  ) async {
    debugPrint(
      "🔍 Beginning BLE scan for $expectedDeviceName with token $scannedToken",
    );

    setState(() {
      _status = "Scanning for $expectedDeviceName...";
      _isScanning = true;
    });

    await safeStartScan();

    late StreamSubscription<List<ScanResult>> subscription;

    subscription = FlutterBluePlus.scanResults.listen((results) async {
      for (ScanResult r in results) {
        debugPrint(
          "📡 Found BLE device: ${r.device.name} AdvName: (${r.device.advName}) RemoteId: (${r.device.remoteId.toString()})",
        );

        final discoveredName = r.device.name ?? r.advertisementData.advName;

        debugPrint("🔍 Checking $discoveredName vs $expectedDeviceName");
        if (discoveredName == expectedDeviceName) {
          try {
            debugPrint("🔗 Connecting to ${r.device.remoteId}");
            await r.device.connect();
            debugPrint("✅ Connected to ${r.device.remoteId}");

            final services = await r.device.discoverServices();
            debugPrint("🧪 Discovered ${services.length} services");
          } catch (e) {
            debugPrint("❌ BLE connection or discovery failed: $e");
          }

          final services = await r.device.discoverServices();

          for (final s in services) {
            for (final c in s.characteristics) {
              if (c.properties.read) {
                try {
                  final value = await c.read();
                  final token = utf8.decode(value);
                  debugPrint("📦 Characteristic read: $token");

                  if (token == scannedToken) {
                    final deviceId = r.device.remoteId.toString();

                    final response = await authService.authorizedPost(
                      "https://saferyes-api-995449297107.us-central1.run.app/pairing",
                      {
                        "deviceId": deviceId,
                        "publicKey": "mock-public-key",
                        "timestamp": DateTime.now().millisecondsSinceEpoch,
                        "oneTimeToken": token,
                      },
                    );

                    debugPrint(
                      "✅ Pairing result: ${response.statusCode} (${response.body})",
                    );

                    FlutterBluePlus.stopScan();
                    await subscription.cancel();

                    setState(() {
                      _isScanning = false;
                      _status =
                          response.statusCode == 200
                              ? "Pairing successful!"
                              : "Pairing failed. Status: ${response.statusCode}";
                    });

                    if (response.statusCode == 200) {
                      _confettiController.play();
                      await _savePairedDevice(deviceId, token, r.device.name);

                      if (mounted) {
                        showDialog(
                          context: context,
                          builder:
                              (_) => AlertDialog(
                                title: const Text("🎉 Pairing Successful"),
                                content: Text(
                                  "You are now paired with $expectedDeviceName",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text("OK"),
                                  ),
                                ],
                              ),
                        );
                      }
                    }

                    return;
                  }

                  debugPrint("Read characteristic but token != scannedToken");
                } catch (e) {
                  debugPrint("❌ Failed to read characteristic: $e");
                }
              }
            }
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
          await r.device.connect();
          final services = await r.device.discoverServices();

          for (final s in services) {
            for (final c in s.characteristics) {
              if (c.properties.read) {
                final value = await c.read();
                final token = utf8.decode(value);

                setState(() {
                  _pairingToken = token;
                  _status = "Discovered pairing token: $token";
                });

                final deviceId = r.device.remoteId.toString();

                final response = await authService.authorizedPost(
                  "https://saferyes-api-995449297107.us-central1.run.app/pairing",
                  {
                    "deviceId": deviceId,
                    "publicKey": "mock-public-key",
                    "timestamp": DateTime.now().millisecondsSinceEpoch,
                    "oneTimeToken": token,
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
                  await _savePairedDevice(deviceId, token, r.device.name);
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
    final qrPayload = jsonEncode({
      "token": _pairingToken,
      "deviceName": _advertisedDeviceName,
      "timestamp": DateTime.now().millisecondsSinceEpoch,
    });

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
              onPressed: () async {
                final result = await Navigator.of(
                  context,
                ).push<Map<String, String>>(
                  MaterialPageRoute(builder: (_) => const QrScanScreen()),
                );

                debugPrint("📦 Scanned QR result: $result");

                if (result != null) {
                  final token = result['token']!;
                  final deviceName = result['deviceName']!;
                  setState(() {
                    _status =
                        "Scanned token: $token\nLooking for $deviceName...";
                    _isScanning = true;
                  });
                  await _scanAndPairWithToken(token, deviceName);
                } else {
                  debugPrint("QR scan was cancelled or failed.");
                }
              },
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text("Scan Partner's QR Code"),
            ),
            SizedBox(height: 12),
            /*
            ElevatedButton.icon(
              onPressed: _isScanning ? null : _scanAndPair,
              icon: const Icon(Icons.bluetooth_searching),
              label: const Text("Scan and Pair"),
            ),
            const SizedBox(height: 12),
            */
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
                    TextField(
                      controller: _nicknameController,
                      decoration: const InputDecoration(
                        labelText: "Nickname this device",
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (value) async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.setString('paired_device_nickname', value);
                        setState(() {
                          _pairedDeviceNickname = value;
                        });
                      },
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
            if (_pairingToken != null)
              if (_pairingToken != null) ...[
                Text(
                  "Show this QR to your partner:",
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Center(
                  child: QrImageView(
                    data: qrPayload!,
                    version: QrVersions.auto,
                    size: 200.0,
                  ),
                ),
              ],
            if (_status != null)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Text(_status!, textAlign: TextAlign.center),
              ),
            const SizedBox(height: 20),
            if (_isScanning || _isAdvertising)
              Center(
                child: ScaleTransition(
                  scale: Tween(begin: 0.9, end: 1.1).animate(
                    CurvedAnimation(
                      parent: _animationController,
                      curve: Curves.easeInOut,
                    ),
                  ),
                  child: const Icon(
                    Icons.sync,
                    size: 48,
                    color: Colors.blueAccent,
                  ),
                ),
              ),
          ],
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
