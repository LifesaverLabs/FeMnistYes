// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'emergency_event.dart';
part 'emergency_state.dart';

class EmergencyBloc extends Bloc<EmergencyEvent, EmergencyState> {
  EmergencyBloc() : super(EmergencyInitial()) {
    on<EmergencyEvent>((final event, final emit) {
      // TODO(dmc): implement event handler
    });
  }
}
