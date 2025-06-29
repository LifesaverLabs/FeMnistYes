// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:confetti/confetti.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

// Project imports:
import 'package:steadyyes/models/partner_profile.dart';
import 'package:steadyyes/service/ecdh_key_service.dart';

const _secureStorage = FlutterSecureStorage();

Future<void> setupBluetoothPairingHandler() async {
  if (Platform.isAndroid) {
    const MethodChannel channel = MethodChannel('bluetooth_pairing');
    await channel.invokeMethod('setupPairingReceiver');
  } else {
    // iOS doesn't support this; skip it
    // debugPrint(
    //   'Bluetooth automated pairing receiver setup not required or possible on iOS.',
    // );
  }
}

Future<void> showBluetoothPairingDialog(final BuildContext context) async =>
    showDialog<void>(
      context: context,
      builder: (final context) => const Dialog(
        insetPadding: EdgeInsets.all(16),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: BluetoothPairingWidget(),
        ),
      ),
    );

const _bleConnectionChannel = MethodChannel('ble_cxn_and_advertiser');

Future<void> startBleAdvertising(final String pairingToken) async {
  await _bleConnectionChannel.invokeMethod('startAdvertising', {
    'pairingToken': pairingToken,
  });
}

Future<void> stopBleAdvertising() async {
  await _bleConnectionChannel.invokeMethod('stopAdvertising');
}

Future<Map<String, String>?> showQrScannerModal(
  final BuildContext context,
) async {
  final controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool hasScanned = false;

  // It's important that the calling widget checks `mounted` before calling this,
  // or that this function is called in a context where `context.mounted` is valid
  // throughout its async operations if context is used after await.
  return showDialog<Map<String, String>>(
    context: context,
    barrierDismissible: false,
    builder: (final dialogContext) =>
        // Use a different context name for clarity
        Stack(
          children: [
            MobileScanner(
              controller: controller,
              onDetect: (final capture) async {
                if (hasScanned) {
                  return;
                }
                hasScanned = true;
                final barcode = capture.barcodes.first;
                final rawValue = barcode.rawValue;

                if (rawValue != null) {
                  try {
                    final parsed = jsonDecode(rawValue);
                    if (parsed is Map<String, dynamic> &&
                        parsed.containsKey('pairingToken') &&
                        parsed.containsKey('publicKeyBase64')) {
                      await controller.stop(); // async gap
                      // IMPORTANT: The 'context' here is the one passed to showQrScannerModal.
                      // Its 'mounted' status should ideally be checked by the caller,
                      // or this callback needs to be robust if the original context becomes unmounted.
                      // The `context.mounted` check here refers to the original widget's context.
                      await Future<void>.delayed(
                        const Duration(milliseconds: 200),
                      ); // async gap
                      if (context.mounted) {
                        Navigator.of(dialogContext).pop({
                          // Use dialogContext for pop
                          'pairingToken': parsed['pairingToken'] as String,
                          'publicKeyBase64':
                              parsed['publicKeyBase64'] as String,
                        });
                      }
                    }
                  } catch (e) {
                    debugPrint('❌ QR scan error: $e');
                  }
                }
              },
            ),
            Positioned(
              top: 16,
              right: 16,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () async {
                  await controller.stop(); // async gap
                  // Similar to onDetect, context.mounted refers to the original widget's context.
                  if (context.mounted) {
                    Navigator.of(
                      dialogContext,
                    ).pop(); // Use dialogContext for pop
                  }
                },
              ),
            ),
          ],
        ),
  );
}

