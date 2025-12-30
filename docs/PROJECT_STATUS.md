# Project Status: Gaps, Gulfs, and Roadmap

*Last updated: December 2025*

This document tracks the known gaps between the current state of Safeword™ and a production-ready, maintainable open-source project. It serves as a transparent backlog for contributors and a honest assessment for anyone evaluating this codebase.

---

## Status Overview

| Category | Status | Priority |
|----------|--------|----------|
| Core Functionality | 🟡 Partial | High |
| Security & Secrets | 🔴 Needs Work | Critical |
| Documentation | 🟡 Partial | High |
| Testing | 🟡 Partial | High |
| CI/CD | 🔴 Needs Work | Medium |
| Open-Source Readiness | 🟡 In Progress | High |

**Legend**: 🟢 Good | 🟡 Partial | 🔴 Needs Work

---

## Critical: Security & Secrets Management

### 🟡 Git History Contains Secrets (Cleanup In Progress)

**Problem**: Historical commits contain hardcoded API keys and secrets that need to be scrubbed before public release.

**Current File Status** (secrets removed from working tree):
- ✅ `ios/Runner.xcscheme` - Replaced with placeholders
- ✅ `android/app/src/main/AndroidManifest.xml` - Now uses `${GOOGLE_MAPS_API_KEY}` placeholder
- ✅ `lib/secrets_dev.dart` - Gitignored, template in `secrets_dev.example.dart`
- ⚠️ Git history still contains old secret values

**Secrets That Were Exposed** (MUST be rotated after cleanup):
- Google Maps API Keys (multiple)
- Google Civic API Keys
- Noonlight Secret
- DaVoice API Key and License Key
- Picovoice Porcupine Key
- Analytics Token
- GCloud Service API Key (JWT token)

**BFG Cleanup Process**:

Before making the repository public, run BFG Repo-Cleaner to remove secrets from git history:

```bash
# 1. Create a backup of the repository
cp -r safeword_flutter safeword_flutter_backup

# 2. Install BFG (via Homebrew on macOS)
brew install bfg

# 3. Create a file listing secret patterns to remove
cat > secrets-to-remove.txt << 'EOF'
AIzaSyCYXcgz1LGLphtMN07m3kE_Z_UhJVBzi44
AIzaSyCClZad621slx2XikO_xsl-egbJlHVYXlM
AIzaSyB7UQftkQGYVm1OymRqnRVLGbR9YbMdSws
AIzaSyAHQtdlrg8Yp77fFJ001FddGVB7aojzIpQ
AIzaSyDkyiz1dcBUROysrHiDlw0faEaaNNKc3xA
AIzaSyBQ3T1S_mFzBuTiEjvv7ZlJAUwM2ljnNqs
ERkuc6JlLGcUV6VkNfD25HEexAG9vDiM
MTc0NDY2NDQwMDAwMA==-m4g05tL50nMcnOp4mu6NghsgkfXk1ZNVTPo26+2/Z0E=
MTc3ODc5MjQwMDAwMA==-E78AfLRtl+3TIkb/5WT229erKemntoDrE8tILiPWj5A=
Kjg5tvbXwSaFaDXTPPbnYU+/rLS6Ijpe+/1ASag2g5OPAbpj8PcOTg==
EOF

# 4. Run BFG to replace secrets with ***REMOVED***
bfg --replace-text secrets-to-remove.txt safeword_flutter.git

# 5. Clean up and gc
cd safeword_flutter
git reflog expire --expire=now --all && git gc --prune=now --aggressive

# 6. Force push (DESTRUCTIVE - coordinate with team)
git push --force
```

**After BFG Cleanup - ROTATE ALL KEYS**:
1. Regenerate all Google API keys in Google Cloud Console
2. Generate new Noonlight API secret
3. Generate new DaVoice keys
4. Generate new Picovoice key
5. Update keys in your local `android/local.properties` and `lib/secrets_dev.dart`

