# Linting and Code Quality Guide

This guide explains the linting and code quality setup for the Steady Yes mobile app.

## Overview

The project uses a comprehensive linting system to ensure code quality, consistency, and maintainability. We provide both standard and strict linting configurations.

## Quick Start

### 1. Initial Setup
```bash
# Run the setup script to install dependencies and git hooks
./scripts/setup_linting.sh
```

### 2. Running Precommit Checks
```bash
# Run all precommit checks manually
./scripts/precommit.sh
```

The precommit hook will run automatically when you commit code.

## Configuration Files

### `analysis_options.yaml` (Default)
- Current configuration using `flutter_lints` package
- Basic Flutter recommended rules
- Good for day-to-day development

### `analysis_options_strict.yaml` (Strict)
- Comprehensive set of ~200+ lint rules
- Enforces best practices and code consistency
- Ideal for code reviews and quality gates
- Can be adopted gradually

### `scripts/precommit.sh`
Automated script that runs:
1. Code formatting check
2. Static analysis
3. Import organization
4. Unit tests
5. Test coverage reporting
6. TODO/FIXME detection
7. Dependency security check
8. Large file detection
9. Pubspec validation

### `scripts/setup_linting.sh`
One-time setup script that:
- Installs required dependencies
- Sets up git precommit hooks
- Configures VS Code settings

## Common Linting Tasks

### Format Code
```bash
# Format all Dart files
dart format .

# Check formatting without changing files
dart format --set-exit-if-changed .
```

### Organize Imports
```bash
# Sort imports in all files
dart run import_sorter:main

# Check import organization
dart run import_sorter:main --exit-if-changed
```

### Fix Issues Automatically
```bash
# Apply automatic fixes
dart fix --apply

# Preview fixes without applying
dart fix --dry-run
```

## Gradual Adoption Strategy

1. **Phase 1**: Use default `analysis_options.yaml`
2. **Phase 2**: Run strict analysis periodically to identify issues
   ```bash
   # Copy strict rules temporarily
   cp analysis_options_strict.yaml analysis_options.yaml
   flutter analyze
   # Revert to default
   git checkout analysis_options.yaml
   ```
3. **Phase 3**: Fix issues incrementally by category
4. **Phase 4**: Adopt strict rules permanently

## Common Issues and Solutions

### "prefer_double_quotes" vs "prefer_single_quotes"
The codebase uses double quotes. The strict config enforces this.

### "avoid_print" warnings
Replace `print()` with `debugPrint()` for debug output.

### "public_member_api_docs" 
Add documentation comments to public APIs:
```dart
/// Service for managing wake word detection.
class WakeWordManager {
  /// Initializes the wake word detector with given models.
  Future<void> initialize() async {
    // ...
  }
}
```

### Import organization
Imports should be organized in groups:
1. Dart imports
2. Package imports
3. Project imports

## VS Code Integration

The setup creates `.vscode/settings.json` with:
- Format on save
- Organize imports on save
- Show TODO comments
- 120 character line length
- Flutter-specific formatting

## CI/CD Integration

To add linting to CI/CD:
```yaml
# Example GitHub Actions
- name: Check formatting
  run: dart format --set-exit-if-changed .
  
- name: Analyze code
  run: flutter analyze --no-fatal-infos
  
- name: Run tests
  run: flutter test
```

## Excluding Files

To exclude files from analysis, add to `analysis_options.yaml`:
```yaml
analyzer:
  exclude:
    - "**/*.g.dart"
    - "build/**"
    - "lib/generated/**"
```

## Best Practices

1. **Run precommit checks before pushing**
2. **Fix linting issues in the same commit as code changes**
3. **Use `// ignore: rule_name` sparingly and with justification**
4. **Keep TODO comments actionable with issue numbers**
5. **Maintain high test coverage (>80%)**

## Resources

- [Dart Linting Rules](https://dart.dev/lints)
- [Effective Dart](https://dart.dev/effective-dart)
- [Flutter Style Guide](https://github.com/flutter/flutter/wiki/Style-guide-for-Flutter-repo)