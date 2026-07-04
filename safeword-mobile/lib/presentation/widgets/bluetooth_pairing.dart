// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:convert';

// Package imports:
import 'package:confetti/confetti.dart';
// Flutter imports:
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';
// Project imports:
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/service/ble_pairing_transport.dart';
import 'package:safeword/service/pairing_cloud_relay.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/secure_config.dart';
import 'package:safeword/service/unpair_notice_service.dart';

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

/// Shows the camera scanner and returns the raw QR payload string, or null
/// if scanning was cancelled. Payload validation happens in the pairing
/// protocol layer.
Future<String?> showQrScannerModal(final BuildContext context) async {
  final controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool hasScanned = false;

  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (final dialogContext) => Stack(
      children: [
        MobileScanner(
          controller: controller,
          onDetect: (final capture) async {
            if (hasScanned) {
              return;
            }
            final rawValue = capture.barcodes.first.rawValue;
            if (rawValue == null) {
              return;
            }
            // Only accept payloads that look like a pairing QR.
            try {
              final parsed = jsonDecode(rawValue);
              if (parsed is! Map<String, dynamic> ||
                  !parsed.containsKey('t') ||
                  !parsed.containsKey('pk')) {
                return;
              }
            } on FormatException {
              return;
            }
            hasScanned = true;
            await controller.stop();
            if (dialogContext.mounted) {
              Navigator.of(dialogContext).pop(rawValue);
            }
          },
        ),
        Positioned(
          top: 16,
          right: 16,
          child: IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () async {
              await controller.stop();
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            },
          ),
        ),
      ],
    ),
  );
}

class BluetoothPairingWidget extends StatefulWidget {
  const BluetoothPairingWidget({
    this.onPartnerLinked,
    this.onPaired,
    this.onForgotten,
    this.controller,
    this.bluetoothReadyOverride,
    super.key,
  });
  final void Function(PartnerProfile partner)? onPartnerLinked;

  /// Called once when a pairing handshake completes, with the remote device
  /// id (null/empty on the advertiser side, which never learns it).
  final Future<void> Function(String? pairedDeviceId)? onPaired;

  /// Called after the user forgets the paired device and local pairing
  /// state has been cleared.
  final Future<void> Function()? onForgotten;

  /// Injectable session controller for tests; when null the widget creates
  /// its own with real BLE transports and owns its lifecycle.
  final PairingSessionController? controller;

  /// Test seam replacing the permission request + adapter-state check,
  /// which require platform channels unavailable in widget tests.
  final Future<bool> Function()? bluetoothReadyOverride;

  @override
  State<BluetoothPairingWidget> createState() => BluetoothPairingWidgetState();
}

class BluetoothPairingWidgetState extends State<BluetoothPairingWidget> {
  late final PairingSessionController _controller;
  late final bool _usesSharedController;
  late final ConfettiController _confettiController;
  final TextEditingController _messageController = TextEditingController();

  StreamSubscription<PairingSessionStatus>? _statusSub;
  StreamSubscription<String>? _dataSub;

