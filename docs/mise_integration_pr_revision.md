# Mise Integration PR Revision Documentation

## Summary of Changes Needed

### 1. Git Configuration Requirement

Add to setup documentation:
```bash
# Ensure Git user email doesn't have angle brackets
git config --global user.email "your-email@example.com"
```

### 2. Bitwarden Plugin Issue

The official mise bitwarden plugin has critical bugs:
- Bash script errors (unbound variables, missing macOS commands)
- Incorrect URL construction for downloads
- Broken version resolution

**Recommended Solution**: Install bitwarden-cli via Homebrew instead of mise

### 3. Updated mise.toml

```toml
# mise.toml

[tools]
# bitwarden removed due to plugin issues - install via: brew install bitwarden-cli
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

# Additional tasks are in .mise/tasks/
```

### 4. Task Directory Structure

Tasks in subdirectories must be called with colon notation:
```
.mise/tasks/
├── run/
│   ├── ios
│   ├── ios-dev
│   └── android
├── build/
│   └── ios-prod
└── test/
    └── .keep
```

Usage:
```bash
mise run run:ios
mise run run:ios-dev
mise run run:android
mise run build:ios-prod
```

### 5. Prerequisites

Before using mise:
1. Install mise: `brew install mise`
2. Install bitwarden-cli: `brew install bitwarden-cli`
3. Configure Git properly (no angle brackets in email)
4. Add mise to shell: `echo 'eval "$(mise activate zsh)"' >> ~/.zshrc`
5. Rename primary iOS Emulator to "steadyyes-ios"
6. Rename primary Android Emulator to "steadyyes-android"

### 6. Updated CLAUDE.md Section

Replace the "Running the App" section with:

```markdown
### Running the App

```bash
# Prerequisites
brew install mise bitwarden-cli
echo 'eval "$(mise activate zsh)"' >> ~/.zshrc
source ~/.zshrc

# Using mise tasks (recommended)
mise run run:ios           # Run on iOS 
mise run run:ios-dev       # Run on iOS with environment variables from local.properties
mise run run:android       # Run on Android

# Legacy scripts (still available)
./run_ios.sh
./run_ios_dev.sh

# Clean and rebuild
mise run clean             # or flutter clean
mise run build             # or flutter pub get
```

**Note**: The bitwarden tool is installed separately via Homebrew due to issues with the mise plugin.
```

## Known Issues and Workarounds

### Issue 1: "steadyyes-ios" device not found
The FLUTTER_IOS_DEVICE_ID is set to "steadyyes-ios" which may not match actual devices.

**Workaround**: Either:
1. Update mise.toml with actual device ID
2. Override at runtime: `FLUTTER_IOS_DEVICE_ID="actual-device-id" mise run run:ios`
3. Update the device name in Xcode to match

### Issue 2: CocoaPods configuration warning
This is a standard warning when custom configurations exist. It doesn't prevent the app from running.

## Benefits of mise Integration

1. **Consistent environments** across team members
2. **Task standardization** with clear naming conventions
3. **Environment variable management** in one place
4. **Tool version management** (Flutter versions synchronized)
5. **Simplified onboarding** for new developers

## Migration Path

For existing developers:
1. Install mise and bitwarden-cli via Homebrew
2. Pull latest changes with mise.toml
3. Run `mise install` to get Flutter
4. Start using `mise run` commands instead of direct scripts

## Future Improvements

1. **Fix bitwarden plugin**: Fork and fix the plugin, submit PR upstream
2. **Device management**: Add task to list and select iOS devices
3. **Environment templates**: Add `.mise.toml.example` with template values
4. **CI/CD integration**: Use mise in GitHub Actions for consistency