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

// Register this migration when the file is imported
void _registerMigration() {
  MigrationRegistry().register(Migration002SpeakerEmbeddings());
}

// Call the registration function to ensure it runs when imported
final _registered = _registerMigration();