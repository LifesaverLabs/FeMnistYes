import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'quick_consent_event.dart';
part 'quick_consent_state.dart';

class QuickConsentBloc extends Bloc<QuickConsentEvent, QuickConsentState> {
  QuickConsentBloc() : super(QuickConsentInitial()) {
    on<QuickConsentEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
