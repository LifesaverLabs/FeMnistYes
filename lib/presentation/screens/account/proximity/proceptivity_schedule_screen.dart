// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart'
    hide ProceptivitySchedule, ProceptivityState;
import 'package:safeword/models/proceptivity.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/presentation/widgets/proceptivity_status_sheet.dart';
import 'package:safeword/service/partner_device_repository.dart';
import 'package:safeword/service/proceptivity_repository.dart';

/// Weekly Green-window editor (route `/proceptivitySchedule`): recurring
/// times when the schedule makes the effective status Dark or Light Green.
class ProceptivityScheduleScreen extends StatefulWidget {
  const ProceptivityScheduleScreen({
    this.repository,
    this.partnerId,
    super.key,
  });

  /// Injectable for tests; defaults to the encrypted app database.
  final ProceptivityRepository? repository;

  /// Injectable for tests; defaults to the current partner.
  final int? partnerId;

  static const List<String> dayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  State<ProceptivityScheduleScreen> createState() =>
      _ProceptivityScheduleScreenState();
}

class _ProceptivityScheduleScreenState
    extends State<ProceptivityScheduleScreen> {
  ProceptivityRepository? _repository;
  int? _partnerId;
  List<ProceptivityWindow> _windows = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var repository = widget.repository;
    var partnerId = widget.partnerId;
    if (repository == null || partnerId == null) {
      try {
        final database = await SafewordDatabase.instance;
        repository ??= ProceptivityRepository(database);
        partnerId ??= await PartnerDeviceRepository(
          database,
        ).currentPartnerId();
      } catch (e) {
        debugPrint('Schedule screen could not open the database: $e');
        return;
      }
    }
    if (partnerId == null) {
      return;
    }
    final windows = await repository.windows(partnerId: partnerId);
    if (mounted) {
      setState(() {
        _repository = repository;
        _partnerId = partnerId;
        _windows = windows;
      });
    }
  }

  String _format(final int minute) {
    final h = (minute ~/ 60).toString().padLeft(2, '0');
    final m = (minute % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _addWindow() async {
    final repository = _repository;
    final partnerId = _partnerId;
    if (repository == null || partnerId == null) {
      return;
    }
    final result = await showDialog<_NewWindow>(
      context: context,
      builder: (_) => const _AddWindowDialog(),
    );
    if (result == null) {
      return;
    }
    await repository.addWindow(
      partnerId: partnerId,
      dayOfWeek: result.dayOfWeek,
      startMinute: result.startMinute,
      endMinute: result.endMinute,
      status: result.status,
    );
    await _load();
  }

  Future<void> _removeWindow(final ProceptivityWindow window) async {
    await _repository?.removeWindow(scheduleId: window.scheduleId);
    await _load();
  }

  @override
  Widget build(final BuildContext context) => BaseScaffold(
    title: 'Green Schedule',
    canGoBack: true,
    body: _partnerId == null
        ? const Center(child: Text('Add a partner first'))
        : Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Recurring times when your status turns Green '
                  'automatically. A manual selection always wins until it '
                  'expires.',
                ),
              ),
              Expanded(
                child: _windows.isEmpty
                    ? const Center(child: Text('No Green windows yet'))
                    : ListView(
                        children: [
                          for (final window in _windows)
                            ListTile(
                              leading: CircleAvatar(
                                radius: 10,
                                backgroundColor: proceptivityColor(
                                  window.status,
                                ),
                              ),
                              title: Text(
                                '${ProceptivityScheduleScreen.dayNames[window.dayOfWeek]} '
                                '${_format(window.startMinute)}–'
                                '${_format(window.endMinute)}',
                              ),
                              subtitle: Text(window.status.displayName),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                tooltip: 'Remove window',
                                onPressed: () => _removeWindow(window),
                              ),
                            ),
                        ],
                      ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton.icon(
                    onPressed: _addWindow,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Green window'),
                  ),
                ),
              ),
            ],
          ),
  );
}

class _NewWindow {
  const _NewWindow({
    required this.dayOfWeek,
    required this.startMinute,
    required this.endMinute,
    required this.status,
  });

  final int dayOfWeek;
  final int startMinute;
  final int endMinute;
  final ProceptivityStatus status;
}

class _AddWindowDialog extends StatefulWidget {
  const _AddWindowDialog();

  @override
  State<_AddWindowDialog> createState() => _AddWindowDialogState();
}

class _AddWindowDialogState extends State<_AddWindowDialog> {
  int _day = 4; // Friday
  TimeOfDay _start = const TimeOfDay(hour: 20, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 23, minute: 0);
  ProceptivityStatus _status = ProceptivityStatus.lightGreen;

  int get _startMinute => _start.hour * 60 + _start.minute;
  int get _endMinute => _end.hour * 60 + _end.minute;

  Future<void> _pickTime({required final bool start}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: start ? _start : _end,
    );
    if (picked != null) {
      setState(() => start ? _start = picked : _end = picked);
    }
  }

  @override
  Widget build(final BuildContext context) => AlertDialog(
    title: const Text('Add Green window'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DropdownButtonFormField<int>(
          initialValue: _day,
          decoration: const InputDecoration(labelText: 'Day'),
          items: [
            for (var i = 0; i < 7; i++)
              DropdownMenuItem(
                value: i,
                child: Text(ProceptivityScheduleScreen.dayNames[i]),
              ),
          ],
          onChanged: (final day) => setState(() => _day = day ?? _day),
        ),
        const SizedBox(height: 8),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Starts'),
          trailing: TextButton(
            onPressed: () => _pickTime(start: true),
            child: Text(_start.format(context)),
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Ends'),
          trailing: TextButton(
            onPressed: () => _pickTime(start: false),
            child: Text(_end.format(context)),
          ),
        ),
        const SizedBox(height: 8),
        SegmentedButton<ProceptivityStatus>(
          segments: const [
            ButtonSegment(
              value: ProceptivityStatus.lightGreen,
              label: Text('Light Green'),
            ),
            ButtonSegment(
              value: ProceptivityStatus.darkGreen,
              label: Text('Dark Green'),
            ),
          ],
          selected: {_status},
          onSelectionChanged: (final selection) =>
              setState(() => _status = selection.first),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      ElevatedButton(
        onPressed: _endMinute > _startMinute
            ? () => Navigator.of(context).pop(
                _NewWindow(
                  dayOfWeek: _day,
                  startMinute: _startMinute,
                  endMinute: _endMinute,
                  status: _status,
                ),
              )
            : null,
        child: const Text('Add'),
      ),
    ],
  );
}
