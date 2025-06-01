import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../utilities/encrypted_db_helper.dart';

class DebugDatabaseScreen extends StatefulWidget {
  const DebugDatabaseScreen({super.key});

  @override
  State<DebugDatabaseScreen> createState() => _DebugDatabaseScreenState();
}

class _DebugDatabaseScreenState extends State<DebugDatabaseScreen> {
  final _dbHelper = EncryptedDatabaseHelper();
  final _queryController = TextEditingController();
  List<Map<String, dynamic>> _results = [];
  String _error = '';
  bool _isLoading = false;
  List<String> _tableNames = [];

  @override
  void initState() {
    super.initState();
    _loadTableNames();
    _queryController.text = 'SELECT * FROM speaker_embeddings LIMIT 10';
  }

  Future<void> _loadTableNames() async {
    try {
      final db = await _dbHelper.database;
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"
      );
      setState(() {
        _tableNames = tables.map((t) => t['name'] as String).toList();
      });
    } catch (e) {
      setState(() {
        _error = 'Error loading tables: $e';
      });
    }
  }

  Future<void> _executeQuery() async {
    setState(() {
      _isLoading = true;
      _error = '';
      _results = [];
    });

    try {
      final db = await _dbHelper.database;
      final query = _queryController.text.trim();
      
      if (query.isEmpty) {
        throw Exception('Query cannot be empty');
      }

      // Check if it's a SELECT query
      if (query.toUpperCase().startsWith('SELECT')) {
        final results = await db.rawQuery(query);
        setState(() {
          _results = results;
          _isLoading = false;
        });
      } else {
        // For non-SELECT queries, execute and show affected rows
        final count = await db.rawUpdate(query);
        setState(() {
          _results = [{'Result': 'Query executed successfully. Rows affected: $count'}];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _showTableInfo(String tableName) async {
    try {
      final db = await _dbHelper.database;
      final info = await db.rawQuery('PRAGMA table_info($tableName)');
      
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Table: $tableName'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: info.map((col) {
                return Text(
                  '${col['name']} (${col['type']})${col['pk'] == 1 ? ' PRIMARY KEY' : ''}',
                  style: const TextStyle(fontFamily: 'monospace'),
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () {
                _queryController.text = 'SELECT * FROM $tableName LIMIT 10';
                Navigator.pop(context);
              },
              child: const Text('Query Table'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _exportDatabase() async {
    try {
      final db = await _dbHelper.database;
      final path = db.path;
      
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Database Path'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Database location:'),
              const SizedBox(height: 8),
              SelectableText(
                path,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
              const SizedBox(height: 16),
              const Text(
                'Note: This database is encrypted with SQLCipher. '
                'You need the password from secure storage to open it.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: path));
                Navigator.pop(context);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Path copied to clipboard')),
                  );
                }
              },
              child: const Text('Copy Path'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Debug Tool'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _exportDatabase,
            tooltip: 'Show database path',
          ),
        ],
      ),
      body: Column(
        children: [
          // Tables list
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _tableNames.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: ActionChip(
                    label: Text(_tableNames[index]),
                    onPressed: () => _showTableInfo(_tableNames[index]),
                  ),
                );
              },
            ),
          ),
          const Divider(),
          // Query input
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _queryController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'SQL Query',
                    hintText: 'Enter your SQL query here',
                    border: OutlineInputBorder(),
                  ),
                  style: const TextStyle(fontFamily: 'monospace'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _executeQuery,
                  child: Text(_isLoading ? 'Executing...' : 'Execute Query'),
                ),
              ],
            ),
          ),
          // Error display
          if (_error.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _error,
                style: TextStyle(color: Colors.red.shade900, fontSize: 12),
              ),
            ),
          // Results
          Expanded(
            child: _results.isEmpty
                ? const Center(
                    child: Text(
                      'No results to display',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      child: DataTable(
                        columns: _results.isNotEmpty
                            ? _results.first.keys
                                .map((key) => DataColumn(label: Text(key)))
                                .toList()
                            : [],
                        rows: _results.map((row) {
                          return DataRow(
                            cells: row.values.map((value) {
                              String displayValue = value?.toString() ?? 'NULL';
                              if (displayValue.length > 50) {
                                displayValue = '${displayValue.substring(0, 47)}...';
                              }
                              return DataCell(
                                Text(
                                  displayValue,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              );
                            }).toList(),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }
}