// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:saferyes/data/services/push/cloud_relay_transport.dart';

/// A [CloudRelayGateway] backed by Cloud Firestore: the couple's sealed frames
/// live under `pairings/<linkId>/relay/<autoId>` as base64 ciphertext the server
/// cannot read. A Cloud Function watching that path fans out an FCM wake to the
/// `pairing_<linkId>` topic (MANDATORY_INTEGRATION_SETUP). The consumer deletes
/// each frame after reading it, so it is delivered exactly once and doesn't
/// pile up. Device-only — requires Firestore enabled on the project.
class FirestoreCloudRelayGateway implements CloudRelayGateway {
  FirestoreCloudRelayGateway({
    required final String linkId,
    final FirebaseFirestore? firestore,
  }) : _relay = (firestore ?? FirebaseFirestore.instance)
           .collection('pairings')
           .doc(linkId)
           .collection('relay');

  final CollectionReference<Map<String, dynamic>> _relay;

  @override
  Future<void> publish({
    required final String fromDeviceId,
    required final Uint8List sealed,
  }) async {
    await _relay.add(<String, Object?>{
      'from': fromDeviceId,
      'sealed': base64Encode(sealed),
      'at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Stream<Uint8List> incoming({required final String ownDeviceId}) =>
      _relay.snapshots().asyncExpand((final snapshot) async* {
        for (final DocumentChange<Map<String, dynamic>> change
            in snapshot.docChanges) {
          if (change.type != DocumentChangeType.added) {
            continue;
          }
          final Map<String, dynamic>? data = change.doc.data();
          // Skip our own echoes; only the OTHER device's frames are inbound.
          if (data == null || data['from'] == ownDeviceId) {
            continue;
          }
          final Object? sealed = data['sealed'];
          if (sealed is! String) {
            continue;
          }
          Uint8List bytes;
          try {
            bytes = base64Decode(sealed);
          } on FormatException {
            continue;
          }
          yield bytes;
          // Delivered once: the consumer (non-author) cleans it up so it never
          // re-applies on the next snapshot / app restart.
          unawaited(
            change.doc.reference.delete().catchError((final Object _) {
              debugPrint('[CloudRelay] delete of consumed frame failed');
            }),
          );
        }
      });
}
