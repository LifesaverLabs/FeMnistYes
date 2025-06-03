import '../migration.dart';
import '../migration_registry.dart';

class Migration007ConsentTables extends Migration {
  Migration007ConsentTables() : super(
    version: 7,
    description: 'Add consent management tables',
    author: 'SaferYes Team',
    dateCreated: DateTime(2025, 6, 3),
    tags: ['consent', 'user_agreements'],
  );
  
  @override
  Future<void> up(MigrationContext context) async {
    // Consent types table
    await context.execute('''
      CREATE TABLE IF NOT EXISTS consent_types (
          consent_type_id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          description TEXT,
          is_mandatory BOOLEAN DEFAULT TRUE,
          category TEXT CHECK (category IN ('LEGAL', 'PRIVACY', 'SAFETY', 'MARKETING', 'RESEARCH')),
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Consent documents/versions
    await context.execute('''
      CREATE TABLE IF NOT EXISTS consent_documents (
          document_id TEXT PRIMARY KEY,
          consent_type_id TEXT NOT NULL,
          version TEXT NOT NULL,
          title TEXT NOT NULL,
          content TEXT NOT NULL,
          summary TEXT,
          effective_date DATETIME NOT NULL,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          is_active BOOLEAN DEFAULT TRUE,
          requires_re_consent BOOLEAN DEFAULT FALSE,
          FOREIGN KEY (consent_type_id) REFERENCES consent_types(consent_type_id),
          UNIQUE(consent_type_id, version)
      )
    ''');

    // User consent records (Local SQLite)
    await context.execute('''
      CREATE TABLE IF NOT EXISTS user_consents (
          consent_id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          document_id TEXT NOT NULL,
          action TEXT CHECK (action IN ('ACCEPTED', 'DECLINED', 'WITHDRAWN', 'EXPIRED')),
          timestamp DATETIME NOT NULL,
          ip_address TEXT,
          device_id TEXT,
          device_info TEXT,
          location_lat REAL,
          location_lon REAL,
          method TEXT CHECK (method IN ('CHECKBOX', 'BUTTON', 'SIGNATURE', 'VOICE', 'BIOMETRIC', 'AUTOMATIC')),
          -- Sync-related fields
          server_consent_id TEXT,
          sync_status TEXT DEFAULT 'PENDING' CHECK (sync_status IN ('PENDING', 'SYNCED', 'FAILED')),
          sync_attempts INTEGER DEFAULT 0,
          last_sync_attempt DATETIME,
          sync_error TEXT,
          created_at_local DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (user_id) REFERENCES users(user_id),
          FOREIGN KEY (document_id) REFERENCES consent_documents(document_id)
      )
    ''');

    // Consent audit log (immutable, stored both locally and on server)
    await context.execute('''
      CREATE TABLE IF NOT EXISTS consent_audit_log (
          log_id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id TEXT NOT NULL,
          consent_type_id TEXT NOT NULL,
          document_id TEXT NOT NULL,
          action TEXT NOT NULL,
          timestamp DATETIME NOT NULL,
          metadata TEXT,
          hash TEXT NOT NULL, -- SHA-256 hash of record for integrity
          server_log_id TEXT, -- Reference to server-side audit log entry
          sync_status TEXT DEFAULT 'PENDING' CHECK (sync_status IN ('PENDING', 'SYNCED', 'FAILED'))
      )
    ''');

    // Consent sync queue for offline support
    await context.execute('''
      CREATE TABLE IF NOT EXISTS consent_sync_queue (
          consent_id TEXT PRIMARY KEY,
          created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
          FOREIGN KEY (consent_id) REFERENCES user_consents(consent_id) ON DELETE CASCADE
      )
    ''');

    // Create indexes for performance
    await context.execute('CREATE INDEX IF NOT EXISTS idx_user_consents_user_id ON user_consents(user_id)');
    await context.execute('CREATE INDEX IF NOT EXISTS idx_user_consents_timestamp ON user_consents(timestamp)');
    await context.execute('CREATE INDEX IF NOT EXISTS idx_user_consents_sync_status ON user_consents(sync_status)');
    await context.execute('CREATE INDEX IF NOT EXISTS idx_consent_audit_log_user_id ON consent_audit_log(user_id)');
    await context.execute('CREATE INDEX IF NOT EXISTS idx_consent_audit_log_timestamp ON consent_audit_log(timestamp)');
    await context.execute('CREATE INDEX IF NOT EXISTS idx_consent_documents_type_active ON consent_documents(consent_type_id, is_active)');
  }
  
  @override
  Future<void> down(MigrationContext context) async {
    await context.execute('DROP INDEX IF EXISTS idx_consent_documents_type_active');
    await context.execute('DROP INDEX IF EXISTS idx_consent_audit_log_timestamp');
    await context.execute('DROP INDEX IF EXISTS idx_consent_audit_log_user_id');
    await context.execute('DROP INDEX IF EXISTS idx_user_consents_sync_status');
    await context.execute('DROP INDEX IF EXISTS idx_user_consents_timestamp');
    await context.execute('DROP INDEX IF EXISTS idx_user_consents_user_id');
    
    await context.execute('DROP TABLE IF EXISTS consent_sync_queue');
    await context.execute('DROP TABLE IF EXISTS consent_audit_log');
    await context.execute('DROP TABLE IF EXISTS user_consents');
    await context.execute('DROP TABLE IF EXISTS consent_documents');
    await context.execute('DROP TABLE IF EXISTS consent_types');
  }
}

// Auto-register this migration when the file is imported
final bool migration007AutoRegister = () {
  MigrationRegistry().register(Migration007ConsentTables());
  return true;
}();