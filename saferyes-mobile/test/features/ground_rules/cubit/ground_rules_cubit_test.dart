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
      expect(s.rules, [
        'Condoms, every time',
        'Check in before anything new',
        '“Yellow” means pause, no questions',
      ]);
      expect(s.stamp, 'May 12');
      expect(s.rowSub, '3 rules · confirmed May 12');
      expect(s.flowSub, '3 of them, as you agreed on May 12.');
      expect(s.dirty, isFalse);
      expect(s.awaiting, isFalse);
      expect(s.sendEnabled, isFalse);
    });

    test('awaiting row sub', () {
      const s = GroundRulesState(awaiting: true);
      expect(s.rowSub, 'Change sent — waiting for Sam');
    });
  });

  group('suggestions by sex pairing', () {
    test('female + male (default) includes "No anal sex"', () {
      const s = GroundRulesState();
      expect(s.suggestions.map((final sg) => sg.text), [
        'No choking',
        'No anal sex',
        'Phones stay out of reach',
        'No photos, ever',
        'Nothing new without a sober yes',
      ]);
      expect(s.suggestions[0].hasInfo, isTrue);
      expect(s.suggestions[1].hasInfo, isTrue);
      expect(s.suggestions[2].hasInfo, isFalse);
    });

    test('male + female also counts as different-sex', () {
      const s = GroundRulesState(mySex: GrSex.male, samSex: GrSex.female);
      expect(s.suggestions.map((final sg) => sg.text), contains('No anal sex'));
    });

    test('female + female omits "No anal sex"', () {
      const s = GroundRulesState(samSex: GrSex.female);
      expect(s.suggestions.map((final sg) => sg.text), [
        'No choking',
        'Phones stay out of reach',
        'No photos, ever',
        'Nothing new without a sober yes',
      ]);
    });

    test('male + male omits "No anal sex"', () {
      const s = GroundRulesState(mySex: GrSex.male);
      expect(
        s.suggestions.map((final sg) => sg.text),
        isNot(contains('No anal sex')),
      );
    });

    blocTest<GroundRulesCubit, GroundRulesState>(
      'setSexes recomputes the suggestion list',
      build: GroundRulesCubit.new,
      act: (final cubit) =>
          cubit.setSexes(mySex: GrSex.female, samSex: GrSex.female),
      verify: (final cubit) => expect(
        cubit.state.suggestions.map((final sg) => sg.text),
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
        expect(cubit.state.view, GrView.edit);
      },
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'deleting a rule filters it out and marks dirty',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit.deleteRule(1),
      verify: (final cubit) {
        expect(cubit.state.rules, [
          'Condoms, every time',
          '“Yellow” means pause, no questions',
        ]);
        expect(cubit.state.dirty, isTrue);
      },
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'deleting an out-of-range index is a no-op',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit.deleteRule(7),
      expect: () => const <GroundRulesState>[],
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'add is guarded on a non-blank trimmed input',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit
        ..newRuleChanged('   ')
        ..addRule(),
      verify: (final cubit) {
        expect(cubit.state.rules.length, 3);
        expect(cubit.state.dirty, isFalse);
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
        expect(cubit.state.newRule, '');
        expect(cubit.state.dirty, isTrue);
      },
    );
  });

  group('suggestions and info screens', () {
    blocTest<GroundRulesCubit, GroundRulesState>(
      'tapping a new suggestion adds it, marks dirty, returns to edit',
      build: GroundRulesCubit.new,
      seed: () => const GroundRulesState(view: GrView.infoChoking),
      act: (final cubit) => cubit.tapSuggestion(grSuggestChoking),
      verify: (final cubit) {
        expect(cubit.state.rules.last, 'No choking');
        expect(cubit.state.dirty, isTrue);
        expect(cubit.state.view, GrView.edit);
      },
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'tapping an already-present suggestion just returns to edit — no '
      'duplicate, not dirty',
      build: GroundRulesCubit.new,
      seed: () => const GroundRulesState(
        view: GrView.infoChoking,
        rules: [
          'Condoms, every time',
          'Check in before anything new',
          '“Yellow” means pause, no questions',
          'No choking',
        ],
      ),
      act: (final cubit) => cubit.tapSuggestion(grSuggestChoking),
      verify: (final cubit) {
        expect(
          cubit.state.rules.where((final r) => r == 'No choking').length,
          1,
        );
        expect(cubit.state.dirty, isFalse);
        expect(cubit.state.view, GrView.edit);
      },
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'info screens open and back out to edit',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit
        ..openChokingInfo()
        ..infoBack()
        ..openAnalInfo(),
      verify: (final cubit) => expect(cubit.state.view, GrView.infoAnal),
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'addChoking / addAnal add from the info screens',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit
        ..openAnalInfo()
        ..addAnal(),
      verify: (final cubit) {
        expect(cubit.state.rules.last, 'No anal sex');
        expect(cubit.state.view, GrView.edit);
      },
    );
  });

  group('send → sent → awaiting → Sam confirms', () {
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
      verify: (final cubit) => expect(cubit.state.view, GrView.sent),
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
        expect(cubit.state.awaiting, isTrue);
        expect(cubit.state.view, GrView.edit);
        expect(cubit.state.newRule, '');
        expect(cubit.state.rowSub, 'Change sent — waiting for Sam');
      },
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'closing from edit preserves a previously-set awaiting flag',
      build: GroundRulesCubit.new,
      seed: () => const GroundRulesState(isOpen: true, awaiting: true),
      act: (final cubit) => cubit.dismiss(),
      verify: (final cubit) => expect(cubit.state.awaiting, isTrue),
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      'closing from edit without a send does not set awaiting',
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit
        ..open()
        ..dismiss(),
      verify: (final cubit) => expect(cubit.state.awaiting, isFalse),
    );

    blocTest<GroundRulesCubit, GroundRulesState>(
      "Sam's confirm lands the change and stamps 'today'",
      build: GroundRulesCubit.new,
      act: (final cubit) => cubit
        ..open()
        ..newRuleChanged('No choking')
        ..addRule()
        ..send()
        ..samConfirm(),
      verify: (final cubit) {
        final s = cubit.state;
        expect(s.isOpen, isFalse);
        expect(s.view, GrView.edit);
        expect(s.dirty, isFalse);
        expect(s.awaiting, isFalse);
        expect(s.stamp, 'today');
        expect(s.newRule, '');
        expect(s.rules.length, 4);
        expect(s.rowSub, '4 rules · confirmed today');
      },
    );
  });
}
