import '../migration.dart';
import '../migration_registry.dart';

class Migration003UserAchievements extends Migration {
  Migration003UserAchievements() : super(
    version: 3,
    description: 'Add user achievements and consent session tracking tables',
    author: 'SaferYes Team',
    dateCreated: DateTime(2024, 2, 1),
    tags: ['achievements', 'sessions', 'tracking'],
  );
  
  @override
  Future<void> up(MigrationContext context) async {
    // Create user_achievements table
    await context.execute('''
      CREATE TABLE IF NOT EXISTS user_achievements (
        user_id TEXT NOT NULL,
        achievement_icon TEXT NOT NULL,
        earned_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (user_id, achievement_icon),
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
      )
    ''');
    
    // Create consent_sessions table
    await context.execute('''
      CREATE TABLE IF NOT EXISTS consent_sessions (
        session_id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        mode TEXT NOT NULL CHECK (mode IN ('instant_bystander', 'quick_consent', 'healthy_consent')),
        started_at DATETIME NOT NULL,
        ended_at DATETIME,
        final_score INTEGER,
        letter_grade TEXT,
        condom_used BOOLEAN,
        validated BOOLEAN DEFAULT FALSE,
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
      )
    ''');
    
    // Create safeword_events table
    await context.execute('''
      CREATE TABLE IF NOT EXISTS safeword_events (
        event_id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id TEXT NOT NULL,
        safeword TEXT NOT NULL,
        timestamp DATETIME NOT NULL,
        score_before INTEGER,
        score_after INTEGER,
        FOREIGN KEY (session_id) REFERENCES consent_sessions(session_id) ON DELETE CASCADE
      )
    ''');
    
    // Create afternoon_after_checkins table
    await context.execute('''
      CREATE TABLE IF NOT EXISTS afternoon_after_checkins (
        checkin_id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id TEXT NOT NULL,
        scheduled_for DATETIME NOT NULL,
        completed_at DATETIME,
        response TEXT,
        FOREIGN KEY (session_id) REFERENCES consent_sessions(session_id) ON DELETE CASCADE
      )
    ''');
  }
  
  @override
  Future<void> down(MigrationContext context) async {
    await context.execute('DROP TABLE IF EXISTS afternoon_after_checkins');
    await context.execute('DROP TABLE IF EXISTS safeword_events');
    await context.execute('DROP TABLE IF EXISTS consent_sessions');
    await context.execute('DROP TABLE IF EXISTS user_achievements');
  }
}

// Auto-register this migration when the file is imported
final bool migration003AutoRegister = () {
  MigrationRegistry().register(Migration003UserAchievements());
  return true;
}();