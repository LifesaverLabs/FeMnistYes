// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:steadyyes/features/user_consents/data/consent_default_documents.dart';
import 'package:steadyyes/features/user_consents/domain/consent_document.dart';
import 'package:steadyyes/features/user_consents/domain/consent_repository.dart';
import 'package:steadyyes/features/user_consents/domain/consent_type.dart';
import 'package:steadyyes/features/user_consents/domain/user_consent.dart';
import 'package:steadyyes/features/user_consents/presentation/bloc/consent_event.dart';
import 'package:steadyyes/features/user_consents/presentation/bloc/consent_state.dart';
import 'package:uuid/uuid.dart';

class ConsentBloc extends Bloc<ConsentEvent, ConsentState> {

  ConsentBloc({required this.repository, required this.userId})
    : super(ConsentInitial()) {
    on<ConsentStartAgeVerification>(_onStartAgeVerification);
    on<ConsentSubmitAge>(_onSubmitAge);
    on<ConsentNavigateNext>(_onNavigateNext);
    on<ConsentNavigatePrevious>(_onNavigatePrevious);
    on<ConsentLoadDocument>(_onLoadDocument);
    on<ConsentScrolledToBottom>(_onScrolledToBottom);
    on<ConsentAcceptDocument>(_onAcceptDocument);
    on<ConsentDeclineDocument>(_onDeclineDocument);
    on<ConsentLoadOptional>(_onLoadOptional);
    on<ConsentToggleOptional>(_onToggleOptional);
    on<ConsentSubmitOptional>(_onSubmitOptional);
    on<ConsentSkipOptional>(_onSkipOptional);
    on<ConsentComplete>(_onComplete);
    on<ConsentRetryFromError>(_onRetryFromError);
    on<ConsentConfirmDecline>(_onConfirmDecline);
    on<ConsentCancelDecline>(_onCancelDecline);
  }
  final ConsentRepository repository;
  final String userId;
  final _uuid = const Uuid();

  // Track progress through consent flow (age verification handled separately in onboarding)
  final List<ConsentTypeId> _mandatoryOrder = [
    ConsentTypeId.termsAndConditions,
    ConsentTypeId.privacyPolicy,
  ];

  int _currentMandatoryIndex = 0;
  final List<UserConsent> _acceptedConsents = [];
  final Map<ConsentTypeId, bool> _optionalSelections = {};

  bool _documentsInitialized = false;

  Future<void> _initializeDefaultDocuments() async {
    if (_documentsInitialized) return;

    try {
      debugPrint('Initializing default consent documents...');

      // Check which documents need to be created
      final documentsToCreate = <ConsentDocument>[];

      for (final typeId in ConsentTypeId.values) {
        final doc = await repository.getCurrentDocument(typeId);
        if (doc == null) {
          final defaultDoc = ConsentDefaultDocuments.getDocument(typeId);
          documentsToCreate.add(defaultDoc);
        }
      }

      // Batch create documents to reduce database operations
      for (final doc in documentsToCreate) {
        await repository.saveDocument(doc);
        debugPrint('Created document: ${doc.title}');
      }

      _documentsInitialized = true;
      debugPrint('Document initialization complete');
    } catch (e) {
      debugPrint('Error initializing default documents: $e');
      rethrow;
    }
  }

  FutureOr<void> _onStartAgeVerification(
    final ConsentStartAgeVerification event,
    final Emitter<ConsentState> emit,
  ) {
    emit(ConsentAgeVerification());
  }

  FutureOr<void> _onSubmitAge(
    final ConsentSubmitAge event,
    final Emitter<ConsentState> emit,
  ) async {
    emit(ConsentLoading());

    try {
      // Small delay to ensure database is available
      await Future<void>.delayed(const Duration(milliseconds: 500));
      // Calculate age
      final now = DateTime.now();
      final age = now.year - event.birthDate.year;
      final hasHadBirthday =
          now.month > event.birthDate.month ||
          (now.month == event.birthDate.month &&
              now.day >= event.birthDate.day);
      final actualAge = hasHadBirthday ? age : age - 1;

      if (actualAge < 18) {
        emit(
          const ConsentAgeVerificationFailed(
            message: 'You must be 18 or older to use Steady Yes!',
          ),
        );
        return;
      }

      // Age verification already confirmed in onboarding flow
      // No need to record separate consent since we have birthdate from personal details
      debugPrint('Age verification passed for user born: ${event.birthDate}');

      // Start with first mandatory consent (Terms & Conditions)
      _currentMandatoryIndex = 0;

      emit(ConsentAgeVerified(birthDate: event.birthDate));

      // Automatically proceed to next step
      add(ConsentNavigateNext());
    } catch (e) {
      emit(
        ConsentError(
          message: 'Failed to verify age: $e',
          previousState: state,
        ),
      );
    }
  }

