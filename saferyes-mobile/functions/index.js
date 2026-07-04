// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/**
 * Couple-relay push fan-out (APP-316).
 *
 * When either partner appends a sealed sync frame to their couple's relay
 * (`pairings/<linkId>/relay/<frameId>`), send a data-only FCM message to the
 * pairing's topic so the OTHER phone wakes, runs its Firestore listener, and
 * pulls + decrypts the frame — even while backgrounded and apart (so BLE can't
 * connect).
 *
 * The payload is deliberately content-free: the relay frame is AES-256-GCM
 * ciphertext the server cannot read, and this function forwards none of it. The
 * push exists purely to wake the partner's app; the writer's own device ignores
 * the wake (it authored the frame) and the app decrypts the frame client-side.
 */

const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { getMessaging } = require("firebase-admin/messaging");
const { initializeApp } = require("firebase-admin/app");

initializeApp();

exports.onCoupleRelayFrame = onDocumentCreated(
  "pairings/{linkId}/relay/{frameId}",
  async (event) => {
    const linkId = event.params.linkId;
    await getMessaging().send({
      topic: `pairing_${linkId}`,
      // Content-free wake — the actual (encrypted) frame is read from Firestore.
      data: { type: "couple_relay" },
      android: { priority: "high" },
      apns: {
        headers: { "apns-priority": "10", "apns-push-type": "background" },
        payload: { aps: { "content-available": 1 } },
      },
    });
  },
);
