// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:drift/drift.dart' hide Column;
import 'package:file_selector/file_selector.dart';
import 'package:path_provider/path_provider.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/presentation/screens/health/std_document_viewer_screen.dart';

/// Dialog for uploading and tagging STD test documents
/// Can also be used to edit existing documents by passing [existingDocument]
class StdDocumentUploadDialog extends StatefulWidget {
  const StdDocumentUploadDialog({
    required this.userId,
    this.existingDocument,
    super.key,
  });

  final String userId;

  /// If provided, the dialog will be in edit mode with pre-populated fields
  final StdTestDocument? existingDocument;

  /// Whether this dialog is in edit mode
  bool get isEditMode => existingDocument != null;

  @override
  State<StdDocumentUploadDialog> createState() => _StdDocumentUploadDialogState();
}

class _StdDocumentUploadDialogState extends State<StdDocumentUploadDialog> {
  XFile? _selectedFile;
  DateTime _testDate = DateTime.now();
  DateTime _healthcareVisitDate = DateTime.now();
  bool _isSaving = false;

  // For edit mode: track if a new file was selected
  bool _hasNewFile = false;

  // STI types that can be tested
  static const List<String> _stiTypes = [
    'HIV',
    'Hepatitis B',
    'Hepatitis C',
    'Syphilis',
    'Gonorrhea',
    'Chlamydia',
    'Herpes (HSV-1)',
    'Herpes (HSV-2)',
    'HPV',
    'Trichomoniasis',
    'Other',
  ];

  // Map of selected STIs and their results
  final Map<String, String?> _selectedResults = {};

  // Attestation states
  bool _attestationSawHealthcareWorker = false;
  bool _attestationTookRecommendedTests = false;
  bool _attestationAccurateSummary = false;

  bool get _allAttestationsAccepted =>
      _attestationSawHealthcareWorker &&
      _attestationTookRecommendedTests &&
      _attestationAccurateSummary;

  bool get _hasSelectedTests =>
      _selectedResults.values.any((final r) => r != null);

  /// In edit mode, file is optional (can keep existing); in add mode, file is required
  bool get _canSave {
    final hasFile = widget.isEditMode || _selectedFile != null;
    return hasFile && _hasSelectedTests && _allAttestationsAccepted;
  }

  @override
  void initState() {
    super.initState();
    _loadExistingDocument();
  }

