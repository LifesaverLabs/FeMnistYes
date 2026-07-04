# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Copyright Attribution

**IMPORTANT**: All new files created should use the following copyright header:
```dart
// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.
```

This applies to:
- All new Dart files (.dart)
- Test files
- Documentation files with code
- Any source code files

**Note**: Do NOT update existing copyright headers in files that already exist. Only use the new header for newly created files.

## Shell Environment

**IMPORTANT**: Use `zsh` instead of `bash` when running shell commands. The developer's shell environment is based on zsh, which may have different behavior, aliases, and configurations compared to bash.

## Project Overview

This is the Safeword mobile app - a Flutter application focused on consent management and safety features. The app uses wake word detection, speaker identification, emergency services integration, and comprehensive consent tracking features to help prevent sexual assault and unwanted romantic side effects. The app includes advanced ML capabilities for voice recognition and biometric security.

## Development Commands

### Running the App

```bash
# Using mise tasks (recommended)
mise run ios           # Run on iOS
mise run ios-dev       # Run on iOS with environment variables from local.properties
mise run android       # Run on Android

# Legacy scripts (still available)
./run_ios.sh
./run_ios_dev.sh

# Clean and rebuild
mise clean             # or flutter clean
mise build             # or flutter pub get
```

### Building for Production

```bash
# Using mise tasks
mise build:ios-prod        # Build iOS release
mise build:android-prod    # Build Android app bundle for the Play Store
mise build:android-apks    # Per-ABI release APKs for direct installs

# Legacy scripts
./build_ios_prod.sh

# Direct Flutter commands
flutter build appbundle --release  # Android release (per-ABI delivery via Play)
# NOTE: avoid plain `flutter build apk --release` for distribution — it
# produces a fat APK carrying all four ABIs' native libraries (~80MB+ of
# onnxruntime/sherpa alone, stored uncompressed for 16KB page alignment).
# Use `--split-per-abi` when a directly installable APK is needed.
```

### Code Quality

```bash
# Using mise tasks (recommended)
mise lint              # Run linter
mise test              # Run tests

# Direct Flutter commands
flutter analyze        # Run linter (default rules)
flutter analyze --options=analysis_options_strict.yaml  # Run linter with strict rules
flutter test           # Run tests
flutter test test/path/to/test_file.dart  # Run specific test file

# Run comprehensive precommit checks
./scripts/precommit.sh

# Format code
dart format .

# Sort imports
dart run import_sorter:main
```

### Linting and Precommit Workflow

The project includes an enhanced linting setup with strict code quality rules and automated precommit checks:

#### Setup
```bash
# Initial setup (run once)
./scripts/setup_linting.sh
```

This will:
- Add required dev dependencies (import_sorter)
- Install git precommit hooks
- Configure VS Code settings for consistent formatting

#### Precommit Checks
The `scripts/precommit.sh` script runs automatically before each commit and includes:
1. **Code Formatting**: Ensures consistent code style using `dart format`
2. **Static Analysis**: Runs Flutter analyzer with strict rules
3. **Import Organization**: Checks that imports are properly sorted
4. **Test Execution**: Runs all unit tests
5. **Test Coverage**: Reports coverage percentage (if lcov is installed)
6. **TODO Detection**: Warns about TODO/FIXME/HACK comments
7. **Dependency Check**: Identifies outdated or discontinued packages
8. **Large File Detection**: Warns about files larger than 1MB
9. **Pubspec Validation**: Ensures pubspec.yaml is valid

#### Strict Linting Rules
The `analysis_options_strict.yaml` file contains comprehensive linting rules that enforce:
- Type safety (no implicit casts or dynamic types)
- Code organization (sorted constructors, organized imports)
- Best practices (avoid print statements, use const constructors)
- Documentation (public API documentation required)
- Security (avoid unsafe patterns)
- Performance (avoid slow async operations)
- Flutter-specific rules (proper widget construction, build context usage)

#### Manual Linting
To run strict linting manually:
```bash
# Check current code against strict rules
flutter analyze --options=analysis_options_strict.yaml

# Auto-fix some issues
dart fix --apply

# Format code
dart format .

# Sort imports
dart run import_sorter:main
```

#### VS Code Integration
The project includes VS Code settings that:
- Format on save
- Organize imports on save
- Show TODO comments
- Set line length to 120 characters
- Enable Flutter-specific formatting

#### Gradual Adoption
To adopt strict linting gradually:
1. Start with the default `analysis_options.yaml`
2. Run `flutter analyze --options=analysis_options_strict.yaml` to see all issues
3. Fix issues incrementally
4. When ready, replace `analysis_options.yaml` with `analysis_options_strict.yaml`
||||||| Base
# Run linter
flutter analyze

