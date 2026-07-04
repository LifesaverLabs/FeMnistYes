// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/data/services/pairing/qr_pairing_service.dart' show QrPairingService;

/// Full-screen camera view that scans the partner's pairing QR (spec 06 §1).
///
/// Returns the raw decoded QR text (to be parsed + verified by
/// [QrPairingService]) via [Navigator.pop], or `null` if the user backs out
/// or camera permission is refused. The camera itself only runs on a real
/// device — it is exercised through `MANUAL_TESTING_REQUIRED.md`.
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  /// Pushes the scanner and resolves to the scanned QR text, or null.
  static Future<String?> scan(final BuildContext context) =>
      Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          fullscreenDialog: true,
          builder: (final _) => const QrScannerScreen(),
        ),
      );

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

enum _Perm { checking, granted, denied }

class _QrScannerScreenState extends State<QrScannerScreen> {
  MobileScannerController? _controller;
  _Perm _perm = _Perm.checking;
  bool _handled = false;

  @override
  void initState() {
    super.initState();
    _requestCamera();
  }

  Future<void> _requestCamera() async {
    final PermissionStatus status = await Permission.camera.request();
    if (!mounted) {
      return;
    }
    setState(() {
      if (status.isGranted) {
        _controller = MobileScannerController();
        _perm = _Perm.granted;
      } else {
        _perm = _Perm.denied;
      }
    });
  }

  void _onDetect(final BarcodeCapture capture) {
    if (_handled) {
      return;
    }
    for (final Barcode barcode in capture.barcodes) {
      final String? raw = barcode.rawValue;
      if (raw != null && raw.isNotEmpty) {
        _handled = true;
        Navigator.of(context).pop(raw);
        return;
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) => Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            switch (_perm) {
              _Perm.checking => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              _Perm.denied => const _CameraDenied(),
              _Perm.granted => MobileScanner(
                controller: _controller,
                onDetect: _onDetect,
              ),
            },
            if (_perm == _Perm.granted) const _ScanFrame(),
            _TopBar(onClose: () => Navigator.of(context).pop()),
          ],
        ),
      ),
    );
}

/// Dimmed backdrop with a clear square viewport and an instruction line.
class _ScanFrame extends StatelessWidget {
  const _ScanFrame();

  @override
  Widget build(final BuildContext context) => IgnorePointer(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 3),
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Point at your partner’s code',
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(final BuildContext context) => Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: IconButton(
          onPressed: onClose,
          icon: const Icon(Symbols.close, color: Colors.white, size: 28),
          tooltip: 'Close',
        ),
      ),
    );
}

class _CameraDenied extends StatelessWidget {
  const _CameraDenied();

  @override
  Widget build(final BuildContext context) => Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Symbols.photo_camera, size: 56, color: Colors.white),
            const SizedBox(height: 16),
            const Text(
              'Camera access is off',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: SyType.serif,
                fontSize: 22,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Turn on camera access to scan your partner’s pairing code.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: SyType.sans,
                fontSize: 14,
                height: 1.5,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: SyColors.sage),
              onPressed: openAppSettings,
              child: const Text('Open Settings'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Not now',
                style: TextStyle(
                  fontFamily: SyType.sans,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}
