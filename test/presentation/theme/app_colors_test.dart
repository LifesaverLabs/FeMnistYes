// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/presentation/theme/app_colors.dart';

void main() {
  group('AppColors (APP-309)', () {
    test('tokens alias the exact colors the screens shipped with', () {
      // The token migration must be visually a no-op: every token pins
      // the Material color its call sites used before. Re-theming is a
      // deliberate one-file change that shows up in this test.
      expect(AppColors.brand, same(Colors.purple));
      expect(AppColors.brandAccent, same(Colors.pink));
      expect(AppColors.go, same(Colors.green));
      expect(AppColors.caution, same(Colors.amber));
      expect(AppColors.warn, same(Colors.orange));
      expect(AppColors.warnDeep, same(Colors.deepOrange));
      expect(AppColors.stop, same(Colors.red));
    });

    test('tokens keep shade access working', () {
      expect(AppColors.brand.shade300, Colors.purple.shade300);
      expect(AppColors.go[800], Colors.green[800]);
    });
  });
}