extension BluetoothPairingWidgetStateQrIntegration
    on BluetoothPairingWidgetState {
  // Renamed _BluetoothPairingWidgetState
  Future<void> launchQrScanModalAndHandle() async {
    // showQrScannerModal itself uses context.mounted internally after awaits.
    // The `mounted` check here is for the _BluetoothPairingWidgetState itself
    // before proceeding with the result of showQrScannerModal.
    final result = await showQrScannerModal(context);
    if (!mounted) {
      return; // Check for _BluetoothPairingWidgetState
    }
    debugPrint('📦 Scanned QR result: $result');
    if (result != null) {
      await handleScannedQr(result);
    } else {
      debugPrint('QR scan was cancelled or failed.');
    }
  }

  Future<void> sendPublicKeyOverBle(
    final BluetoothCharacteristic characteristic,
  ) async {
    try {
      final myPublicKeyBase64 = await _keyService.getPublicKeyBase64();
      final message = jsonEncode({'publicKeyBase64': myPublicKeyBase64});
      final encrypted = await encryptMessage(message);
      await characteristic.write(utf8.encode(encrypted), withoutResponse: true);
      debugPrint('📤 Sent own public key over BLE');
    } catch (e) {
      debugPrint('❌ Failed to send public key over BLE: $e');
    }
  }
}

class BluetoothPairingWidget extends StatefulWidget {
  const BluetoothPairingWidget({this.onPartnerLinked, super.key});
  final void Function(PartnerProfile partner)? onPartnerLinked;

  @override
  State<BluetoothPairingWidget> createState() => BluetoothPairingWidgetState(); // Renamed _BluetoothPairingWidgetState
}