  PairingSessionStatus _status = PairingSessionStatus.idle;
  String? _qrPayload;
  String? _incomingMessage;
  bool _hasPersistedSession = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
    // The radios have exactly one app-lifetime controller, owned by
    // PairingConnectionManager and shared with the ambient proximity
    // monitor — widgets never create or dispose it. Tests still inject
    // their own controller, which the manager is never told about.
    _usesSharedController = widget.controller == null;
    _controller =
        widget.controller ?? PairingConnectionManager.instance.controller;
    if (_usesSharedController) {
      // Hold the interactive lease: the ambient monitor stands down while
      // the pairing UI drives the radios.
      PairingConnectionManager.instance.interactivePairingActive.value = true;
    }
    _statusSub = _controller.statusStream.listen(_onStatusChanged);
    _dataSub = _controller.incomingData.listen((final message) {
      setState(() => _incomingMessage = message);
    });
    // A connection the ambient monitor already established is simply
    // adopted: reflect its current status instead of waiting for events.
    _status = _controller.status;
    _loadPersistedSession();
  }

  @override
  void dispose() {
    _statusSub?.cancel();
    _dataSub?.cancel();
    if (_usesSharedController) {
      // Stop any UI-initiated advertising (abandoned QR flow); a live
      // paired channel stays up for the ambient monitor. Never dispose
      // the shared controller.
      if (_controller.status == PairingSessionStatus.advertising ||
          _controller.status == PairingSessionStatus.handshaking) {
        unawaited(_controller.stopAdvertising());
      }
      PairingConnectionManager.instance.interactivePairingActive.value = false;
    }
    _confettiController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _onStatusChanged(final PairingSessionStatus status) {
    if (!mounted) {
      return;
    }
    final wasPaired = _status == PairingSessionStatus.paired;
    setState(() => _status = status);
    if (status == PairingSessionStatus.paired) {
      _confettiController.play();
      if (!wasPaired) {
        unawaited(widget.onPaired?.call(_controller.pairedDeviceId));
      }
    }
  }

  Future<void> _loadPersistedSession() async {
    final bool hasSession;
    try {
      hasSession = await _controller.loadPersistedSession();
    } catch (e) {
      debugPrint('Could not load persisted pairing session: $e');
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _hasPersistedSession = hasSession);
    if (hasSession) {
      // Silently restore the session for whichever role we held: scanners
      // reconnect to the stored device, advertisers resume advertising so
      // the partner's reconnect can find us.
      unawaited(_controller.resumePairedSession());
    }
  }

  Future<void> _reconnect() async {
    await _controller.resumePairedSession();
  }

  Future<void> _startAdvertising() async {
    final ready = await _ensureBluetoothReady();
    if (!ready) {
      return;
    }
    try {
      final qrPayload = await _controller.startAdvertising();
      if (mounted) {
        setState(() => _qrPayload = qrPayload);
      }
    } catch (e) {
      debugPrint('Could not start advertising: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not start Bluetooth advertising — toggle Bluetooth '
              'and try again.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _scanPartnerQr() async {
    final ready = await _ensureBluetoothReady();
    if (!ready || !mounted) {
      return;
    }
    final rawQr = await showQrScannerModal(context);
    if (rawQr == null) {
      return;
    }
    final paired = await _controller.pairWithQr(rawQr);
    if (paired) {
      setState(() => _hasPersistedSession = true);
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) {
      return;
    }
    try {
      await _controller.sendData(text);
    } catch (e) {
      debugPrint('Encrypted send failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not send the message — reconnect and try again.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    _messageController.clear();
  }

  Future<void> _forgetPairedDevice() async {
    // Cheating-aware goodbye (APP-308, flag-gated): while the channel and
    // keys still exist, tell the partner over the live link (best-effort)
    // and leave a sealed relay tombstone instead of deleting the document,
    // so they hear the pairing ended even if unreachable right now.
    if (SecureConfig.bumpToPairEnabled) {
      try {
        await UnpairNoticeService.appInstance?.announceUnpair();
        await PairingCloudRelay.appInstance?.announceUnpair();
      } catch (e) {
        debugPrint('Unpair goodbye failed (continuing teardown): $e');
      }
    } else {
      // The relay document is addressed by keys derived from the session
      // being forgotten — delete it first, while they still exist.
      try {
        await PairingCloudRelay.appInstance?.deletePairingData();
      } catch (e) {
        debugPrint('Could not delete cloud relay data: $e');
      }
    }
    await _controller.forgetPairedDevice();
    await widget.onForgotten?.call();
    if (mounted) {
      setState(() {
        _hasPersistedSession = false;
        _qrPayload = null;
        _incomingMessage = null;
      });
    }
  }

  // ─── Permissions / adapter state ──────────────────────────────────────

  Future<bool> _ensureBluetoothReady() async {
    final override = widget.bluetoothReadyOverride;
    final ready = override != null
        ? await override()
        : await _checkPermissionsAndAdapter();
    if (!ready && mounted) {
      await _showBluetoothRequiredDialog();
    }
    return ready;
  }

  Future<bool> _checkPermissionsAndAdapter() async {
    await _requestBluetoothPermissions();
    return ensureBluetoothPoweredOn();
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

  Future<void> _showBluetoothRequiredDialog() => showDialog<void>(
    context: context,
    builder: (final alertContext) => AlertDialog(
      title: const Text('Bluetooth Required'),
      content: const Text('Please turn on Bluetooth to continue pairing.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(alertContext),
          child: const Text('OK'),
        ),
      ],
    ),
  );

  // ─── UI ───────────────────────────────────────────────────────────────

  String? get _statusText => switch (_status) {
    PairingSessionStatus.idle => null,
    PairingSessionStatus.advertising =>
      'Waiting for your partner to scan the QR code…',
    PairingSessionStatus.scanning => '🔍 Looking for your partner’s device…',
    PairingSessionStatus.connecting => 'Connecting…',
    PairingSessionStatus.handshaking => '🔐 Verifying and securing channel…',
    PairingSessionStatus.paired => '✅ Paired! Secure channel established.',
    PairingSessionStatus.failed => switch (_controller.failureCode) {
      'stale' => '❌ That QR code has expired. Ask for a fresh one.',
      'no_device_found' =>
        '❌ Couldn’t see your partner’s phone over Bluetooth. Make sure '
            'their pairing screen is open with the QR showing, Bluetooth '
            'is on (and allowed for Safeword), then try again.',
      'partner_not_verified' =>
        '❌ Found a device but couldn’t verify it. Ask your partner to '
            'tap "Show Pairing QR Code" again and scan the fresh code.',
      'device_not_found' =>
        '❌ Paired device not found nearby. Ask your partner to open '
            'their pairing screen, then tap Reconnect.',
      _ => '❌ Pairing failed. Please try again.',
    },
  };

  bool get _isBusy =>
      _status == PairingSessionStatus.advertising ||
      _status == PairingSessionStatus.scanning ||
      _status == PairingSessionStatus.connecting ||
      _status == PairingSessionStatus.handshaking;

  @override
  Widget build(final BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton.icon(
            onPressed: _isBusy ? null : _startAdvertising,
            icon: const Icon(Icons.bluetooth_audio),
            label: const Text('Show Pairing QR Code'),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _isBusy ? null : _scanPartnerQr,
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text("Scan Partner's QR Code"),
          ),
          const SizedBox(height: 12),
          if (_status == PairingSessionStatus.paired ||
              _hasPersistedSession) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _controller.pairedDeviceId != null
                        ? 'Paired with: ${_controller.pairedDeviceId}'
                        : 'Paired with partner device',
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          decoration: const InputDecoration(
                            labelText: 'Send an encrypted message',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: _status == PairingSessionStatus.paired
                            ? _sendMessage
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_status != PairingSessionStatus.paired) ...[
              ElevatedButton.icon(
                onPressed: _isBusy ? null : _reconnect,
                icon: const Icon(Icons.refresh),
                label: const Text('Reconnect'),
              ),
              const SizedBox(height: 12),
            ],
            ElevatedButton.icon(
              onPressed: _forgetPairedDevice,
              icon: const Icon(Icons.cancel),
              label: const Text('Forget Paired Device'),
            ),
          ],
          const SizedBox(height: 24),
          if (_status == PairingSessionStatus.advertising &&
              _qrPayload != null) ...[
            const Text(
              'Show this QR to your partner:',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Center(child: QrImageView(data: _qrPayload!, size: 200)),
          ],
          if (_statusText != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                _statusText!,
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