# Run tests
flutter test

# Run a specific test file
flutter test test/path/to/test_file.dart
```

## Architecture

### Key Services (`lib/service/`)

#### Core Services
- **WakeWordManager**: Manages wake word detection using ONNX models stored in `assets/models/`
- **NotificationService**: Local notifications using flutter_local_notifications
- **OnboardingService**: Handles first-time user flow and permissions
- **FlicButtonManager**: Integrates with Flic smart buttons for emergency triggers
- **AuthService**: Firebase authentication with Google Sign-In support
- **ECDHKeyService**: Cryptographic key management for secure communications

#### Speaker Identification Services
- **SherpaSpearkerIdentificationService**: ONNX-based speaker identification using Sherpa models
- **SimpleSpeakerIdentificationService**: Basic speaker fingerprinting and recognition
- **TFLiteSpeakerIdentificationService**: TensorFlow Lite implementation for speaker verification
- **SpeakerRecognitionService**: General speaker recognition interface and utilities
- **SpeakerIdentificationExample**: Testing and example implementation

#### Security & Configuration Services
- **BiometricPinAuthentication**: Combined PIN and biometric security verification
- **SecretManager**: Centralized secrets and API key management
- **SecureConfig**: Secure configuration storage and retrieval
- **MulticastLockManager**: Network connectivity and multicast management
- **AfternoonAfterService**: Post-session follow-up and check-in functionality

### Navigation Architecture
- Uses named routes defined in `main.dart`
- Bottom navigation managed by `RootBottomNavigation`
- State management via Provider pattern with `NavigationState` and `ConsentProgressProvider`
- Emergency navigation can be triggered via Flic button or wake words

### State Management
- **Bloc Pattern**: Used for complex state management (emergency screens, consent flows)
- **Provider Pattern**: For navigation state and consent progress
- **Cubits**: Lightweight state management for specific features
  - `LocationCubit`: Location state and GPS management
  - `OnboardingCubit`: First-time user setup flow

### Screen Organization (`lib/presentation/screens/`)
- **account/**: Account management, QR pairing, and user verification
- **consent/**: Consent flow screens (Complete Consent, Healthy Consent, Ground Rules)
- **emergency/**: Emergency response screens with Bloc pattern
- **history/**: Usage history and past session tracking
- **learnmore/**: Educational content and information screens
- **listening/**: Wake word detection and active listening screens
- **onboarding/**: First-time user setup (Welcome, PIN, Biometrics, Permissions)
- **privacy/**: Privacy settings and data management
- **session_summary/**: Post-session consent scoring and validation
- **settings/**: App configuration and user preferences

### Data Models (`lib/models/`)
- **UserProfile**: User authentication and profile data
- **PartnerProfile**: Partner consent and verification data
- **ModeStats**: Usage statistics and consent mode tracking

### Feature Modules (`lib/features/`)

#### User Consents Feature (`lib/features/user_consents/`)
Complete consent management system with clean architecture:
- **Domain Layer**: Consent types, documents, repositories, audit logs
- **Data Layer**: Repository implementations, default document templates
- **Presentation Layer**: Bloc pattern state management, consent UI flows, widgets
- **Legal Compliance**: Structured consent documentation and validation

### Database Architecture (`lib/database/`)
- **EncryptedDBHelper**: SQLite with SQLCipher encryption
- **Migration System**: Versioned schema evolution with 11+ migrations
- **MigrationManager/Registry**: Automated database versioning and upgrades
- **Key Tables**: Users, consent documents, speaker embeddings, locations, achievements
- **Database Configuration**: Centralized versioning in `database_config.dart`

#### Database Migration Process (CRITICAL STEPS)
When adding a new database migration, follow these steps **IN ORDER**.

**⚠️ GOLDEN RULE: ALL MIGRATIONS MUST BE IDEMPOTENT ⚠️**
Migrations must be safe to run multiple times without errors or side effects. This prevents issues during development, testing, and production deployments.

1. **Update Schema Definition** (`lib/database/drift_database.dart`):
   - Add new columns to the appropriate table class
   - Include proper validation constraints and nullable settings
   - Follow existing naming conventions (snake_case for DB, camelCase for Dart)

2. **Update Database Configuration** (`lib/database/database_config.dart`):
   - Increment `DatabaseConfig.currentSchemaVersion` (e.g., 11 → 12)
   - This is the single source of truth for schema versioning

3. **Create Migration File** (`lib/database/migrations/migration_XXX_description.dart`):
   - Follow naming convention: `migration_012_add_new_fields.dart`
   - **CRITICAL: Make migrations IDEMPOTENT** - they must be safe to run multiple times
   - **Always check existence before modifications**:
     ```dart
     // Check existing table structure BEFORE making changes
     final result = await m.database.customSelect("PRAGMA table_info(table_name)").get();
     final existingColumns = result.map((row) => row.data['name'] as String).toSet();

     // Only add column if it doesn't exist
     if (!existingColumns.contains('new_column_name')) {
       await m.database.customStatement('ALTER TABLE...');
     }
     ```
   - **For table creation**: Use `CREATE TABLE IF NOT EXISTS`
   - **For index creation**: Use `CREATE INDEX IF NOT EXISTS`
   - **For column addition**: Check column existence with `PRAGMA table_info()`
   - Add comprehensive debug logging for troubleshooting
   - Include both `up()` and `down()` methods

4. **Register Migration** (`lib/database/migrations/migrations.dart`):
   - Export the new migration file
   - Add to the barrel file for easy importing

5. **Register Migration Logic** (`lib/database/drift_migrations.dart`):
   - Add migration check in `_handleDriftSchemaUpgrades()`:
     ```dart
     if (from < 12 && to >= 12) {
       debugPrint('Upgrading to version 12: Description...');
       await _upgradeToVersion12(m);
     }
     ```
   - Add corresponding `_upgradeToVersion12()` method
   - Call the migration class: `await Migration012AddNewFields.up(m);`

6. **Regenerate Drift Code** (CRITICAL - Often Forgotten):
   ```bash
   flutter packages pub run build_runner build --delete-conflicting-outputs
   ```
   - This updates `.g.dart` files with new schema
   - Without this, `createAll()` creates tables with old schema
   - Verify new columns appear in `drift_database.g.dart`

7. **Test Migration**:
   - Test fresh installs (onCreate path)
   - Test existing database upgrades (onUpgrade path)
   - Use Debug Database Tool to verify columns exist
   - Check logs for migration success/failure

8. **Common Gotchas**:
   - **Non-idempotent migrations**: Migration fails on retry due to "column already exists" errors
   - **Forgot existence checks**: Always use `IF NOT EXISTS` or `PRAGMA table_info()` checks
   - **Forgot code generation**: New installs missing columns despite schema updates
   - **Version mismatch**: Hardcoded versions in multiple files (now fixed with DatabaseConfig)
   - **Transaction issues**: Migration runs but doesn't commit properly
   - **Case sensitivity**: Ensure column names match between schema and migration
   - **Partial migration state**: Migration fails halfway, leaving database in inconsistent state

## Critical Configuration

### Secrets Management
- Secrets are stored in `android/local.properties` (not in version control)
- Required keys:
  - `GOOGLE_MAPS_API_KEY`
  - `GOOGLE_CIVIC_API_KEY_IOS`
  - `NOONLIGHT_SECRET`
  - `ANALYTICS_TOKEN`
  - `MY_SECRET_API_KEY`
- iOS secrets are passed via MethodChannel in `main.dart`
- Development secrets can be loaded from `secrets_dev.dart`

### Platform-Specific Setup

#### iOS
- Wake word models must be added to Xcode's Copy Bundle Resources
- Google Maps requires native initialization via MethodChannel
- Firebase configuration in `ios/Runner/GoogleService-Info.plist`

#### Android
- Wake word models go in `android/app/src/main/assets/`
- Firebase configuration in `android/app/google-services.json`
- Gradle JVM args configured for large builds (8GB heap)

### Adding Wake Words
See `lib/docs/adding_safewords.md` for detailed instructions. Key files to update:
- `wakeword_manager.dart` - Add model configuration
- `listening_screen_home.dart` - Handle detection events
- `safeword_refresher_screen.dart` - Update UI
- `active_safewords_dialog.dart` - Update dialog

### Speaker Identification Setup
See `TFLITE_SPEAKER_ID_SETUP.md` and `VOICE_REGISTRATION_TEST.md` for detailed setup:
- **Multiple Implementations**: ONNX (Sherpa), TFLite, and simple fingerprinting
- **Model Conversion**: Convert ONNX models to TFLite for mobile deployment
- **Library Conflicts**: Handle flutter_wake_word vs sherpa_onnx compatibility
- **Voice Registration**: Speaker enrollment and verification flows

## Dependencies

### Core Flutter Packages
- **State Management**: bloc, flutter_bloc, provider
- **Backend**: firebase_core, firebase_auth, cloud_firestore
- **Security**: flutter_secure_storage, biometric_signature, cryptography
- **Database**: sqflite_sqlcipher (encrypted SQLite)
- **ML/AI**: tflite_flutter, flutter_wake_word, onnxruntime, sherpa_onnx
- **Maps**: google_maps_flutter, flutter_map, geolocator
- **Hardware**: flutter_blue_plus, flic_button, flutter_compass
- **Notifications**: flutter_local_notifications
- **Testing**: mockito (comprehensive mocking for tests)
- **UI**: flutter_svg, lottie, confetti

## Testing Approach

- **Unit Tests**: Located in `test/` directory with comprehensive coverage
- **Feature-Specific Tests**: `test/features/user_consents/` with complete test suite
  - Consent business logic, recording, security, UI flows, synchronization
  - Mock generation using mockito for complex dependencies
- **Integration Tests**: Supported via `integration_test` package
- **Test Categories**: Business logic, security, UI flows, database operations
- **Mock Strategy**: Automated mock generation and dependency injection

## Development Process Guidelines

### Feature Development Workflow

#### 1. Product Requirements Document (PRD) - MANDATORY for Medium/Major Features
Before implementing any medium or major feature:
- **Always write a comprehensive PRD first** in the `docs/` directory
- **PRD Structure**: Follow the format in `docs/prd_consent_history_feature.md` as a template
- **Required Sections**:
  - Executive Summary with goals and success metrics
  - User stories and use cases
  - Functional requirements with detailed specifications
  - Technical requirements and architecture
  - Non-functional requirements (security, performance, accessibility)
  - Implementation plan with phases
  - Open questions and decisions needed
- **When to Write a PRD**:
  - Any feature requiring more than 2 days of development
  - Features affecting multiple screens or services
  - Features with privacy/security implications
  - Features requiring new database tables or significant schema changes
  - Features with complex state management or business logic
- **Review Process**: PRD should be reviewed before implementation begins

#### 2. Test-First Development - MANDATORY for All Code Changes
Before changing any code:
- **Write or update tests FIRST** before implementing functionality
- **Test Coverage Requirements**:
  - Unit tests for all business logic
  - Integration tests for feature workflows
  - Security tests for sensitive features
  - UI tests for critical user paths
- **Test Organization**:
  - Place tests in corresponding `test/` directory structure
  - Follow existing test patterns (see `test/features/user_consents/` for examples)
  - Use descriptive test names that explain the expected behavior
- **Mock Strategy**:
  - Generate mocks using mockito for complex dependencies
  - Create test fixtures for common test data
  - Isolate external dependencies (database, network, etc.)
- **Test Execution**:
  - Run all related tests before committing
  - Ensure new tests pass and existing tests remain green
  - Add tests to CI/CD pipeline if not already included

#### 3. Implementation Guidelines
Only after PRD approval and test creation:
- **Follow the PRD**: Implement according to the approved specifications
- **Incremental Development**: Break implementation into small, testable chunks
- **Continuous Testing**: Run tests frequently during development
- **Code Review**: Ensure code matches PRD requirements and passes all tests

#### 4. Documentation Updates
After implementation:
- **Update CLAUDE.md**: Add any new architectural patterns or guidelines
- **Update PRD**: Mark implemented features and note any deviations
- **API Documentation**: Document any new services or APIs
- **User Documentation**: Update user-facing documentation if needed

### Why This Process Matters
- **PRDs prevent scope creep** and ensure alignment before coding begins
- **Test-first development catches bugs early** and ensures maintainable code
- **Documentation maintains knowledge** for future development
- **This process has been proven** to reduce rework and improve code quality

## Git Commit Guidelines

- **Pre-Commit Testing**: BEFORE ANY COMMIT, you MUST run `flutter test` to verify all tests pass
  - Never commit code with failing tests
  - Fix all test failures before committing
  - If tests need to be updated due to legitimate changes, update them as part of the commit
- **Jira Task Code**: ALWAYS ask for a Jira task code (e.g., "APP-61") before committing and include it at the front of the first line of the commit message
- **Commit Messages**: Use clear, descriptive commit messages that explain the purpose of changes
- **Attribution**: Do NOT include Claude Code attribution or co-authoring in commit messages
- **Format**: Use conventional commit format when appropriate (feat, fix, refactor, etc.) preceded by the Jira task code
  - Example: `APP-61: feat: add voice registration flow`
  - Example: `APP-123: fix: resolve speaker identification memory leak`
- **Content**: Focus on the "why" behind changes, not just the "what"
- **Terminal Output**: ALWAYS show the full terminal output from git commands (commit, push, etc.) without compacting or hiding it from the user
- **Post-Commit Workflow**: After every commit, IMMEDIATELY add a comment to the associated Jira task describing what was done in the commit
  - Use the atlassian MCP integration within Claude to add comments
  - Include the commit hash and a clear description of changes
  - Example comment: "Implemented voice registration flow with biometric verification in commit abc123"

## Important Notes

- The app handles sensitive consent and emergency features - ensure proper testing of all safety-critical paths
- Wake word detection runs in background mode on supported platforms
- Emergency features integrate with Noonlight dispatch API
- Biometric and PIN authentication required for certain features
- Consent scores are validated using letter grades (A+, A, B, etc.)
- Speaker identification uses multiple ML approaches for voice verification
- Database is fully encrypted using SQLCipher for sensitive data protection
- Feature modules follow clean architecture with domain/data/presentation layers

## Code Review Process with Claude

**IMPORTANT: Show code to the user as you write it for review**
- When implementing features, write code incrementally and show it to the user
- Do NOT rush through multiple files without giving the user a chance to review
- After writing each significant piece of code (test file, implementation file, etc.), pause and allow the user to review
- Wait for user feedback or approval before proceeding to the next file
- This ensures code quality and allows the user to provide guidance during development
- Example workflow:
  1. Write test file → Show to user → Wait for feedback
  2. Write implementation → Show to user → Wait for feedback
  3. Continue only after user acknowledgment

## Claude Code Environment

- **Claude Installation Location**: `/opt/homebrew/bin/claude`
- **Claude is installed via Homebrew** on this macOS system
- **Configuration files** and MCP settings may be managed through Homebrew's installation

## Key Documentation Files

- **Speaker Identification**: `lib/docs/speaker_identification_research.md`
- **Native ASR Decision**: `docs/decision_native_asr_for_listening.md` (why sherpa-onnx stays for listening)
- **TFLite Setup**: `TFLITE_SPEAKER_ID_SETUP.md`
- **Voice Registration**: `VOICE_REGISTRATION_TEST.md`
- **User Consents PRD**: `docs/prd_user_consents_feature.md`
- **Development Notes**: `dev_docs_and_notes/` directory
- **App Icons**: Configuration in `flutter_launcher_icons.yaml`
- **Firebase**: Configuration in `firebase.json`

## Jira Integration

### MCP Atlassian Server (Docker-based)
The project now uses the official Docker-based MCP Atlassian server for integrated Jira and Confluence access. This server is configured in Claude's desktop configuration.

#### Configuration Location
The MCP server is configured in: `~/Library/Application Support/Claude/claude_desktop_config.json`

#### Available MCP Tools
The Docker-based server provides these tools directly within Claude:
- **Jira Tools**: Create issues, search, update, comment, and manage workflow
- **Confluence Tools**: Create pages, search content, manage spaces (if configured)

#### Environment Configuration
The server is configured with:
- **Jira URL**: `https://healthyconsent.atlassian.net`
- **Confluence URL**: `https://healthyconsent.atlassian.net/wiki`
- **Authentication**: API tokens (stored in Claude config)

