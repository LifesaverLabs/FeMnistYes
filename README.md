# FeMnist Y⁵es™ / Safeword™

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue.svg)](https://flutter.dev/)
[![License](https://img.shields.io/badge/License-Kohlberg%20Kommons-green.svg)](LICENSE.md)
[![Platform](https://img.shields.io/badge/Platform-iOS%20%7C%20Android-lightgrey.svg)]()
[![Patent](https://img.shields.io/badge/Patent-US%2012%2C347%2C301-yellow.svg)](INTELLECTUAL_PROPERTY.md)

**A voice-activated consent management and safety technology system for intimate relationships.**

---

## What Is Safeword™?

Safeword™ is an open-source mobile application that uses voice recognition, wake word detection, and real-time consent tracking to help prevent sexual assault and improve communication in intimate relationships.

The app provides:
- **Wake word detection** — Voice-activated safety phrases that can trigger help
- **Speaker identification** — Verify who is speaking for consent validation
- **Consent flows** — Structured communication tools for establishing boundaries
- **Emergency integration** — Optional dispatch services when safety is at risk

---

## Repository Layout

| Folder | Contents |
|--------|----------|
| [safeword-mobile/](safeword-mobile/) | The Safeword Flutter application (iOS + Android) |
| `saferyes-mobile/` | *(coming soon)* A second Flutter application built from a new design |

Repo-level documents (license, IP, security policy) live at the root; everything app-specific — code, docs, tooling — lives inside each app folder.

---

## Project Status

> **This is an early-stage open-source project with known gaps.**

We are transparent about what works, what doesn't, and what needs help. See the full assessment:

**[📋 Project Status: Gaps, Gulfs, and Roadmap](safeword-mobile/docs/PROJECT_STATUS.md)**

### Quick Status

| Area | Status |
|------|--------|
| Wake word detection | 🟢 Working |
| Speaker identification | 🟢 Working |
| Consent flows | 🟢 Working |
| Partner sync | 🟡 Partial |
| Security & Secrets | 🟡 Partial |
| Documentation | 🟢 Good |
| CI/CD | 🟢 Good |
| Test coverage | 🟡 ~40% |

---

## Getting Started

### Prerequisites

- Flutter 3.x or later
- Xcode (iOS) or Android Studio (Android)
- A Firebase project (for authentication)

### Quick Start

```bash
# Clone the repository
git clone https://github.com/lifesaverlabs/safeword_flutter.git
cd safeword_flutter/safeword-mobile

# Install dependencies
flutter pub get

# Copy and configure secrets
cp android/local.properties.example android/local.properties
# Edit local.properties with your API keys

# Run the app
flutter run
```

### Configuration

See [CLAUDE.md](safeword-mobile/CLAUDE.md) for comprehensive development documentation, including:
- Secrets management
- Database migrations
- Wake word model setup
- Testing guidelines

---

## Documentation

| Document | Purpose |
|----------|---------|
| [CLAUDE.md](safeword-mobile/CLAUDE.md) | Development guidelines and architecture |
| [LICENSE.md](LICENSE.md) | Kohlberg Kommons dual license (CC0 + MIT) |
| [INTELLECTUAL_PROPERTY.md](INTELLECTUAL_PROPERTY.md) | Patent disclosure and third-party warnings |
| [SECURITY.md](SECURITY.md) | Security policy and vulnerability reporting |
| [docs/PROJECT_STATUS.md](safeword-mobile/docs/PROJECT_STATUS.md) | Known gaps and roadmap |

### Contributor Documentation

| Document | Purpose |
|----------|---------|
| [CONTRIBUTING.md](safeword-mobile/docs/contributing/CONTRIBUTING.md) | How to contribute to the project |
| [SETUP.md](safeword-mobile/docs/contributing/SETUP.md) | Development environment setup |
| [CODE_OF_CONDUCT.md](safeword-mobile/docs/contributing/CODE_OF_CONDUCT.md) | Community standards |

### Product Requirements

The [safeword-mobile/docs/](safeword-mobile/docs/) folder contains PRDs for major features:
- Consent history tracking
- Partner database and linking
- Speaker identification
- Database-driven consent screens

---

## Architecture Overview

```
safeword-mobile/
└── lib/
    ├── database/          # Encrypted SQLite with migrations
    ├── features/          # Feature modules (consent, user management)
    ├── presentation/      # UI screens and widgets
    ├── service/           # Core services (wake word, speaker ID, auth)
    └── models/            # Data models
```

### Key Technologies

- **State Management**: BLoC pattern with Provider
- **Database**: SQLCipher (encrypted SQLite) with Drift
- **ML**: Sherpa ONNX for wake word and speaker identification
- **Security**: Biometric auth, encrypted storage, secure key management

---

## Contributing

We welcome contributions from developers who share our mission of building technology that supports consent and prevents harm.

**Before contributing, please read:**
- [CONTRIBUTING.md](safeword-mobile/docs/contributing/CONTRIBUTING.md) — Contribution guidelines
- [SETUP.md](safeword-mobile/docs/contributing/SETUP.md) — Development environment setup
- [CODE_OF_CONDUCT.md](safeword-mobile/docs/contributing/CODE_OF_CONDUCT.md) — Community standards
- [INTELLECTUAL_PROPERTY.md](INTELLECTUAL_PROPERTY.md) — Patent and ethical use requirements

### Priority Areas

We especially need help with:
- Security review and documentation
- Test coverage expansion
- Accessibility improvements
- Performance optimization

See [docs/PROJECT_STATUS.md](safeword-mobile/docs/PROJECT_STATUS.md) for specific gaps that need work.

### Development Workflow

```bash
# All development happens inside the app folder
cd safeword-mobile

# Run tests before committing
flutter test

# Run linter
flutter analyze

# Format code
dart format .

# Full precommit checks
./scripts/precommit.sh
```

---

## Legal

### License

This project is released under the **Kohlberg Kommons** dual license:
- **Content** (documentation, personal narratives): [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/)
- **Code**: [MIT License](https://opensource.org/licenses/MIT)

See [LICENSE.md](LICENSE.md) for full terms.

### Patent Notice

The underlying technology is protected by:
- **US Patent 12,347,301 B1** (Issued)
- **PCT/US25/32618** (Pending)

Use of this code is subject to the Kohlberg Kommons conditions. See [INTELLECTUAL_PROPERTY.md](INTELLECTUAL_PROPERTY.md) for:
- How patent rights may be exercised
- Warning about third-party patents (Chaar Patent)
- Your responsibilities as a contributor or user

---

## Contact

**Lifesaver Labs Public Benefit Corporation**
team@lifesaverlabs.org

**David Clayman** (Project Author)
david@clayman.org

---

*Building the consent infrastructure that should have existed decades ago.*
