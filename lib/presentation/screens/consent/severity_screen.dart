// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';

class SeverityScreen extends StatefulWidget {
  const SeverityScreen({required this.consentSessionId, super.key});
  final String consentSessionId;

  @override
  State<SeverityScreen> createState() => _SeverityScreenState();
}

class _SeverityScreenState extends State<SeverityScreen> {
  // ...existing fields...
  String _fineDestination = 'charity'; // 'charity' or 'direct'

  String _force = 'Mild';
  int _doghouseValue = 1;
  String _doghouseUnit = 'nights';
  final List<String> _doghouseUnits = ['nights', 'weeks', 'forever'];
  double _fineValue = 20;
  bool _doghouseSelected = false;
  bool _fineSelected = false;
  bool _titleIXSelected = false;
  bool _policeSelected = false;
  String _apologyType = 'Off-the-Record';

  @override
  Widget build(final BuildContext context) => BaseScaffold(
      title: 'Severity of Violation',
      canGoBack: true,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'We understand that your partner hurt you. How strongly do you want to handle this? Clue us in.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 24),
              ToggleButtons(
                isSelected: [
                  _force == 'Mild',
                  _force == 'Firm',
                  _force == 'Forceful',
                ],
                onPressed: (final index) {
                  setState(() {
                    _force = ['Mild', 'Firm', 'Forceful'][index];
                    if (_force == 'Mild') {
                      _apologyType = 'Off-the-Record';
                      _doghouseSelected = true;
                      _doghouseValue = 2;
                      _doghouseUnit = 'nights';
                      _fineSelected = false;
                      _fineValue = 20;
                      _titleIXSelected = false;
                      _policeSelected = false;
                    } else if (_force == 'Firm' || _force == 'Forceful') {
                      _apologyType = 'Recorded';
                      if (_force == 'Firm') {
                        _doghouseSelected = true;
                        _doghouseValue = 2;
                        _doghouseUnit = 'weeks';
                        _fineSelected = true;
                        _fineValue = 50;
                        _titleIXSelected = true;
                        _policeSelected = false;
                      } else if (_force == 'Forceful') {
                        _doghouseSelected = true;
                        _doghouseValue = 1;
                        _doghouseUnit = 'forever';
                        _fineSelected = true;
                        _fineValue = 250;
                        _titleIXSelected = true;
                        _policeSelected = true;
                      }
                    }
                  });
                },
                children: const [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Mild'),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Firm'),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Forceful'),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              const Text(
                'Follow-up Actions',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Request an Apology',
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(
                  left: 32,
                  top: 4,
                  bottom: 8,
                ),
                child: Row(
                  children: [
                    const Text('Type: '),
                    ToggleButtons(
                      isSelected: [
                        _apologyType == 'Off-the-Record',
                        _apologyType == 'Recorded',
                      ],
                      onPressed: (final index) {
                        setState(() {
                          _apologyType = index == 0
                              ? 'Off-the-Record'
                              : 'Recorded';
                        });
                      },
                      children: const [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Text('Off-the-Record'),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Text('Recorded'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              CheckboxListTile(
                value: _doghouseSelected,
                onChanged: (final value) {
                  setState(() {
                    _doghouseSelected = value ?? false;
                  });
                },
                title: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const Text('In the doghouse for'),
                      const SizedBox(width: 8),
                      if (_doghouseUnit != 'forever') ...[
                        DropdownButton<int>(
                          value: _doghouseValue,
                          items: List.generate(14, (final i) => i + 1)
                              .map(
                                (final v) => DropdownMenuItem(
                                  value: v,
                                  child: Text('$v'),
                                ),
                              )
                              .toList(),
                          onChanged: _doghouseSelected
                              ? (final v) => setState(() => _doghouseValue = v ?? 1)
                              : null,
                        ),
                        const SizedBox(width: 8),
                      ],
                      DropdownButton<String>(
                        value: _doghouseUnit,
                        items: _doghouseUnits.map((final unit) => DropdownMenuItem(
                            value: unit,
                            child: Text(unit == 'forever' ? 'forever' : unit),
                          )).toList(),
                        onChanged: _doghouseSelected
                            ? (final v) =>
                                  setState(() => _doghouseUnit = v ?? 'nights')
                            : null,
                      ),
                    ],
                  ),
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              CheckboxListTile(
                value: _fineSelected,
                onChanged: (final value) {
                  setState(() {
                    _fineSelected = value ?? false;
                  });
                },
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Fine your partner'),
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.info_outline, size: 20),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: 'More info',
                          onPressed: () {
                            showDialog<void>(
                              context: context,
                              builder: (final context) => AlertDialog(
                                title: const Text('Where do fines go?'),
                                content: const Text(
                                  'You can choose where the fine goes:\n\n'
                                  '• Direct payment to you (the user), or\n'
                                  '• Donate to sexual assault prevention efforts and survivor charities.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    child: const Text('OK'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        SizedBox(
                          width: 120,
                          child: Slider(
                            value: _fineValue,
                            min: 20,
                            max: 500,
                            divisions: 24,
                            label: '\$${_fineValue.round()}',
                            onChanged: _fineSelected
                                ? (final v) => setState(() => _fineValue = v)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('\$${_fineValue.round()}'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    RadioListTile<String>(
                      title: const Text(
                        'Donate to sexual assault prevention efforts and survivor charities',
                      ),
                      value: 'charity',
                      groupValue: _fineDestination,
                      onChanged: _fineSelected
                          ? (final value) => setState(
                              () => _fineDestination = value ?? 'charity',
                            )
                          : null,
                      dense: true,
                    ),
                    RadioListTile<String>(
                      title: const Text('Direct payment to me'),
                      value: 'direct',
                      groupValue: _fineDestination,
                      onChanged: _fineSelected
                          ? (final value) => setState(
                              () => _fineDestination = value ?? 'charity',
                            )
                          : null,
                      dense: true,
                    ),
                  ],
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              CheckboxListTile(
                value: _titleIXSelected,
                onChanged: (final value) {
                  setState(() {
                    _titleIXSelected = value ?? false;
                  });
                },
                title: Flexible(
                  child: Text(
                    _force == 'Mild'
                        ? 'Escalate to campus Title IX Office for reeducation'
                        : 'Escalate to Title IX Office for reeducation and investigation',
                    overflow: TextOverflow.visible,
                    softWrap: true,
                  ),
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              CheckboxListTile(
                value: _policeSelected,
                onChanged: (final value) {
                  setState(() {
                    _policeSelected = value ?? false;
                  });
                },
                title: const Flexible(
                  child: Text(
                    'File charges with the police',
                    overflow: TextOverflow.visible,
                    softWrap: true,
                  ),
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 24),
              const Divider(),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Do you want to talk to someone to help you choose?',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        // TODO: Implement connect logic
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'We will connect you to someone who can help...',
                            ),
                          ),
                        );
                      },
                      child: const Text('Yes, connect me'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        // Optionally track that user declined
                      },
                      child: const Text("No, I'm good"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Handle submission logic
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Your choices have been saved.'),
                      ),
                    );
                    Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil('/root', (final route) => false);
                  },
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
}
