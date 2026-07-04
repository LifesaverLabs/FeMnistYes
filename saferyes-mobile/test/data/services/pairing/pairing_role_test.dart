// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/pairing/pairing_role.dart';

void main() {
  test('the two phones pick opposite, deterministic roles', () {
    // Lower id scans (central); higher advertises (peripheral).
    expect(
      pairingRoleFor(ownDeviceId: 'aaa', partnerDeviceId: 'bbb'),
      PairingRole.central,
    );
    expect(
      pairingRoleFor(ownDeviceId: 'bbb', partnerDeviceId: 'aaa'),
      PairingRole.peripheral,
    );
  });
}
