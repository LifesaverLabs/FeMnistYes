// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/auth/auth_service.dart';

void main() {
  test('LocalAuthService signs in per provider and signs out', () async {
    final AuthService service = LocalAuthService();
    expect(service.currentUser, isNull);

    final apple = await service.signInWithApple();
    expect(apple!.email, 'you@icloud.com');
    expect(service.currentUser?.uid, apple.uid);

    final google = await service.signInWithGoogle();
    expect(google!.email, 'you@gmail.com');
    expect(google.uid, isNot(apple.uid)); // a fresh session

    final email = await service.signInWithEmail(
      email: 'jess@example.com',
      password: 'hunter2',
      displayName: 'Jess Chen',
    );
    expect(email!.name, 'Jess Chen');
    expect(email.email, 'jess@example.com');
    expect(service.currentUser?.name, 'Jess Chen');

    await service.signOut();
    expect(service.currentUser, isNull);
  });
}
