import '../migration.dart';
import '../migration_registry.dart';

class Migration005LocationNameConstraint extends Migration {
  Migration005LocationNameConstraint() : super(
    version: 5,
    description: 'Fix location name constraint to allow apostrophes',
    author: 'SaferYes Team',
    dateCreated: DateTime(2024, 3, 15),
    tags: ['location', 'constraints'],
  );
  
  @override
  Future<void> up(MigrationContext context) async {
    // This migration would have modified the geo_locations name constraint
    // Since we're starting fresh with the new migration system,
    // the constraint is already correct in migration_001
  }
  
  @override
  Future<void> down(MigrationContext context) async {
    // No changes to rollback
  }
}

// Auto-register this migration when the file is imported
final bool migration005AutoRegister = () {
  MigrationRegistry().register(Migration005LocationNameConstraint());
  return true;
}();