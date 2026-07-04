// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Which BLE role a phone plays on the couple-sync link. Exactly one phone
/// scans + connects (central); the other advertises + accepts (peripheral).
enum PairingRole { central, peripheral }

/// Assigns the two paired phones opposite, deterministic roles from their
/// device ids — the lower id scans (central), the higher advertises
/// (peripheral). Both phones compute the same comparison and so pick opposite
/// roles without negotiating. (Ids are the stable per-install ids exchanged at
/// pairing, never equal for a real pair.)
PairingRole pairingRoleFor({
  required final String ownDeviceId,
  required final String partnerDeviceId,
}) => ownDeviceId.compareTo(partnerDeviceId) < 0
    ? PairingRole.central
    : PairingRole.peripheral;