  void _loadExistingDocument() {
    final doc = widget.existingDocument;
    if (doc == null) {
      return;
    }

    // Pre-populate dates
    _testDate = doc.testDate;
    _healthcareVisitDate = doc.healthcareVisitDate;

    // Pre-populate attestations
    _attestationSawHealthcareWorker = doc.attestationSawHealthcareWorker;
    _attestationTookRecommendedTests = doc.attestationTookRecommendedTests;
    _attestationAccurateSummary = doc.attestationAccurateSummary;

    // Pre-populate test results
    try {
      final decoded = jsonDecode(doc.testResultsJson) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        _selectedResults[entry.key] = entry.value.toString();
      }
    } catch (e) {
      debugPrint('Error parsing existing test results: $e');
    }
  }

  Future<void> _pickFile() async {
    try {
      const XTypeGroup pdfTypeGroup = XTypeGroup(
        label: 'PDF Documents',
        extensions: ['pdf'],
        mimeTypes: ['application/pdf'],
      );
      final XFile? result = await openFile(
        acceptedTypeGroups: [pdfTypeGroup],
      );

      if (result != null) {
        setState(() {
          _selectedFile = result;
          _hasNewFile = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking file: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Preview the selected or existing PDF document
  Future<void> _previewPdf() async {
    String? filePath;
    String? fileName;

    if (_selectedFile != null) {
      filePath = _selectedFile!.path;
      fileName = _selectedFile!.name;
    } else if (widget.existingDocument != null) {
      filePath = widget.existingDocument!.filePath;
      fileName = widget.existingDocument!.fileName;
    }

    if (filePath == null || fileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No PDF file available to preview'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Check if file exists
    final file = File(filePath);
    if (!file.existsSync()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF file not found'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Navigate to the PDF viewer
    if (mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (final context) => StdDocumentViewerScreen(
            filePath: filePath!,
            documentName: fileName!,
          ),
        ),
      );
    }
  }

  Future<void> _selectDate({required final bool isTestDate}) async {
    final initialDate = isTestDate ? _testDate : _healthcareVisitDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      helpText: isTestDate ? 'Select Test Date' : 'Select Healthcare Visit Date',
    );

    if (picked != null) {
      setState(() {
        if (isTestDate) {
          _testDate = picked;
        } else {
          _healthcareVisitDate = picked;
        }
      });
    }
  }

  Future<void> _saveDocument() async {
    debugPrint('_saveDocument: Starting save, canSave=$_canSave, isEditMode=${widget.isEditMode}');
    if (!_canSave) {
      debugPrint('_saveDocument: Cannot save, returning early');
      return;
    }

    // In add mode, file is required
    if (!widget.isEditMode && _selectedFile == null) {
      debugPrint('_saveDocument: No file selected in add mode, returning early');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final db = await SafewordDatabase.instance;
      debugPrint('_saveDocument: Got database instance');

      // Build test results JSON
      final testResults = <String, String>{};
      for (final entry in _selectedResults.entries) {
        if (entry.value != null) {
          testResults[entry.key] = entry.value!;
        }
      }
      final testResultsJson = jsonEncode(testResults);
      debugPrint('_saveDocument: testResultsJson=$testResultsJson');

      if (widget.isEditMode) {
        // UPDATE existing document
        debugPrint('_saveDocument: Updating existing document');
        await _updateExistingDocument(db, testResultsJson);
      } else {
        // INSERT new document
        debugPrint('_saveDocument: Inserting new document for userId=${widget.userId}');
        await _insertNewDocument(db, testResultsJson);
      }

      debugPrint('_saveDocument: Database operation completed successfully');
      if (mounted) {
        debugPrint('_saveDocument: Popping dialog with result=true');
        Navigator.pop(context, true);
      }
    } catch (e) {
      debugPrint('_saveDocument: ERROR - $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving document: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  /// Ensures the std_test_documents table exists before operations
  /// This is a safety net for users whose migration may not have run properly
  Future<void> _ensureTableExists(final SafewordDatabase db) async {
    try {
      // Check if table exists
      final result = await db.customSelect(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='std_test_documents'",
      ).get();

      if (result.isEmpty) {
        debugPrint('std_test_documents table missing - creating it now');
        // Create the table
        await db.customStatement('''
          CREATE TABLE IF NOT EXISTS std_test_documents (
            document_id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL CHECK(length(user_id) >= 8 AND length(user_id) <= 64),
            file_name TEXT NOT NULL CHECK(length(file_name) >= 1 AND length(file_name) <= 255),
            file_path TEXT NOT NULL,
            file_size_bytes INTEGER NOT NULL CHECK(file_size_bytes >= 0),
            test_date TEXT NOT NULL,
            healthcare_visit_date TEXT NOT NULL,
            test_results_json TEXT NOT NULL,
            attestation_saw_healthcare_worker INTEGER NOT NULL DEFAULT 0,
            attestation_took_recommended_tests INTEGER NOT NULL DEFAULT 0,
            attestation_accurate_summary INTEGER NOT NULL DEFAULT 0,
            attestation_accepted_at TEXT,
            created_at TEXT NOT NULL DEFAULT (datetime('now')),
            updated_at TEXT NOT NULL DEFAULT (datetime('now'))
          )
        ''');
        await db.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_std_test_documents_user
          ON std_test_documents(user_id)
        ''');
        await db.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_std_test_documents_test_date
          ON std_test_documents(test_date)
        ''');
        debugPrint('std_test_documents table created successfully');
      }
    } catch (e) {
      debugPrint('Error ensuring table exists: $e');
      // Don't rethrow - let the actual operation fail with a better error
    }
  }

  Future<void> _insertNewDocument(
    final SafewordDatabase db,
    final String testResultsJson,
  ) async {
    debugPrint('_insertNewDocument: Starting insert for userId=${widget.userId}');
    // Ensure the table exists before inserting
    await _ensureTableExists(db);

    // Get app documents directory
    final appDir = await getApplicationDocumentsDirectory();
    final stdDocsDir = Directory('${appDir.path}/std_documents');
    if (!stdDocsDir.existsSync()) {
      stdDocsDir.createSync(recursive: true);
    }

    // Generate unique file name
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final sanitizedName = _selectedFile!.name
        .replaceAll(RegExp(r'[^\w\-.]'), '_')
        .toLowerCase();
    final newFileName = '${timestamp}_$sanitizedName';
    final newFilePath = '${stdDocsDir.path}/$newFileName';

    // Copy file to app documents
    final sourceFile = File(_selectedFile!.path);
    final fileSizeBytes = await sourceFile.length();
    await sourceFile.copy(newFilePath);
    debugPrint('_insertNewDocument: File copied to $newFilePath');

    // Save to database
    final insertedId = await db.into(db.stdTestDocuments).insert(
          StdTestDocumentsCompanion.insert(
            userId: widget.userId,
            fileName: _selectedFile!.name,
            filePath: newFilePath,
            fileSizeBytes: fileSizeBytes,
            testDate: _testDate,
            healthcareVisitDate: _healthcareVisitDate,
            testResultsJson: testResultsJson,
            attestationSawHealthcareWorker: Value(_attestationSawHealthcareWorker),
            attestationTookRecommendedTests: Value(_attestationTookRecommendedTests),
            attestationAccurateSummary: Value(_attestationAccurateSummary),
            attestationAcceptedAt: Value(DateTime.now()),
          ),
        );
    debugPrint('_insertNewDocument: Insert completed, documentId=$insertedId');
  }

  Future<void> _updateExistingDocument(
    final SafewordDatabase db,
    final String testResultsJson,
  ) async {
    // Ensure the table exists before updating
    await _ensureTableExists(db);

    final existingDoc = widget.existingDocument!;
    String filePath = existingDoc.filePath;
    String fileName = existingDoc.fileName;
    int fileSizeBytes = existingDoc.fileSizeBytes;

    // If a new file was selected, copy it and update file info
    if (_hasNewFile && _selectedFile != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final stdDocsDir = Directory('${appDir.path}/std_documents');
      if (!stdDocsDir.existsSync()) {
        stdDocsDir.createSync(recursive: true);
      }

      // Generate unique file name
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final sanitizedName = _selectedFile!.name
          .replaceAll(RegExp(r'[^\w\-.]'), '_')
          .toLowerCase();
      final newFileName = '${timestamp}_$sanitizedName';
      filePath = '${stdDocsDir.path}/$newFileName';
      fileName = _selectedFile!.name;

      // Copy new file
      final sourceFile = File(_selectedFile!.path);
      fileSizeBytes = await sourceFile.length();
      await sourceFile.copy(filePath);

      // Delete old file
      try {
        final oldFile = File(existingDoc.filePath);
        if (oldFile.existsSync()) {
          oldFile.deleteSync();
        }
      } catch (e) {
        debugPrint('Warning: Could not delete old file: $e');
      }
    }

    // Update database record
    await (db.update(db.stdTestDocuments)
          ..where((final t) => t.documentId.equals(existingDoc.documentId)))
        .write(
      StdTestDocumentsCompanion(
        fileName: Value(fileName),
        filePath: Value(filePath),
        fileSizeBytes: Value(fileSizeBytes),
        testDate: Value(_testDate),
        healthcareVisitDate: Value(_healthcareVisitDate),
        testResultsJson: Value(testResultsJson),
        attestationSawHealthcareWorker: Value(_attestationSawHealthcareWorker),
        attestationTookRecommendedTests: Value(_attestationTookRecommendedTests),
        attestationAccurateSummary: Value(_attestationAccurateSummary),
        attestationAcceptedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  String _formatDate(final DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(final BuildContext context) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.isEditMode ? Icons.edit : Icons.upload_file,
                      color: Colors.blue,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.isEditMode ? 'Edit Test Results' : 'Add Test Results',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context, false),
                    ),
                  ],
                ),
              ),
              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // File picker
                      Row(
                        children: [
                          Text(
                            widget.isEditMode
                                ? 'PDF Document (optional - tap to replace)'
                                : 'PDF Document',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: _pickFile,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _selectedFile != null ||
                                        widget.existingDocument != null
                                    ? Icons.picture_as_pdf
                                    : Icons.upload_file,
                                color: _selectedFile != null ||
                                        widget.existingDocument != null
                                    ? Colors.red
                                    : Colors.grey,
                                size: 32,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _selectedFile?.name ??
                                          widget.existingDocument?.fileName ??
                                          'Tap to select PDF',
                                      style: TextStyle(
                                        color: _selectedFile != null ||
                                                widget.existingDocument != null
                                            ? Colors.black
                                            : Colors.grey,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (_hasNewFile && _selectedFile != null)
                                      Text(
                                        'New file selected',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.green.shade700,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (_selectedFile != null ||
                                  widget.existingDocument != null)
                                IconButton(
                                  icon: const Icon(
                                    Icons.visibility,
                                    size: 20,
                                    color: Colors.blue,
                                  ),
                                  tooltip: 'Preview PDF',
                                  onPressed: _previewPdf,
                                ),
                              if (_selectedFile != null)
                                IconButton(
                                  icon: const Icon(Icons.clear, size: 20),
                                  onPressed: () => setState(() {
                                    _selectedFile = null;
                                    _hasNewFile = false;
                                  }),
                                ),
                            ],
                          ),
                        ),
                      ),
                      // Preview hint text
                      if (_selectedFile != null ||
                          widget.existingDocument != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 14,
                                color: Colors.blue.shade600,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Tap the eye icon to preview PDF and verify test details',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue.shade600,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),

                      // Date pickers
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Healthcare Visit Date',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                InkWell(
                                  onTap: () =>
                                      _selectDate(isTestDate: false),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      border:
                                          Border.all(color: Colors.grey.shade300),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.calendar_today,
                                            size: 18),
                                        const SizedBox(width: 8),
                                        Text(_formatDate(_healthcareVisitDate)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Test Date',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                InkWell(
                                  onTap: () => _selectDate(isTestDate: true),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      border:
                                          Border.all(color: Colors.grey.shade300),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.calendar_today,
                                            size: 18),
                                        const SizedBox(width: 8),
                                        Text(_formatDate(_testDate)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // STI selection
                      const Text(
                        'Select STIs tested in this document:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: _stiTypes.map((final sti) {
                            final isSelected = _selectedResults[sti] != null;
                            return Column(
                              children: [
                                CheckboxListTile(
                                  value: isSelected,
                                  onChanged: (final checked) {
                                    setState(() {
                                      if (checked ?? false) {
                                        _selectedResults[sti] = 'negative';
                                      } else {
                                        _selectedResults.remove(sti);
                                      }
                                    });
                                  },
                                  title: Text(sti),
                                  dense: true,
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                ),
                                if (isSelected)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 48,
                                      right: 16,
                                      bottom: 8,
                                    ),
                                    child: Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        _buildResultChip(sti, 'negative'),
                                        _buildResultChip(sti, 'positive'),
                                        _buildResultChip(sti, 'pending'),
                                      ],
                                    ),
                                  ),
                                if (sti != _stiTypes.last)
                                  Divider(
                                    height: 1,
                                    color: Colors.grey.shade200,
                                  ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Attestations
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _allAttestationsAccepted
                              ? Colors.green.shade50
                              : Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _allAttestationsAccepted
                                ? Colors.green.shade200
                                : Colors.amber.shade200,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.gavel,
                                  color: _allAttestationsAccepted
                                      ? Colors.green
                                      : Colors.amber.shade700,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Honor Code Attestations',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'All three attestations are required:',
                              style: TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 8),
                            CheckboxListTile(
                              value: _attestationSawHealthcareWorker,
                              onChanged: (final v) => setState(
                                () => _attestationSawHealthcareWorker = v ?? false,
                              ),
                              title: const Text(
                                'I visited a healthcare worker on the specified date(s) for STI/STD testing.',
                                style: TextStyle(fontSize: 13),
                              ),
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.zero,
                            ),
                            CheckboxListTile(
                              value: _attestationTookRecommendedTests,
                              onChanged: (final v) => setState(
                                () => _attestationTookRecommendedTests = v ?? false,
                              ),
                              title: const Text(
                                'I took every STI/STD test that was medically recommended by my healthcare provider.',
                                style: TextStyle(fontSize: 13),
                              ),
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.zero,
                            ),
                            CheckboxListTile(
                              value: _attestationAccurateSummary,
                              onChanged: (final v) => setState(
                                () => _attestationAccurateSummary = v ?? false,
                              ),
                              title: const Text(
                                'I have accurately summarized the PDF contents. Misrepresentation constitutes fraud.',
                                style: TextStyle(fontSize: 13),
                              ),
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Footer
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(12),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _canSave && !_isSaving ? _saveDocument : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(widget.isEditMode ? 'Update Document' : 'Save Document'),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildResultChip(final String sti, final String result) {
    final isSelected = _selectedResults[sti] == result;
    Color chipColor;
    switch (result) {
      case 'negative':
        chipColor = Colors.green;
      case 'positive':
        chipColor = Colors.red;
      case 'pending':
        chipColor = Colors.orange;
      default:
        chipColor = Colors.grey;
    }

    return InkWell(
      onTap: () => setState(() => _selectedResults[sti] = result),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? chipColor : Colors.transparent,
          border: Border.all(color: chipColor),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          result.substring(0, 1).toUpperCase() + result.substring(1),
          style: TextStyle(
            fontSize: 12,
            color: isSelected ? Colors.white : chipColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
