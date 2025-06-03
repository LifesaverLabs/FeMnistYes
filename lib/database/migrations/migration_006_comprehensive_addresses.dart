import '../migration.dart';
import '../migration_registry.dart';

class Migration006ComprehensiveAddresses extends Migration {
  Migration006ComprehensiveAddresses() : super(
    version: 6,
    description: 'Add comprehensive address fields to geo_locations',
    author: 'SaferYes Team',
    dateCreated: DateTime(2024, 4, 1),
    tags: ['location', 'addresses'],
  );
  
  @override
  Future<void> up(MigrationContext context) async {
    // Add new columns to existing geo_locations table (idempotent)
    await context.addColumnIfNotExists('geo_locations', 'street_number', 'TEXT CHECK (street_number IS NULL OR (length(trim(street_number)) >= 1 AND length(trim(street_number)) <= 20))');
    await context.addColumnIfNotExists('geo_locations', 'street_name', 'TEXT CHECK (street_name IS NULL OR (length(trim(street_name)) >= 1 AND length(trim(street_name)) <= 200))');
    await context.addColumnIfNotExists('geo_locations', 'city', 'TEXT CHECK (city IS NULL OR (length(trim(city)) >= 1 AND length(trim(city)) <= 100))');
    await context.addColumnIfNotExists('geo_locations', 'state', 'TEXT CHECK (state IS NULL OR (length(trim(state)) >= 2 AND length(trim(state)) <= 50))');
    await context.addColumnIfNotExists('geo_locations', 'postal_code', 'TEXT CHECK (postal_code IS NULL OR (length(trim(postal_code)) >= 3 AND length(trim(postal_code)) <= 20))');
    await context.addColumnIfNotExists('geo_locations', 'country', 'TEXT CHECK (country IS NULL OR (length(trim(country)) >= 2 AND length(trim(country)) <= 100))');
    await context.addColumnIfNotExists('geo_locations', 'formatted_address', 'TEXT CHECK (formatted_address IS NULL OR (length(trim(formatted_address)) >= 5 AND length(trim(formatted_address)) <= 500))');
    await context.addColumnIfNotExists('geo_locations', 'place_id', 'TEXT CHECK (place_id IS NULL OR (length(trim(place_id)) >= 10 AND length(trim(place_id)) <= 200))');
    await context.addColumnIfNotExists('geo_locations', 'floor_level', 'TEXT CHECK (floor_level IS NULL OR (length(trim(floor_level)) >= 1 AND length(trim(floor_level)) <= 50))');
    await context.addColumnIfNotExists('geo_locations', 'room_details', 'TEXT CHECK (room_details IS NULL OR (length(trim(room_details)) >= 1 AND length(trim(room_details)) <= 100))');
    await context.addColumnIfNotExists('geo_locations', 'access_code', 'TEXT CHECK (access_code IS NULL OR (length(trim(access_code)) >= 1 AND length(trim(access_code)) <= 50))');
    await context.addColumnIfNotExists('geo_locations', 'location_notes', 'TEXT CHECK (location_notes IS NULL OR (length(trim(location_notes)) <= 500))');
  }
  
  @override
  Future<void> down(MigrationContext context) async {
    // Note: SQLite doesn't support DROP COLUMN directly
    // In a real rollback scenario, you would need to:
    // 1. Create a new table without the columns
    // 2. Copy data from old table
    // 3. Drop old table
    // 4. Rename new table
    throw UnsupportedError('Rolling back column additions is complex in SQLite');
  }
}

// Auto-register this migration when the file is imported
final bool migration006AutoRegister = () {
  MigrationRegistry().register(Migration006ComprehensiveAddresses());
  return true;
}();