  FutureOr<void> _onNavigateNext(
    final ConsentNavigateNext event,
    final Emitter<ConsentState> emit,
  ) async {
    try {
      if (_currentMandatoryIndex < _mandatoryOrder.length) {
        final nextType = _mandatoryOrder[_currentMandatoryIndex];

        // Load the next document in the mandatory sequence

        add(ConsentLoadDocument(consentTypeId: nextType));
      } else {
        // All mandatory consents done, show optional
        add(ConsentLoadOptional());
      }
    } catch (e) {
      emit(
        ConsentError(
          message: 'Navigation error: $e',
          previousState: state,
        ),
      );
    }
  }

  FutureOr<void> _onNavigatePrevious(
    final ConsentNavigatePrevious event,
    final Emitter<ConsentState> emit,
  ) {
    if (_currentMandatoryIndex > 0) {
      _currentMandatoryIndex--;
      final previousType = _mandatoryOrder[_currentMandatoryIndex];
      add(ConsentLoadDocument(consentTypeId: previousType));
    }
  }

  FutureOr<void> _onLoadDocument(
    final ConsentLoadDocument event,
    final Emitter<ConsentState> emit,
  ) async {
    emit(ConsentLoading());

    try {
      // Ensure documents are initialized first
      await _initializeDefaultDocuments();

      // Small delay to ensure database operations are complete
      await Future<void>.delayed(const Duration(milliseconds: 100));

      final document = await repository.getCurrentDocument(event.consentTypeId);
      final consentType = ConsentType.fromId(event.consentTypeId);

      if (document == null) {
        throw Exception(
          'No active document found for ${event.consentTypeId.value}',
        );
      }

      emit(
        ConsentDocumentDisplay(
          document: document,
          consentType: consentType,
        ),
      );
    } catch (e) {
      emit(
        ConsentError(
          message: 'Failed to load document: $e',
          previousState: state,
        ),
      );
    }
  }

  FutureOr<void> _onScrolledToBottom(
    final ConsentScrolledToBottom event,
    final Emitter<ConsentState> emit,
  ) {
    if (state is ConsentDocumentDisplay) {
      final currentState = state as ConsentDocumentDisplay;
      emit(currentState.copyWith(hasScrolledToBottom: true, canAccept: true));
    }
  }

  FutureOr<void> _onAcceptDocument(
    final ConsentAcceptDocument event,
    final Emitter<ConsentState> emit,
  ) async {
    emit(ConsentLoading());

    try {
      final consent = await _createConsent(
        documentId: event.documentId,
        action: ConsentAction.accepted,
        method: ConsentMethod.checkbox,
      );

      await repository.recordConsent(consent);
      _acceptedConsents.add(consent);

      // Update progress
      _currentMandatoryIndex++;

      emit(
        ConsentProgress(
          currentStep: _currentMandatoryIndex,
          totalSteps: _mandatoryOrder.length,
          completedConsents: List.from(_acceptedConsents),
        ),
      );

      // Navigate to next
      add(ConsentNavigateNext());
    } catch (e) {
      emit(
        ConsentError(
          message: 'Failed to record consent: $e',
          previousState: state,
        ),
      );
    }
  }

  FutureOr<void> _onDeclineDocument(
    final ConsentDeclineDocument event,
    final Emitter<ConsentState> emit,
  ) async {
    if (state is ConsentDocumentDisplay) {
      final currentState = state as ConsentDocumentDisplay;

      if (currentState.consentType.isMandatory) {
        emit(
          ConsentDeclineWarning(
            consentType: currentState.consentType,
            previousState: currentState,
          ),
        );
      } else {
        // Optional consent can be declined
        try {
          final consent = await _createConsent(
            documentId: event.documentId,
            action: ConsentAction.declined,
            method: ConsentMethod.checkbox,
          );

          await repository.recordConsent(consent);
          _currentMandatoryIndex++;
          add(ConsentNavigateNext());
        } catch (e) {
          emit(
            ConsentError(
              message: 'Failed to record decline: $e',
              previousState: state,
            ),
          );
        }
      }
    }
  }