**Resources**:
- [BFG Repo-Cleaner](https://rtyley.github.io/bfg-repo-cleaner/)
- See `android/local.properties.example` for proper secrets template
- See `lib/secrets_dev.example.dart` for Dart secrets template

### 🟡 Firebase Configuration

**Decision Needed**: Firebase config files (`GoogleService-Info.plist`, `google-services.json`) contain project identifiers. Options:
1. Gitignore them and require contributors to set up their own Firebase project
2. Accept them as public (they don't contain secret keys, just project identifiers)

**Current Status**: Files are tracked in git but may need contributor guidance.

---

## Core Functionality Gaps

### Wake Word Detection

| Feature | Status | Notes |
|---------|--------|-------|
| Basic wake word detection | 🟢 Working | Using sherpa_onnx |
| Custom wake word models | 🟡 Partial | Model training pipeline not documented |
| Background detection (iOS) | 🟡 Partial | Works but battery optimization issues |
| Background detection (Android) | 🟡 Partial | Foreground service implemented |

**Known Issues**:
- [ ] Battery drain during extended background listening
- [ ] Model loading time on cold start needs optimization
- [ ] Need documentation for adding custom wake words

### Speaker Identification

| Feature | Status | Notes |
|---------|--------|-------|
| Voice enrollment | 🟢 Working | Multiple enrollment samples supported |
| Speaker verification | 🟢 Working | Basic threshold-based matching |
| Multi-speaker detection | 🔴 Not Started | Required for couple verification |
| Voice embedding storage | 🟢 Working | Encrypted in local database |

**Known Issues**:
- [ ] Verification accuracy degrades with background noise
- [ ] No fallback when speaker verification fails
- [ ] Need to test with diverse voice samples

### Consent Flow System

| Feature | Status | Notes |
|---------|--------|-------|
| Complete Consent flow | 🟢 Working | Full UI and logic |
| Healthy Consent flow | 🟢 Working | Full UI and logic |
| Ground Rules setup | 🟢 Working | Customizable rules |
| Consent history tracking | 🟡 Partial | Storage works, UI needs polish |
| Partner sync | 🔴 Partial | Database ready, sync not implemented |

**Known Issues**:
- [ ] Consent document versioning not fully implemented
- [ ] Partner consent sync via Bluetooth/NFC incomplete
- [ ] Need audit logging for consent changes

### Emergency Features

| Feature | Status | Notes |
|---------|--------|-------|
| Noonlight integration | 🟢 Working | API integration complete |
| Flic button support | 🟢 Working | All button actions mapped |
| GPS location sharing | 🟢 Working | Background location works |
| Emergency contact notification | 🟡 Partial | SMS works, push notification pending |

**Known Issues**:
- [ ] Noonlight requires paid subscription for production use
- [ ] Need fallback when Noonlight unavailable
- [ ] Silent alarm vs. audible alarm UX needs user testing

---

## Documentation Gaps

### 🔴 Missing Documentation

- [ ] **Architecture Overview**: High-level system design document
- [ ] **API Documentation**: Service interfaces and data models
- [ ] **Deployment Guide**: Step-by-step production deployment
- [ ] **Privacy Policy Template**: For apps using this codebase
- [ ] **Wake Word Training Guide**: How to create custom models

### 🟡 Needs Update

- [ ] **README.md**: Needs open-source focus (in progress)
- [ ] **CONTRIBUTING.md**: Not yet created
- [ ] **CLAUDE.md**: Mostly current, some sections outdated
- [ ] **Setup Guide**: Incomplete for new contributors

### 🟢 Adequate

- PRD documents in `docs/` folder
- Database migration documentation in CLAUDE.md
- Linting and code quality guides

---

## Testing Gaps

### Current Coverage

| Area | Coverage | Notes |
|------|----------|-------|
| Unit tests | ~40% | Good coverage on consent features |
| Integration tests | ~10% | Mostly manual testing |
| UI tests | ~5% | Minimal widget tests |
| E2E tests | 0% | Not implemented |

### Testing Infrastructure Needs

- [ ] Set up code coverage reporting in CI
- [ ] Add integration test suite for critical paths
- [ ] Create test fixtures for database operations
- [ ] Mock external services (Firebase, Noonlight, etc.)
- [ ] Add performance benchmarks for ML operations

---

## CI/CD Gaps

### 🔴 Not Implemented

- [ ] Automated testing on PR
- [ ] Code coverage reporting
- [ ] Automated iOS/Android builds
- [ ] Release automation
- [ ] Dependency vulnerability scanning

### Required for Production

1. GitHub Actions workflow for Flutter CI
2. Fastlane setup for iOS/Android deployment
3. Secrets management in CI environment
4. App signing key management

---

## Open-Source Readiness Checklist

### Legal & Licensing

- [x] LICENSE.md created (Kohlberg Kommons dual license)
- [x] INTELLECTUAL_PROPERTY.md with patent disclosure
- [ ] CONTRIBUTING.md with CLA or contributor agreement
- [ ] Code of Conduct
- [ ] Third-party license attribution file

### Repository Hygiene

- [ ] Scrub git history of secrets
- [ ] Remove or gitignore sensitive files
- [ ] Add `.env.example` templates
- [ ] Verify no personal data in test fixtures
- [ ] Add issue/PR templates

### Contributor Experience

- [ ] Clear setup instructions that work on fresh clone
- [ ] Development environment documentation
- [ ] Good first issues labeled
- [ ] Communication channels documented

---

## Feature Roadmap

### Phase 1: Foundation (Current)

Focus on making the codebase secure and contributor-ready.

- Clean secrets from git history
- Complete documentation for contributors
- Set up basic CI/CD
- Finish consent history feature

### Phase 2: Core Features

Complete the primary user-facing functionality.

- Partner sync via Bluetooth/NFC
- Multi-speaker detection
- Consent document versioning
- Push notification for partners

### Phase 3: Platform Maturity

Production hardening and scale.

- Performance optimization
- Comprehensive test coverage
- Accessibility audit and fixes
- Internationalization framework

### Phase 4: Ecosystem

Extend beyond the mobile app.

- Web dashboard for consent history
- API for institutional integration
- Hardware partner integrations (beyond Flic)
- Open wake word model repository

---

## How to Contribute

See [CONTRIBUTING.md](../CONTRIBUTING.md) for detailed guidelines.

**Quick Start for Contributors**:
1. Pick an item from the gaps above
2. Create an issue to discuss approach
3. Fork and implement
4. Submit PR with tests

**Priority Areas Needing Help**:
- Security review and secrets management
- Documentation improvements
- Test coverage expansion
- Accessibility improvements

---

## Contact

For questions about contributing or the project roadmap:

- **GitHub Issues**: For bugs and feature requests
- **Lifesaver Labs**: team@lifesaverlabs.org
- **David Clayman**: david@clayman.org

---

*This document is updated regularly. Last significant update: December 2025*
