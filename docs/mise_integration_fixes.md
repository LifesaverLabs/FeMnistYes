# Mise Integration Fixes Documentation

## Issues Encountered and Solutions

### 1. Git Configuration Issue with Flutter Plugin

**Issue**: 
```
mise ERROR Signature name or email must not contain '<', '>' or \n
```

**Root Cause**: Git global email was configured with angle brackets: `<david@healthyconsent.com>`

**Solution**:
```bash
git config --global user.email "david@healthyconsent.com"
```

### 2. Task Recognition

**Issue**: Tasks in `.mise/tasks/` subdirectories weren't being called correctly

**Solution**: Use the correct format for nested tasks:
```bash
# Correct format for tasks in subdirectories
mise run run:ios-dev    # For .mise/tasks/run/ios-dev
mise run build:ios-prod # For .mise/tasks/build/ios-prod
```

### 3. Bitwarden Plugin Issues

**Multiple Issues**:
1. The `latest-stable` script has bash errors:
   - `oauth_header[@]: unbound variable`
   - `tac: command not found` (tac doesn't exist on macOS)
2. The plugin incorrectly constructs download URLs
3. Version resolution is broken

**Temporary Workaround**:
Since the bitwarden plugin is fundamentally broken, we have three options:

1. **Remove bitwarden from mise.toml** (if not required for the project)
2. **Install bitwarden manually** outside of mise:
   ```bash
   brew install bitwarden-cli
   ```
3. **Fix the plugin** (requires forking and fixing the mise-bitwarden plugin)

## Working Configuration

For now, to get mise working with Flutter tasks:

1. **mise.toml**:
```toml
[tools]
# bitwarden = "latest"  # Commented out due to plugin issues
flutter = "latest"

[env]
FLUTTER_IOS_DEVICE_ID = "steadyyes-ios"

[tasks.clean]
description = "Clean the generated code artifacts"
run = "flutter clean"

[tasks.build]
run = "flutter pub get"

[tasks.lint]
run = "flutter analyze"

[tasks.test]
run = "flutter test"
```

2. **Install bitwarden separately**:
```bash
brew install bitwarden-cli
```

3. **Run tasks**:
```bash
mise run run:ios-dev
mise run run:ios
mise run run:android
mise run build:ios-prod
```

## Long-term Solutions

1. **Fork and fix the bitwarden plugin**:
   - Fix the bash script errors
   - Fix URL construction
   - Add macOS compatibility (replace `tac` with `tail -r`)

2. **Create a custom bitwarden plugin**:
   - Write a simpler plugin that just downloads from the correct URLs
   - Submit as a PR to mise-plugins organization

3. **Use mise's runtime executor feature**:
   - Define bitwarden as a runtime executable rather than a plugin

## Updated CLAUDE.md Instructions

The CLAUDE.md file should be updated to reflect:
1. The correct task invocation format for nested tasks
2. The bitwarden installation workaround
3. The Git configuration requirement