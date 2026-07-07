// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/ground_rules/cubit/ground_rules_copy.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_state.dart';

void main() {
  group('defaults', () {
    test('starts with GR_DEF, May 12 stamp, and derived subs', () {
      const s = GroundRulesState();
      expect(s.rules, groundRulesDefaultRules);
      expect(s.rules, hasLength(10));
      expect(s.confirmStamp, 'May 12');
      expect(s.rowSub, '10 rules · confirmed May 12');
      expect(s.flowSub, '10 of them, as you agreed on May 12.');
      expect(s.hasUnsentChanges, isFalse);
      expect(s.awaitingPartner, isFalse);
      expect(s.sendEnabled, isFalse);
    });

    test('awaiting row sub', () {
      const s = GroundRulesState(awaitingPartner: true);
      expect(s.rowSub, 'Change sent — waiting for your partner');
    });
  });

  group('suggestions by sex pairing', () {
    test('female + male (default) includes "No anal sex"', () {
      const s = GroundRulesState();
      expect(s.suggestions.map((final suggestion) => suggestion.text), [
        'No choking',
        'No anal sex',
        'Phones stay out of reach',
        'No photos, ever',
        'Nothing new without a sober yes',
        'Fresh STI results before we go further',
        'Morning-after text, always',
        'If it’s over, we say so — no ghosting',
        'Exes come up before they come around',
      ]);
      expect(s.suggestions[0].hasInfo, isTrue);
      expect(s.suggestions[1].hasInfo, isTrue);
      expect(s.suggestions[2].hasInfo, isFalse);
    });

    test('male + female also counts as different-sex', () {
      const s = GroundRulesState(mySex: Sex.male, partnerSex: Sex.female);
      expect(
        s.suggestions.map((final suggestion) => suggestion.text),
        contains('No anal sex'),
      );
    });

    test('female + female omits "No anal sex"', () {
      const s = GroundRulesState(partnerSex: Sex.female);
      expect(s.suggestions.map((final suggestion) => suggestion.text), [
        'No choking',
        'Phones stay out of reach',
        'No photos, ever',
        'Nothing new without a sober yes',
        'Fresh STI results before we go further',
        'Morning-after text, always',
        'If it’s over, we say so — no ghosting',
        'Exes come up before they come around',
      ]);
    });

    test('male + male omits "No anal sex"', () {
      const s = GroundRulesState(mySex: Sex.male);
      expect(
        s.suggestions.map((final suggestion) => suggestion.text),
        isNot(contains('No anal sex')),
      );
    });

    blocTest<GroundRulesCubit, GroundRulesState>(
      'setSexes recomputes the suggestion list',
      build: GroundRulesCubit.new,
      act: (final cubit) =>
          cubit.setSexes(mySex: Sex.female, partnerSex: Sex.female),
      verify: (final cubit) => expect(
        cubit.state.suggestions.map((final suggestion) => suggestion.text),
        isNot(contains('No anal sex')),
      ),
    );
  });

  group('editing', () {
    blocTest<GroundRulesCubit, GroundRulesState>(
      'open shows the edit view',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit.open(),
      verify: (final cubit) {
        expect(cubit.state.isOpen, isTrue);
        expect(cubit.state.view, GroundRulesView.edit);
      },
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'deleting a rule filters it out and marks dirty',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit.deleteRule(1),
      verify: (final cubit) {
        expect(cubit.state.rules, [
          for (var i = 0; i < groundRulesDefaultRules.length; i++)
            if (i != 1) groundRulesDefaultRules[i],
        ]);
        expect(cubit.state.hasUnsentChanges, isTrue);
      },
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'deleting an out-of-range index is a no-op',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit.deleteRule(99),
      expect: () => const <GroundRulesState>[],
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'add is guarded on a non-blank trimmed input',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit
        ..newRuleChanged('   ')
        ..addRule(),
      verify: (final cubit) {
        expect(cubit.state.rules.length, groundRulesDefaultRules.length);
        expect(cubit.state.hasUnsentChanges, isFalse);
      },
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'add trims, appends, clears the input, and marks dirty',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit
        ..newRuleChanged('  Lights stay on  ')
        ..addRule(),
      verify: (final cubit) {
        expect(cubit.state.rules.last, 'Lights stay on');
        expect(cubit.state.newRuleInput, '');
        expect(cubit.state.hasUnsentChanges, isTrue);
      },
    );
  });

  group('suggestions and info screens', () {
    blocTest<GroundRulesCubit, GroundRulesState>(
      'tapping a new suggestion adds it, marks dirty, returns to edit',
      build: GroundRulesCubit.new,
      seed: () => const GroundRulesState(view: GroundRulesView.infoChoking),
      act: (final cubit) => cubit.tapSuggestion(groundRulesSuggestChoking),
      verify: (final cubit) {
        expect(cubit.state.rules.last, 'No choking');
        expect(cubit.state.hasUnsentChanges, isTrue);
        expect(cubit.state.view, GroundRulesView.edit);
      },
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'tapping an already-present suggestion just returns to edit — no '
      'duplicate, not dirty',
      build: GroundRulesCubit.new,
      seed: () => const GroundRulesState(
        view: GroundRulesView.infoChoking,
        rules: [
          'Condoms, every time',
          'Check in before anything new',
          '“Yellow” means pause, no questions',
          'No choking',
        ],
      ),
      act: (final cubit) => cubit.tapSuggestion(groundRulesSuggestChoking),
      verify: (final cubit) {
        expect(
          cubit.state.rules.where((final rule) => rule == 'No choking').length,
          1,
        );
        expect(cubit.state.hasUnsentChanges, isFalse);
        expect(cubit.state.view, GroundRulesView.edit);
      },
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'info screens open and back out to edit',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit
        ..openChokingInfo()
        ..infoBack()
        ..openAnalInfo(),
      verify: (final cubit) =>
          expect(cubit.state.view, GroundRulesView.infoAnal),
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'addChoking / addAnal add from the info screens',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit
        ..openAnalInfo()
        ..addAnal(),
      verify: (final cubit) {
        expect(cubit.state.rules.last, 'No anal sex');
        expect(cubit.state.view, GroundRulesView.edit);
      },
    );
  });

  group('send → sent → awaiting → partner confirms', () {
    blocTest<GroundRulesCubit, GroundRulesState>(
      'send is guarded on dirty',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit.send(),
      expect: () => const <GroundRulesState>[],
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'send shows the sent view when dirty',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit
        ..deleteRule(0)
        ..send(),
      verify: (final cubit) => expect(cubit.state.view, GroundRulesView.sent),
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'closing after sending keeps the awaiting flag',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit
        ..open()
        ..deleteRule(0)
        ..send()
        ..dismiss(),
      verify: (final cubit) {
        expect(cubit.state.isOpen, isFalse);
        expect(cubit.state.awaitingPartner, isTrue);
        expect(cubit.state.view, GroundRulesView.edit);
        expect(cubit.state.newRuleInput, '');
        expect(cubit.state.rowSub, 'Change sent — waiting for your partner');
      },
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'closing from edit preserves a previously-set awaiting flag',
      build: GroundRulesCubit.new,
      seed: () => const GroundRulesState(isOpen: true, awaitingPartner: true),
      act: (final cubit) => cubit.dismiss(),
      verify: (final cubit) => expect(cubit.state.awaitingPartner, isTrue),
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'closing from edit without a send does not set awaiting',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit
        ..open()
        ..dismiss(),
      verify: (final cubit) => expect(cubit.state.awaitingPartner, isFalse),
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      "the partner's confirm lands the change and stamps 'today'",
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit
        ..open()
        ..newRuleChanged('No choking')
        ..addRule()
        ..send()
        ..partnerConfirm(),
      verify: (final cubit) {
        final s = cubit.state;
        expect(s.isOpen, isFalse);
        expect(s.view, GroundRulesView.edit);
        expect(s.hasUnsentChanges, isFalse);
        expect(s.awaitingPartner, isFalse);
        expect(s.confirmStamp, 'today');
        expect(s.newRuleInput, '');
        expect(s.rules.length, groundRulesDefaultRules.length + 1);
        expect(s.rowSub, '${groundRulesDefaultRules.length + 1} rules · confirmed today');
      },
    );
  });
}