  FutureOr<void> _onLoadOptional(
    final ConsentLoadOptional event,
    final Emitter<ConsentState> emit,
  ) async {
    emit(ConsentLoading());

    try {
      final optionalTypes = ConsentType.optional;

      // Initialize selections map
      for (final type in optionalTypes) {
        _optionalSelections[type.id] = false;
      }

      emit(
        ConsentOptionalDisplay(
          optionalConsents: optionalTypes,
          selections: Map.from(_optionalSelections),
        ),
      );
    } catch (e) {
      emit(
        ConsentError(
          message: 'Failed to load optional consents: $e',
          previousState: state,
        ),
      );
    }
  }

  FutureOr<void> _onToggleOptional(
    final ConsentToggleOptional event,
    final Emitter<ConsentState> emit,
  ) {
    _optionalSelections[event.consentTypeId] = event.isAccepted;

    if (state is ConsentOptionalDisplay) {
      final currentState = state as ConsentOptionalDisplay;
      emit(currentState.copyWith(selections: Map.from(_optionalSelections)));
    }
  }

  FutureOr<void> _onSubmitOptional(
    final ConsentSubmitOptional event,
    final Emitter<ConsentState> emit,
  ) async {
    emit(ConsentLoading());

    try {
      // Record each selected optional consent
      for (final entry in _optionalSelections.entries) {
        if (entry.value) {
          final document = await repository.getCurrentDocument(entry.key);
          if (document != null) {
            final consent = await _createConsent(
              documentId: document.documentId,
              action: ConsentAction.accepted,
              method: ConsentMethod.checkbox,
            );

            await repository.recordConsent(consent);
            _acceptedConsents.add(consent);
          }
        }
      }

      add(ConsentComplete());
    } catch (e) {
      emit(
        ConsentError(
          message: 'Failed to submit optional consents: $e',
          previousState: state,
        ),
      );
    }
  }

  FutureOr<void> _onSkipOptional(
    final ConsentSkipOptional event,
    final Emitter<ConsentState> emit,
  ) {
    add(ConsentComplete());
  }

  FutureOr<void> _onComplete(
    final ConsentComplete event,
    final Emitter<ConsentState> emit,
  ) {
    emit(ConsentCompleted(acceptedConsents: List.from(_acceptedConsents)));
  }

  FutureOr<void> _onRetryFromError(
    final ConsentRetryFromError event,
    final Emitter<ConsentState> emit,
  ) {
    if (state is ConsentError) {
      final errorState = state as ConsentError;
      if (errorState.previousState != null) {
        emit(errorState.previousState!);
      } else {
        emit(ConsentInitial());
      }
    }
  }

  FutureOr<void> _onConfirmDecline(
    final ConsentConfirmDecline event,
    final Emitter<ConsentState> emit,
  ) {
    // User confirmed they want to decline mandatory consent
    // This means they cannot use the app
    emit(
      const ConsentAgeVerificationFailed(
        message: 'You must accept all required agreements to use Steady Yes!',
      ),
    );
  }

  FutureOr<void> _onCancelDecline(
    final ConsentCancelDecline event,
    final Emitter<ConsentState> emit,
  ) {
    if (state is ConsentDeclineWarning) {
      final warningState = state as ConsentDeclineWarning;
      emit(warningState.previousState);
    }
  }

  // Helper method to create consent with device info
  Future<UserConsent> _createConsent({
    required final String documentId,
    required final ConsentAction action,
    required final ConsentMethod method,
  }) async {
    String? ipAddress;
    String? deviceId;
    String? deviceInfo;
    Position? position;

    try {
      // Get IP address
      final networkInfo = NetworkInfo();
      ipAddress = await networkInfo.getWifiIP();

      // Get device info
      final deviceInfoPlugin = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfoPlugin.androidInfo;
        deviceId = androidInfo.id;
        deviceInfo =
            'Android ${androidInfo.version.release},${androidInfo.model}';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfoPlugin.iosInfo;
        deviceId = iosInfo.identifierForVendor;
        deviceInfo = 'iOS ${iosInfo.systemVersion},${iosInfo.model}';
      }

      // Get location if permission granted
      if (await Geolocator.isLocationServiceEnabled()) {
        final permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse) {
          position = await Geolocator.getCurrentPosition();
        }
      }
    } catch (e) {
      debugPrint('Error getting device info: $e');
    }

    return UserConsent(
      consentId: _uuid.v4(),
      userId: userId,
      documentId: documentId,
      action: action,
      timestamp: DateTime.now(),
      ipAddress: ipAddress,
      deviceId: deviceId,
      deviceInfo: deviceInfo,
      locationLat: position?.latitude,
      locationLon: position?.longitude,
      method: method,
    );
  }
}