#### Using MCP Tools in Claude
Within Claude, you can directly use MCP tools without command-line access. Examples:
- Search for issues assigned to you
- Create new Jira issues
- Update issue status
- Add comments to issues
- Search Confluence documentation

#### Project Keys
- **APP**: Healthy Consent App (Tech Development)
- **CD**: Customer Development
- **MDP**: My discovery project

### Legacy Command-Line Access (Deprecated)
The previous npm-based `@aashari/mcp-server-atlassian-jira` tool is deprecated. All Jira operations should now be performed through the integrated MCP tools within Claude.

### Post-Commit Workflow
After every commit, add a comment to the associated Jira task:
1. Use the MCP tool within Claude to add comments
2. Include the commit hash and description of changes
3. Example: "Implemented feature X in commit abc123"

## Git Formatting Best Practices

### Automatic Pre-Commit Formatting
The pre-commit hook now automatically formats all Dart files and stages the changes. You can simply commit your code and the formatting will be handled for you:

```bash
# Stage your changes
git add .

# Commit (formatting happens automatically)
git commit -m "APP-XXX: your commit message"
```

The pre-commit hook will:
1. Automatically run `dart format .` on all files
2. Stage any formatting changes with `git add -u`
3. Continue with other checks (linting, tests, etc.)

### Manual Formatting (Optional)
If you prefer to format files before committing:

```bash
# Format all Dart files manually
dart format .

# Then stage and commit as usual
git add .
git commit -m "APP-XXX: your commit message"
```

This workflow ensures:
- Consistent code formatting across the project
- No commit interruptions due to formatting issues
- Clean commits with properly formatted code
