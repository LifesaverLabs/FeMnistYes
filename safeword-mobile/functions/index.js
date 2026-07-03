// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/**
 * Cloud relay push fan-out (APP-306 Phase 3).
 *
 * When either partner updates the couple's relay document, send a
 * data-only FCM message to the pairing's topic. Both phones subscribe to
 * `pairing_<pairingId>` while their cloud opt-in is on; the writer's own
 * device ignores the wake-up (its app was open to write).
 *
 * The payload is deliberately content-free: the document holds only
 * AES-256-GCM ciphertext the server cannot read, and this function
 * forwards none of it. The push exists purely to wake the partner's app.
 */

const { onDocumentWritten } = require("firebase-functions/v2/firestore");
const { getMessaging } = require("firebase-admin/messaging");
const { initializeApp } = require("firebase-admin/app");

initializeApp();

exports.onPairingStatusUpdate = onDocumentWritten(
  "pairings/{pairingId}",
  async (event) => {
    // Deletions (forget-device) need no wake-up.
    if (!event.data?.after?.exists) {
      return;
    }
    const pairingId = event.params.pairingId;
    await getMessaging().send({
      topic: `pairing_${pairingId}`,
      data: { type: "pairing_status_update" },
      android: { priority: "high" },
      apns: {
        headers: { "apns-priority": "5", "apns-push-type": "background" },
        payload: { aps: { "content-available": 1 } },
      },
    });
  },
);
