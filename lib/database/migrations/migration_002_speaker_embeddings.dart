import '../migration.dart';
import '../migration_registry.dart';

class Migration002SpeakerEmbeddings extends Migration {
  Migration002SpeakerEmbeddings() : super(
    version: 2,
    description: 'Add speaker embeddings table for voice recognition',
    author: 'SaferYes Team',
    dateCreated: DateTime(2024, 1, 15),
    tags: ['speaker', 'voice', 'embeddings'],
  );
  
  @override
  Future<void> up(MigrationContext context) async {
    // Speaker embeddings table
    await context.execute('''
      CREATE TABLE IF NOT EXISTS speaker_embeddings (
        speaker_name TEXT PRIMARY KEY,
        embedding BLOB NOT NULL,
        created_at INTEGER DEFAULT (strftime('%s','now'))
      )
    ''');
  }
  
  @override
  Future<void> down(MigrationContext context) async {
    await context.execute('DROP TABLE IF EXISTS speaker_embeddings');
  }
}

// Auto-register this migration when the file is imported
final bool migration002AutoRegister = () {
  MigrationRegistry().register(Migration002SpeakerEmbeddings());
  return true;
}();