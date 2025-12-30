# Project Status: Gaps, Gulfs, and Roadmap

*Last updated: December 2025*

This document tracks the known gaps between the current state of Safeword™ and a production-ready, maintainable open-source project. It serves as a transparent backlog for contributors and a honest assessment for anyone evaluating this codebase.

---

## Status Overview

| Category | Status | Priority |
|----------|--------|----------|
| Core Functionality | 🟡 Partial | High |
| Security & Secrets | 🟡 Partial | Medium |
| Documentation | 🟢 Good | - |
| Testing | 🟡 Partial | High |
| CI/CD | 🟢 Good | - |
| Open-Source Readiness | 🟢 Good | - |

**Legend**: 🟢 Good | 🟡 Partial | 🔴 Needs Work

---

## Security & Secrets Management

### 🟢 Git History Cleaned (Completed December 2025)

**Status**: BFG Repo-Cleaner was used to scrub secrets from git history. Force push completed to both `main` and `develop` branches.

**Current File Status**:
- ✅ `ios/Runner.xcscheme` - Replaced with placeholders
- ✅ `android/app/src/main/AndroidManifest.xml` - Now uses `${GOOGLE_MAPS_API_KEY}` placeholder
- ✅ `lib/secrets_dev.dart` - Gitignored, template in `secrets_dev.example.dart`
- ✅ Git history scrubbed with BFG Repo-Cleaner

**Secrets Setup for Contributors**:
- See `lib/secrets_dev.example.dart` for Dart secrets template
- See `android/local.properties.example` for Android secrets template
- See [SETUP.md](contributing/SETUP.md) for full setup instructions

**Key Rotation Status**:
The following keys were exposed in git history and may optionally be rotated (repository was private with trusted access only):
- Google Maps API Keys
- Google Civic API Keys
- Noonlight Secret
- DaVoice API Key and License Key
- Picovoice Porcupine Key
- Analytics Token

### 🟢 Firebase Configuration

**Decision**: Firebase config files (`GoogleService-Info.plist`, `google-services.json`) are tracked in git. They contain project identifiers but no secret keys. Contributors can use the existing Lifesaver Labs Firebase project for development, or set up their own Firebase project if preferred.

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

## Documentation

### 🟢 Contributor Documentation (Complete)

- ✅ **[CONTRIBUTING.md](contributing/CONTRIBUTING.md)**: Guidelines for contributors
- ✅ **[SETUP.md](contributing/SETUP.md)**: Development environment setup
- ✅ **[CODE_OF_CONDUCT.md](contributing/CODE_OF_CONDUCT.md)**: Community standards
- ✅ **README.md**: Open-source focused introduction
- ✅ **CLAUDE.md**: AI assistant guidelines (comprehensive)

### 🟡 Future Documentation

- [ ] **Architecture Overview**: High-level system design document
- [ ] **API Documentation**: Service interfaces and data models
- [ ] **Deployment Guide**: Step-by-step production deployment
- [ ] **Privacy Policy Template**: For apps using this codebase
- [ ] **Wake Word Training Guide**: How to create custom models

### 🟢 Existing Documentation

- PRD documents in `docs/` folder
- Database migration documentation in CLAUDE.md
- Linting and code quality guides
- Open Source Licenses screen in app (Settings > Open Source Licenses)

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

## CI/CD

### 🟢 Implemented (December 2025)

GitHub Actions workflows are configured for continuous integration:

- ✅ **analyze.yml**: Runs `flutter analyze` on push/PR to develop and main
- ✅ **test.yml**: Runs `flutter test` on push/PR to develop and main
- ✅ **mise integration**: Workflows use mise for consistent tooling

### 🟡 Future Improvements

- [ ] Code coverage reporting
- [ ] Automated iOS/Android builds
- [ ] Release automation
- [ ] Dependency vulnerability scanning
- [ ] Fastlane setup for deployment
- [ ] App signing key management in CI

---

## Open-Source Readiness Checklist

### Legal & Licensing

- [x] LICENSE.md created (Kohlberg Kommons dual license)
- [x] INTELLECTUAL_PROPERTY.md with patent disclosure
- [x] CONTRIBUTING.md with ethical use reminder and contributor guidelines
- [x] Code of Conduct (Contributor Covenant adapted)
- [x] Third-party license attribution (in-app Open Source Licenses screen)

### Repository Hygiene

- [x] Scrub git history of secrets (BFG Repo-Cleaner)
- [x] Remove or gitignore sensitive files
- [x] Add secrets templates (`secrets_dev.example.dart`, `local.properties.example`)
- [ ] Verify no personal data in test fixtures
- [x] Add issue/PR templates

### Contributor Experience

- [x] Clear setup instructions (SETUP.md)
- [x] Development environment documentation
- [ ] Good first issues labeled
- [x] Communication channels documented

---

## Known Flaws

### 🔴 Application Size (231 MB iOS, 259 MB Android debug)

The app is significantly larger than typical mobile applications due to bundled ML/AI models and native libraries.

**Size Breakdown**:

| Component | iOS Size | Android Size | Purpose |
|-----------|----------|--------------|---------|
| **ML Models (assets)** | 119 MB | 119 MB | Speech/speaker recognition |
| sherpa_onnx/asr (encoder.onnx) | 67 MB | 67 MB | Speech-to-text |
| sherpa_onnx/speaker_id | 28 MB | 28 MB | Speaker identification |
| speakerverification_speakernet.nemo | 21 MB | 21 MB | Speaker verification |
| speaker_embedding_model.tflite | 1.8 MB | 1.8 MB | Speaker embeddings |
| **Native Libraries** | | | |
| sherpa_onnx framework/libs | 28 MB | ~15-18 MB/arch | ONNX ML runtime |
| libonnxruntime | - | 18 MB (x86), 16 MB (arm64) | ONNX runtime |
| grpc framework | 12 MB | - | Firebase Firestore |
| Flutter runtime | 9 MB | 30-37 MB/arch | Flutter engine |
| SQLCipher | 1.3 MB | ~5 MB | Encrypted database |
| **Debug Bloat (Android only)** | | | |
| kernel_blob.bin | - | 87 MB | Debug/JIT data |
| Vulkan validation layer | - | 15 MB | Debug graphics |

**Root Causes**:

1. **Multiple redundant speaker verification models**: The app bundles 3 different approaches (sherpa_onnx speaker_id, speakerverification_speakernet.nemo, speaker_embedding_model.tflite) totaling ~51 MB. Only one is needed in production.

2. **Full ASR model bundled**: The 67 MB encoder.onnx is a complete speech-to-text model. A smaller model or on-demand download could reduce this.

3. **Debug build includes all CPU architectures**: Android debug APK includes arm64, armv7, and x86_64 native libraries (~3x larger than necessary).

**Potential Optimizations**:

- [ ] Remove unused speaker verification models (keep only one approach)
- [ ] Investigate smaller ASR models or on-demand model download
- [ ] Use `--split-per-abi` for Android release builds
- [ ] Consider App Bundle (.aab) instead of universal APK
- [ ] Lazy-load ML models only when features are used
- [ ] Move large models to expansion files or on-demand resources

**Expected Optimized Sizes**:
- iOS release: ~80-100 MB (with single speaker model + smaller ASR)
- Android release (per-ABI): ~60-80 MB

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

See [CONTRIBUTING.md](contributing/CONTRIBUTING.md) for detailed guidelines.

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
