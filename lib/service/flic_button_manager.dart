// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:flic_button/flic_button.dart';
import 'package:permission_handler/permission_handler.dart';

class FlicButtonManager extends ChangeNotifier implements Flic2Listener {
  // flic2 starts and isn't scanning
  bool _isScanning = false;

  // as we discover buttons, lets add them to a map of uuid/button to show
  final Map<String, Flic2Button> _buttonsFound = {};
  // the last click to show we are hearing the button click
  Flic2ButtonClick? _lastClick;

  // the plugin manager to use while we are active
  FlicButtonPlugin? flicButtonManager;

  bool get isInitialized => flicButtonManager != null;

  void Function(String route)? navigateTo;

  void initialize() {
    if (flicButtonManager == null) {
      flicButtonManager = FlicButtonPlugin(flic2listener: this);
      debugPrint('FlicButtonPlugin initialized');
    }
  }

  bool get isScanning => _isScanning;

  Future<void> startStopScanning() async {
    await _requestPermissions();
    if (!_isScanning) {
      await flicButtonManager?.scanForFlic2();
    } else {
      await flicButtonManager?.cancelScanForFlic2();
    }
    _isScanning = !_isScanning;
    notifyListeners();
  }

  Map<String, Flic2Button> get buttonsFound => _buttonsFound;

  Future<void> getButtons() async {
    final buttons = await flicButtonManager?.getFlic2Buttons();
    if (buttons != null) {
      for (final button in buttons) {
        if (!_buttonsFound.containsKey(button.uuid)) {
          _addButton(button);
        }
      }
      notifyListeners();
    }
  }

  void _addButton(final Flic2Button button) {
    _buttonsFound[button.uuid] = button;
    flicButtonManager?.listenToFlic2Button(button.uuid);
  }

  Future<void> connectDisconnectButton(final Flic2Button button) async {
    if (button.connectionState == Flic2ButtonConnectionState.disconnected) {
      await Permission.bluetoothConnect.request();
      await flicButtonManager?.connectButton(button.uuid);
    } else {
      await flicButtonManager?.disconnectButton(button.uuid);
    }
  }

  Future<void> forgetButton(final Flic2Button button) async {
    final result = await flicButtonManager?.forgetButton(button.uuid);
    if (result ?? false) {
      _buttonsFound.remove(button.uuid);
      notifyListeners();
    }
  }

  Future<void> _requestPermissions() async {
    if (!Platform.isAndroid) {
      await Permission.bluetooth.request();
    } else {
      await Permission.bluetooth.request();
      await Permission.bluetoothScan.request();
      await Permission.bluetoothConnect.request();
      await Permission.location.request();
    }
  }

  Future<void> scanForButtons() async {
    await flicButtonManager?.scanForFlic2();
  }

  Future<void> stopScan() async {
    await flicButtonManager?.cancelScanForFlic2();
  }

  Flic2ButtonClick? get lastClick => _lastClick;

  @override
  void onButtonClicked(final Flic2ButtonClick buttonClick) {
    _lastClick = buttonClick;
    notifyListeners();

    if (navigateTo != null) {
      if (buttonClick.isDoubleClick) {
        debugPrint('Consent: Flic 2 single click detected');
        navigateTo!('/listening');
      } else if (buttonClick.isHold) {
        debugPrint('Emergency: Flic 2 hold detected');
        navigateTo!('/emergency');
      }
    }
  }

  @override
  void onButtonConnected() {
    debugPrint('Button connected');
    notifyListeners();
  }

  @override
  void onButtonUpOrDown(final Flic2ButtonUpOrDown button) {
    debugPrint(
      'Button ${button.button.uuid} is ${button.isDown ? 'down' : 'up'}',
    );
  }

  @override
  void onButtonFound(final Flic2Button button) {
    _addButton(button);
    notifyListeners();
  }

  @override
  void onPairedButtonDiscovered(final Flic2Button button) {
    _addButton(button);
    notifyListeners();
  }

  @override
  void onButtonDiscovered(final String uuid) {
    // This method is called when a button is discovered by UUID
    // We'll fetch the button details separately if needed
    debugPrint('Button discovered with UUID: $uuid');
    notifyListeners();
  }

  @override
  void onScanCompleted() {
    _isScanning = false;
    notifyListeners();
  }

  @override
  void onScanStarted() {
    _isScanning = true;
    notifyListeners();
  }

  @override
  void onFlic2Error(final String error) {
    debugPrint('FLIC ERROR: $error');
  }

  void disposeManager() {
    flicButtonManager?.disposeFlic2();
    flicButtonManager = null;
  }
}
