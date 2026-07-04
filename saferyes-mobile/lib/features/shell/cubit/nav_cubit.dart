// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

/// Bottom navigation tabs (spec 01 §9).
enum SyTab { home, partner, safety, journal, profile }

/// Active bottom tab. Other flows may switch tabs (e.g. the journal's bond
/// milestone card jumps to Partner before opening the certificate).
class NavCubit extends Cubit<SyTab> {
  NavCubit() : super(SyTab.home);

  void go(final SyTab tab) => emit(tab);
}
