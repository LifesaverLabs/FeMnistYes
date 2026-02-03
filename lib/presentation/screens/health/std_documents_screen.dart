// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/presentation/screens/health/widgets/std_document_upload_dialog.dart';
import 'package:safeword/presentation/screens/health/widgets/std_reminder_settings_card.dart';

/// Screen for managing STD test document uploads
/// Part of the "STItrust and verify" feature
class StdDocumentsScreen extends StatefulWidget {
  const StdDocumentsScreen({super.key});

  @override
  State<StdDocumentsScreen> createState() => _StdDocumentsScreenState();
}

class _StdDocumentsScreenState extends State<StdDocumentsScreen> {
  List<StdTestDocument> _documents = [];
  bool _isLoading = true;
  String? _userId;
  static const int _maxDocuments = 10;

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    debugPrint('_loadDocuments: Starting load...');
    setState(() => _isLoading = true);

    try {
      final db = await SafewordDatabase.instance;
      _userId = await db.getCurrentUserId();
      debugPrint('_loadDocuments: userId = $_userId');

      if (_userId != null) {
        final documents = await db
            .select(db.stdTestDocuments)
            .get();
        debugPrint('_loadDocuments: Total documents in DB = ${documents.length}');
        for (final doc in documents) {
          debugPrint('_loadDocuments: Doc ${doc.documentId} userId=${doc.userId} file=${doc.fileName}');
        }

        // Filter by userId and sort by test date descending
        final userDocuments = documents
            .where((final doc) => doc.userId == _userId)
            .toList()
          ..sort((final a, final b) => b.testDate.compareTo(a.testDate));
        debugPrint('_loadDocuments: Filtered to ${userDocuments.length} docs for user $_userId');

        setState(() {
          _documents = userDocuments;
          _isLoading = false;
        });
        debugPrint('_loadDocuments: setState called, _documents.length = ${_documents.length}');
      } else {
        debugPrint('_loadDocuments: userId is null, cannot load documents');
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('Error loading STD documents: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteDocument(final StdTestDocument document) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (final context) => AlertDialog(
        title: const Text('Delete Document?'),
        content: Text(
          'Are you sure you want to delete "${document.fileName}"? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      try {
        // Delete the file from disk
        final file = File(document.filePath);
        if (file.existsSync()) {
          file.deleteSync();
        }

        // Delete from database
        final db = await SafewordDatabase.instance;
        await (db.delete(db.stdTestDocuments)
              ..where((final t) => t.documentId.equals(document.documentId)))
            .go();

        await _loadDocuments();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Document deleted'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting document: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _openDocument(final StdTestDocument document) {
    Navigator.pushNamed(
      context,
      '/stdDocumentViewer',
      arguments: {
        'filePath': document.filePath,
        'documentName': document.fileName,
      },
    );
  }

  Future<void> _showUploadDialog() async {
    debugPrint('_showUploadDialog: Starting, userId=$_userId');
    if (_userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please create a profile first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (final context) => StdDocumentUploadDialog(userId: _userId!),
    );

    debugPrint('_showUploadDialog: Dialog returned result=$result');
    if (result ?? false) {
      debugPrint('_showUploadDialog: Calling _loadDocuments...');
      await _loadDocuments();
      debugPrint('_showUploadDialog: _loadDocuments completed, _documents.length=${_documents.length}');
    }
  }

  Future<void> _editDocument(final StdTestDocument document) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (final context) => StdDocumentUploadDialog(
        userId: _userId!,
        existingDocument: document,
      ),
    );

    if (result ?? false) {
      await _loadDocuments();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Document updated'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Map<String, String> _parseTestResults(final String json) {
    try {
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      return decoded.map((final k, final v) => MapEntry(k, v.toString()));
    } catch (e) {
      return {};
    }
  }

  Color _getResultColor(final String result) {
    switch (result.toLowerCase()) {
      case 'negative':
        return Colors.green;
      case 'positive':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getResultIcon(final String result) {
    switch (result.toLowerCase()) {
      case 'negative':
        return Icons.check_circle;
      case 'positive':
        return Icons.error;
      case 'pending':
        return Icons.hourglass_empty;
      default:
        return Icons.help_outline;
    }
  }

  Widget _buildDocumentCard(final StdTestDocument document) {
    final testResults = _parseTestResults(document.testResultsJson);
    final negativeCount = testResults.values
        .where((final r) => r.toLowerCase() == 'negative')
        .length;
    final positiveCount = testResults.values
        .where((final r) => r.toLowerCase() == 'positive')
        .length;
    final pendingCount = testResults.values
        .where((final r) => r.toLowerCase() == 'pending')
        .length;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () => _openDocument(document),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.picture_as_pdf, color: Colors.red, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          document.fileName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tested: ${_formatDate(document.testDate)} | '
                          'Visit: ${_formatDate(document.healthcareVisitDate)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                    onPressed: () => _editDocument(document),
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _deleteDocument(document),
                    tooltip: 'Delete',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              // Test results
              ...testResults.entries.map(
                (final entry) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.key,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getResultColor(entry.value).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getResultIcon(entry.value),
                              size: 16,
                              color: _getResultColor(entry.value),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              entry.value.toUpperCase(),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _getResultColor(entry.value),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Summary row
              Text(
                '${testResults.length} tests • '
                '$negativeCount negative'
                '${positiveCount > 0 ? ' • $positiveCount positive' : ''}'
                '${pendingCount > 0 ? ' • $pendingCount pending' : ''}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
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

  Widget _buildEmptyState() => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.folder_open,
                size: 80,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 24),
              const Text(
                'No Medical Records',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Upload your STD test results to share with partners and '
                'keep track of your sexual health.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _showUploadDialog,
                icon: const Icon(Icons.add),
                label: const Text('Add Document'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(final BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Medical Records'),
          actions: [
            if (_documents.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(
                  child: Text(
                    '${_documents.length}/$_maxDocuments',
                    style: TextStyle(
                      color: _documents.length >= _maxDocuments
                          ? Colors.red
                          : Colors.grey[600],
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _documents.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    onRefresh: _loadDocuments,
                    child: ListView(
                      children: [
                        // Header card
                        Card(
                          margin: const EdgeInsets.all(16),
                          color: Colors.blue.shade50,
                          child: const Padding(
                            padding: EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.verified_user,
                                  color: Colors.blue,
                                  size: 32,
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'STItrust and verify',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Upload your test results to build trust '
                                        'and transparency with partners.',
                                        style: TextStyle(fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Reminder settings card
                        if (_userId != null)
                          StdReminderSettingsCard(userId: _userId!),
                        // Document list
                        ..._documents.map(_buildDocumentCard),
                        const SizedBox(height: 80), // Space for FAB
                      ],
                    ),
                  ),
        floatingActionButton: _documents.length < _maxDocuments
            ? FloatingActionButton.extended(
                onPressed: _showUploadDialog,
                icon: const Icon(Icons.add),
                label: const Text('Add Document'),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              )
            : null,
      );
}
