// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'complete_consent_event.dart';
part 'complete_consent_state.dart';

class CompleteConsentBloc
    extends Bloc<CompleteConsentEvent, CompleteConsentState> {
  CompleteConsentBloc() : super(CompleteConsentInitial()) {
    on<CompleteConsentEvent>((final event, final emit) {
      // TODO(dmc): implement event handler
    });
  }
}