class BluetoothPairingWidgetState
    extends
        State<BluetoothPairingWidget> // Renamed _BluetoothPairingWidgetState
    with SingleTickerProviderStateMixin {
  bool _isAdvertising = false;
  bool _isScanning = false;
  bool _hasPairedDevice = false;
  String? _pairedDeviceId;
  String? _status;
  String? _pairingToken;
  late AnimationController _animationController;
  late ConfettiController _confettiController;
  final _messageController = TextEditingController();
  String? _incomingMessage;
  QrImageView? _cachedQrImage;
  late EcdhKeyService _keyService;
  SecretKey? _sharedSecret;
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
    _loadSavedDeviceInfo();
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
    if (_cachedQrImage != null) {
      return _cachedQrImage!;
    }

    final myPublicKeyBase64 = await _keyService.getPublicKeyBase64();

    final qrPayload = jsonEncode({
      'publicKeyBase64': myPublicKeyBase64,
      'pairingToken': _pairingToken,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });

    _cachedQrImage = QrImageView(data: qrPayload, size: 200);

    return _cachedQrImage!;
  }

  Future<void> establishSharedSecretFromBase64(
    final String partnerPublicKeyBase64,
  ) async {
    final bytes = base64Decode(partnerPublicKeyBase64);
    final partnerKey = SimplePublicKey(bytes, type: KeyPairType.x25519);
    _sharedSecret = await _keyService.deriveSharedSecret(partnerKey);
    debugPrint('🔐 Shared secret established');
  }

  Future<String> encryptMessage(final String plainText) async {
    if (_sharedSecret == null) {
      throw Exception('Shared secret not established');
    }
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
    final BluetoothCharacteristic characteristic,
    final String message,
  ) async {
    try {
      final encrypted = await encryptMessage(message);
      final bytes = utf8.encode(encrypted);
      await characteristic.write(bytes, withoutResponse: true);
      debugPrint('📤 Sent encrypted message: $message');
    } catch (e) {
      debugPrint('❌ Failed to send encrypted message: $e');
    }
  }

  Future<String> decryptMessage(final String encryptedBase64) async {
    if (_sharedSecret == null) {
      throw Exception('Shared secret not established');
    }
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

  Future<void> handleIncomingNotification(final List<int> value) async {
    try {
      final encrypted = utf8.decode(value);
      final decrypted = await decryptMessage(encrypted);
      final parsed = jsonDecode(decrypted);
      debugPrint('📥 Received public key from partner over BLE');

      if (parsed is! Map<String, dynamic>) {
        debugPrint('❌ Incoming BLE message is not a valid JSON map');
        return;
      }

      if (parsed.containsKey('type') && parsed['type'] == 'confirmation') {
        debugPrint('✅ Confirmation received from partner over BLE.');
        setState(() {
          _status = '✅ Partner confirmed key exchange. Secure channel active.';
          _hasPairedDevice = true;
        });
        _confettiController.play();
      } else if (parsed.containsKey('publicKeyBase64')) {
        final base64Key = parsed['publicKeyBase64'] as String;
        debugPrint('📥 Received public key from partner over BLE');

        final bytes = base64Decode(base64Key);
        final partnerKey = SimplePublicKey(bytes, type: KeyPairType.x25519);

        _sharedSecret = await _keyService.deriveSharedSecret(partnerKey);
        debugPrint('🔐 Shared secret established via BLE public key');

        // Send confirmation back
        if (_messagingCharacteristic != null) {
          await sendKeyConfirmationOverBle(_messagingCharacteristic!);
        }

        setState(() {
          _status = '🔐 Shared secret established and confirmation sent.';
          _hasPairedDevice = true;
        });
      } else {
        debugPrint('📥 Received unknown BLE message: $parsed');
      }
    } catch (e) {
      debugPrint('❌ Failed to handle incoming BLE message: $e');
    }
  }

  Future<void> sendPublicKeyOverBle(
    final BluetoothCharacteristic characteristic,
  ) async {
    try {
      final myPublicKeyBase64 = await _keyService.getPublicKeyBase64();
      final message = jsonEncode({'publicKeyBase64': myPublicKeyBase64});
      final encrypted = await encryptMessage(message);
      await characteristic.write(utf8.encode(encrypted), withoutResponse: true);
      debugPrint('📤 Sent own public key over BLE');
    } catch (e) {
      debugPrint('❌ Failed to send public key over BLE: $e');
    }
  }

  Future<void> sendKeyConfirmationOverBle(
    final BluetoothCharacteristic characteristic,
  ) async {
    try {
      final message = jsonEncode({'type': 'confirmation'});
      final encrypted = await encryptMessage(message);
      await characteristic.write(utf8.encode(encrypted), withoutResponse: true);
      debugPrint('📤 Sent key confirmation message over BLE');
    } catch (e) {
      debugPrint('❌ Failed to send confirmation message over BLE: $e');
    }
  }

  void startListeningForPartnerPublicKey(
    final BluetoothCharacteristic characteristic,
  ) {
    characteristic.onValueReceived.listen((final value) async {
      try {
        final encrypted = utf8.decode(value);
        final decrypted = await decryptMessage(encrypted);
        final parsed = jsonDecode(decrypted);
        debugPrint('📥 Received BLE message: $decrypted');

        if (parsed is Map<String, dynamic> &&
            parsed.containsKey('publicKeyBase64')) {
          final advertiserPublicKeyBase64 = parsed['publicKeyBase64'] as String;
          final bytes = base64Decode(advertiserPublicKeyBase64);
          final advertiserKey = SimplePublicKey(
            bytes,
            type: KeyPairType.x25519,
          );

          _sharedSecret = await _keyService.deriveSharedSecret(advertiserKey);
          debugPrint("🔐 Shared secret established from advertiser's BLE key");

          await sendKeyConfirmationOverBle(
            characteristic,
          ); // 💌 confirmation sent

          setState(() {
            _status = '🔐 Key exchange complete! Secure channel established.';
            _hasPairedDevice = true;
          });
          _confettiController.play(); // 🎉 local feedback

          await saveSharedSecretInfo(advertiserPublicKeyBase64);
        } else if (parsed is Map<String, dynamic> &&
            parsed['type'] == 'confirmation') {
          debugPrint('✅ Received key confirmation from advertiser');

          setState(() {
            _status = '🎉 Secure channel confirmed by partner!';
          });
          _confettiController.play(); // 🎉 on receiver too
        } else {
          debugPrint('📥 Received BLE message: $decrypted');
        }
      } catch (e) {
        debugPrint('❌ Failed to handle BLE message: $e');
      }
    });
  }

  Future<bool> waitForMessagingCharacteristic({
    final Duration timeout = const Duration(seconds: 10),
  }) async {
    final start = DateTime.now();
    return Future.doWhile(() async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final elapsed = DateTime.now().difference(start);
      return _messagingCharacteristic == null && elapsed < timeout;
    }).then((_) => _messagingCharacteristic != null);
  }

  Future<void> handleScannedQr(final Map<String, String> data) async {
    final scannedToken = data['pairingToken']!;
    final partnerKey = data['publicKeyBase64']!;

    await establishSharedSecretFromBase64(partnerKey);
    setState(() {
      _status = 'Scanned pairingToken: $scannedToken';
      _isScanning = true;
    });

    await _scanAndPairWithPairingToken(scannedToken);

    final success = await waitForMessagingCharacteristic(
      timeout: const Duration(seconds: 15),
    );

    if (!success) {
      debugPrint(
        '❌ Timeout: messagingCharacteristic was not found within 15 seconds.',
      );
      setState(() {
        _status = 'Failed to connect with partner (timeout).';
      });
      return;
    }

    // ✅ messagingCharacteristic is now available
    final characteristic = _messagingCharacteristic!;
    debugPrint('✅ messagingCharacteristic is ready. Proceeding...');

    startListeningForPartnerPublicKey(characteristic);
    await sendPublicKeyOverBle(characteristic);
  }

  Future<void> _savePairedDeviceInfo(
    final String deviceId,
    final String pairingToken,
  ) async {
    await _secureStorage.write(
      key: 'steady_yes_paired_device_id',
      value: deviceId,
    );
    await _secureStorage.write(
      key: 'steady_yes_paired_token',
      value: pairingToken,
    );

    setState(() {
      _hasPairedDevice = true;
    });

    debugPrint('🔐 Securely saved paired device info: $deviceId');
  }

  Future<void> _loadSavedDeviceInfo() async {
    final deviceId = await _secureStorage.read(
      key: 'steady_yes_paired_device_id',
    );

    setState(() {
      _pairedDeviceId = deviceId;
      _messageController.text = 'Ready.';
    });

    debugPrint('🔐 Loaded paired device ID: $_pairedDeviceId');
  }

  Future<void> forgetPairedDevice() async {
    await _secureStorage.delete(key: 'steady_yes_paired_device_id');
    await _secureStorage.delete(key: 'steady_yes_paired_token');

    setState(() {
      _hasPairedDevice = false;
      _status = 'Partner detached. Paired device forgotten.';
      _pairingToken = null;
      _pairedDeviceId = null;
    });

    debugPrint('🔐 Paired device info securely deleted.');
  }

  Future<void> saveSharedSecretInfo(final String partnerPublicKeyBase64) async {
    await _secureStorage.write(
      key: 'steady_yes_partner_public_key',
      value: partnerPublicKeyBase64,
    );
  }

  Future<void> loadSharedSecretInfo() async {
    final storedKey = await _secureStorage.read(
      key: 'steady_yes_partner_public_key',
    );
    if (storedKey != null) {
      final bytes = base64Decode(storedKey);
      final advertiserKey = SimplePublicKey(bytes, type: KeyPairType.x25519);
      _sharedSecret = await _keyService.deriveSharedSecret(advertiserKey);
      debugPrint('🔐 Shared secret reestablished from secure storage');
    }
  }

  Future<void> _attemptAutoReconnect() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDeviceId = prefs.getString('steady_yes_paired_device_id');
    if (savedDeviceId == null) {
      return;
    }

    setState(() {
      _hasPairedDevice = true;
      _status = 'Attempting to reconnect to paired device...';
    });

    final devices = FlutterBluePlus.connectedDevices; // Removed await
    for (final device in devices) {
      if (device.remoteId.toString() == savedDeviceId) {
        setState(() {
          _status = 'Reconnected to $savedDeviceId';
        });
        return;
      }
    }

    await safeStartScan();
    FlutterBluePlus.scanResults.listen((final results) async {
      for (final ScanResult result in results) {
        if (result.device.remoteId.toString() == savedDeviceId) {
          if (!result.device.isConnected) {
            await result.device.connect(timeout: const Duration(seconds: 15));
          }
          await result.device.connectionState.firstWhere(
            (final s) => s == BluetoothConnectionState.connected,
          );
          await FlutterBluePlus.stopScan();
          setState(() {
            _status = 'Reconnected to $savedDeviceId';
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
      if (!mounted) {
        return; // Check after await
      }

      if (state == BluetoothAdapterState.on) {
        await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));
      } else {
        if (!mounted) {
          return; // Check before calling another method that uses context
        }
        await showBluetoothDialogIfNeeded(context);
        debugPrint('Bluetooth not ready: $state');
      }
    } catch (e) {
      debugPrint('⏳ Timed out waiting for adapter state: $e');
      if (!mounted) {
        return; // Check before calling another method that uses context
      }
      await showBluetoothDialogIfNeeded(context);
    }
  }

  Future<void> showBluetoothDialogIfNeeded(
    final BuildContext dialogContext,
  ) async {
    // This function is called from safeStartScan, which should check `mounted` before calling.
    // The `dialogContext` here is the context of _BluetoothPairingWidgetState.
    final state = await FlutterBluePlus.adapterState.first;

    // Since this function is async and uses `dialogContext` for `showDialog` after an `await`,
    // the `mounted` status of the original widget (from which `dialogContext` originates)
    // must be checked here.
    if (!dialogContext.mounted) {
      return;
    }

    if (state != BluetoothAdapterState.on) {
      // Now it's safe to use dialogContext for the showDialog call.
      await showDialog<void>(
        context: dialogContext, // Use the passed context
        barrierDismissible: false,
        builder: (final alertDialogContext) =>
            // Use a new context for the builder
            AlertDialog(
              title: const Text('Bluetooth Required'),
              content: Text(
                state == BluetoothAdapterState.off
                    ? 'Please turn on Bluetooth to continue pairing.'
                    : 'Bluetooth is not available. State: $state',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(alertDialogContext); // dismiss dialog
                    // Recursive call; ensure `dialogContext` is still valid (caller's responsibility)
                    if (mounted) {
                      showBluetoothDialogIfNeeded(dialogContext);
                    }
                  },
                  child: const Text('Retry'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(alertDialogContext);
                  },
                  child: const Text('Cancel'),
                ),
              ],
            ),
      );
    }
  }

  Future<void> _startPairingAdvertisement() async {
    const uuid = Uuid();
    final pairingUuid = uuid.v4obj().toBytes();
    final pairingToken = base64UrlEncode(pairingUuid);

    if (pairingToken.isEmpty) {
      debugPrint('❌ Cannot start advertising: invalid pairingToken');
      return;
    }

    setState(() {
      _pairingToken = pairingToken;
      _status = 'Advertising with pairing UUID $uuid converted to base64';
      _isAdvertising = true;
      _cachedQrImage = null; // Clear QR cache so it regenerates
    });

    await _requestBluetoothPermissions();
    try {
      await startBleAdvertising(pairingToken);
      debugPrint('Started advertising with pairingToken: $pairingToken');
    } catch (e) {
      debugPrint('❌ Failed to start advertising: $e');
      setState(() {
        _status = 'Failed to advertise';
        _isAdvertising = false;
      });
    }
  }

  Future<void> _scanAndPairWithPairingToken(final String pairingToken) async {
    setState(() {
      _status =
          '🔍 Scanning for device broadcasting pairing token in service data...';
      _isScanning = true;
    });

    await safeStartScan();

    final expectedServiceUuid = Guid('0000FEED-0000-1000-8000-00805F9B34FB');
    debugPrint('🧭 Expecting service UUID: $expectedServiceUuid');
    debugPrint('🧾 Looking for pairing token: $pairingToken');

    late StreamSubscription<List<ScanResult>> subscription;

    subscription = FlutterBluePlus.scanResults.listen((final results) async {
      for (final result in results) {
        final device = result.device;
        final advData = result.advertisementData;

        debugPrint(
          '📡 Found device:\nadvData.advName: (${advData.advName})\nadvData.serviceUuids: (${advData.serviceUuids})\nadvData.serviceData: (${advData.serviceData})',
        );
        debugPrint('advData.manufacturerData: ${advData.manufacturerData}');

        // Check if expected service UUID is present
        if (advData.serviceUuids.contains(expectedServiceUuid)) {
          debugPrint(
            '🟢 Device has expected service UUID: $expectedServiceUuid',
          );

          final serviceData = advData.serviceData[expectedServiceUuid];
          if (serviceData != null) {
            final decodedToken = utf8.decode(serviceData);
            debugPrint('🔍 Decoded service data: $decodedToken');

            if (decodedToken == pairingToken) {
              debugPrint('✅ Found matching pairing token in service data!');

              try {
                await device.connect(timeout: const Duration(seconds: 10));
                await device.connectionState.firstWhere(
                  (final s) => s == BluetoothConnectionState.connected,
                );
                debugPrint('🔗 Connected to device: ${device.remoteId}');

                final services = await device.discoverServices();
                for (final service in services) {
                  debugPrint('🧩 Discovered service: ${service.uuid}');

                  for (final c in service.characteristics) {
                    debugPrint('  🔧 Characteristic: ${c.uuid}');
                    debugPrint(
                      '    🔍 Properties: notify=${c.properties.notify}, write=${c.properties.write}, read=${c.properties.read}',
                    );

                    if (c.uuid == expectedServiceUuid) {
                      _messagingCharacteristic = c;
                      debugPrint('📡 Matched messaging characteristic!');

                      if (c.properties.notify) {
                        await c.setNotifyValue(true);
                        debugPrint(
                          '🔔 Enabled notifications on characteristic',
                        );
                      }

                      startListeningForPartnerPublicKey(c);
                      debugPrint(
                        '👂 Subscribed to notifications for public key exchange',
                      );
                    }
                  }
                }

                if (!mounted) {
                  return; // Check before setState
                }
                setState(() {
                  _isScanning = false;
                  _status = '✅ Paired with device via service data';
                });

                await _savePairedDeviceInfo(
                  device.remoteId.toString(),
                  pairingToken,
                );

                await FlutterBluePlus.stopScan();
                await subscription.cancel();
                return;
              } catch (e) {
                debugPrint('❌ Connection or service discovery failed: $e');
              }
            } else {
              debugPrint('🛑 Token mismatch. Got: $decodedToken');
            }
          } else {
            debugPrint('⚠️ No service data found for expected UUID.');
          }
        }
      }
    });

    // Timeout fallback
    Future<void>.delayed(const Duration(seconds: 60), () async {
      if (!mounted) {
        return; // Check in Future.delayed callback
      }
      if (_messagingCharacteristic == null) {
        await subscription.cancel();
        await FlutterBluePlus.stopScan();
        if (!mounted) {
          return; // Check before setState
        }
        setState(() {
          _status =
              '❌ No device found with matching pairing token in service data.';
          _isScanning = false;
        });
        debugPrint('🧨 Scan timed out. No match found.');
      }
    });
  }

  @override
  Widget build(final BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton.icon(
            onPressed: _isAdvertising ? null : _startPairingAdvertisement,
            icon: const Icon(Icons.bluetooth_audio),
            label: const Text('Advertise My Device for Pairing'),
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
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _pairedDeviceId != null && _pairedDeviceId!.isNotEmpty
                        ? 'Paired with: $_pairedDeviceId'
                        : 'Paired with unknown device ID',
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          decoration: const InputDecoration(
                            labelText: 'Send messages',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: _messagingCharacteristic != null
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
              label: const Text('Forget Paired Device'),
            ),
          const SizedBox(height: 24),
          if ((_isScanning || _isAdvertising) && _pairingToken != null) ...[
            const Text(
              'Show this QR to your partner:',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Center(
              child: FutureBuilder<QrImageView>(
                future: generateQrImage(),
                builder: (final context, final snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    return const Text(
                      r'⚠️ QR generation error: ${snapshot.error}',
                    );
                  } else if (snapshot.hasData) {
                    return snapshot.data!;
                  } else {
                    return const Text('Something went wrong.');
                  }
                },
              ),
            ),
          ],
          if (_status != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                _status!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const SizedBox(height: 20),
        ],
      ),
      if (_incomingMessage != null)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text(
            '📨 Message from partner: $_incomingMessage',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
      ConfettiWidget(
        confettiController: _confettiController,
        blastDirectionality: BlastDirectionality.explosive,
        numberOfParticles: 30,
      ),
    ],
  );
}
