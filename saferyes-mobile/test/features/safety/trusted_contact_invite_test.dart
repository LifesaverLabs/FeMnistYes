// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/safety/trusted_contact_invite_service.dart';
import 'package:saferyes/features/safety/cubit/safety_cubit.dart';

class _FakeInvite implements TrustedContactInviteService {
  int calls = 0;
  String? lastMessage;

  @override
  Future<bool> sendInvite(final String message) async {
    calls++;
    lastMessage = message;
    return true;
  }
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  test('inviting a trusted contact actually sends the invite', () async {
    final _FakeInvite invite = _FakeInvite();
    final SafetyCubit cubit = SafetyCubit(invite: invite);

    cubit.trustedContactInvite();
    await _flush();

    expect(invite.calls, 1);
    expect(invite.lastMessage, contains('trusted contact'));
    expect(cubit.state.trustedContactInvited, isTrue);
    await cubit.close();
  });

  test('resending sends the invite again', () async {
    final _FakeInvite invite = _FakeInvite();
    final SafetyCubit cubit = SafetyCubit(invite: invite);

    cubit
      ..trustedContactInvite()
      ..trustedContactResend();
    await _flush();

    expect(invite.calls, 2);
    expect(cubit.state.trustedContactResent, isTrue);
    await cubit.close();
  });

  test(
    'default cubit uses the no-op service (no send in demo/tests)',
    () async {
      final SafetyCubit cubit = SafetyCubit();
      cubit.trustedContactInvite();
      await _flush();
      expect(cubit.state.trustedContactInvited, isTrue);
      await cubit.close();
    },
  );
}
