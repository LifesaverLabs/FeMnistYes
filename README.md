# Steady Yes Mobile App

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue.svg)](https://flutter.dev/)
[![License](https://img.shields.io/badge/License-Proprietary-red.svg)]()
[![Platform](https://img.shields.io/badge/Platform-iOS%20%7C%20Android-lightgrey.svg)]()
[![Patent](https://img.shields.io/badge/Patent-Pending-yellow.svg)]()

## Overview

Steady Yes is a comprehensive Flutter mobile application focused on promoting happiness, health, and wellbeing in intimate relationships through intelligent consent management and supportive safety features. The app uses advanced ML capabilities including wake word detection, speaker identification, and comprehensive consent tracking to enhance communication, build trust, and create positive intimate experiences while providing optional safety tools when needed.

## Mission: Happiness, Health & Wellbeing First

Steady Yes is designed to **enhance intimacy and promote positive relationships** by:
- **Building Trust**: Clear communication and mutual understanding
- **Promoting Health**: Supporting informed decisions about intimate health
- **Encouraging Happiness**: Creating positive, consensual experiences
- **Providing Safety**: Optional emergency features as a supportive backdrop

The app's primary goal is to make intimate relationships more fulfilling, communicative, and joyful, with safety features serving as a reassuring foundation rather than the main focus.

## Key Features

### 💕 Relationship & Wellbeing
- **Consent Communication**: Tools for clear, positive intimate communication
- **Health Tracking**: Support for informed intimate health decisions
- **Relationship Analytics**: Insights into communication patterns and relationship health
- **Educational Content**: Resources for healthy intimate relationships
- **Partner Connection**: QR code pairing for shared experiences and communication

### 🎙️ Voice & Audio Processing
- **Intelligent Communication**: Voice-activated consent and communication tools
- **Speaker Identification**: Personalized experiences through voice recognition
- **Custom Phrases**: Personalized safewords and communication preferences
- **Audio Memory**: Secure session recording for reflection and improvement

### 🤝 Consent & Communication Management
- **Positive Consent Flows**: Complete Consent, Healthy Consent, and Ground Rules
- **Communication Scoring**: Relationship health metrics and feedback
- **Session Insights**: Analytics to improve communication and intimacy
- **Progress Tracking**: Growth in communication skills and relationship satisfaction

### 🌟 Health & Happiness Features
- **Mood Tracking**: Pre and post-session emotional wellbeing
- **Health Reminders**: Intimate health and safety check-ins
- **Achievement System**: Celebrating positive communication milestones
- **Personalized Insights**: Data-driven suggestions for relationship improvement

### 🛡️ Supportive Safety (When Needed)
- **Emergency Response**: Optional Noonlight dispatch integration
- **Flic Button Integration**: Discrete hardware emergency triggers
- **GPS Safety**: Location sharing for trusted contacts
- **Background Monitoring**: Unobtrusive safety monitoring

### 🔐 Privacy & Security
- **Complete Privacy**: End-to-end encryption for all personal data
- **Biometric Security**: Secure access with PIN and biometric verification
- **Data Control**: User-controlled data retention and sharing
- **Secure Storage**: Military-grade encryption for sensitive information

## Architecture

### Clean Architecture Pattern
- **Domain Layer**: Business logic focused on relationship health and communication
- **Data Layer**: Secure repository implementations for personal data
- **Presentation Layer**: Intuitive UI promoting positive user experiences

### State Management
- **BLoC Pattern**: Complex state management for communication flows
- **Provider**: Navigation and relationship progress tracking
- **Cubits**: Lightweight state management for health and mood features

### Database
- **SQLCipher**: Encrypted database protecting intimate personal data
- **Drift**: Type-safe operations for relationship and health data
- **Migration System**: Secure schema evolution with privacy preservation

## Getting Started

### Prerequisites
- Flutter 3.x or later
- Dart 3.x or later
- Xcode (for iOS development)
- Android Studio (for Android development)
- Valid API keys for optional services

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd steadyyes_mobile
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Setup configuration** (see [Configuration](#configuration))

4. **Run the app**
   ```bash
   # Using mise tasks (recommended)
   mise run run:ios-dev       # iOS with environment variables
   mise run run:android       # Android
   
   # Or directly
   flutter run
   ```

### Development Commands

```bash
# Code quality
mise lint              # Run linter
mise test              # Run tests
flutter analyze        # Static analysis

# Building
mise build:ios-prod    # iOS production build
flutter build apk --release  # Android release

# Formatting and linting
dart format .          # Format code
dart run import_sorter:main  # Sort imports
./scripts/precommit.sh # Run comprehensive checks
```

## Configuration

### Required Secrets
Create `android/local.properties` with:
```properties
GOOGLE_MAPS_API_KEY=your_key_here
GOOGLE_CIVIC_API_KEY_IOS=your_key_here
NOONLIGHT_SECRET=your_key_here
ANALYTICS_TOKEN=your_key_here
MY_SECRET_API_KEY=your_key_here
```

### Firebase Setup
1. Add `ios/Runner/GoogleService-Info.plist` for iOS
2. Add `android/app/google-services.json` for Android
3. Configure Firebase Authentication and Firestore

### Voice Model Setup
- iOS: Add ONNX models to Xcode's Copy Bundle Resources
- Android: Place models in `android/app/src/main/assets/`

## Project Structure

```
lib/
├── cubit/                 # BLoC cubits for state management
├── database/             # Encrypted database and migrations
├── features/             # Feature modules (consent, health, communication)
├── models/               # Data models for relationships and health
├── presentation/         # UI screens focused on positive experiences
├── service/              # Business logic for wellbeing and communication
└── utilities/            # Helper functions and relationship tools

test/                     # Comprehensive testing suite
docs/                     # Documentation and product requirements
scripts/                  # Build and development scripts
```

### Key Services
- `ConsentCommunicationManager`: Positive communication facilitation
- `RelationshipAnalyticsService`: Health and happiness insights
- `WellbeingTracker`: Mood and satisfaction monitoring
- `VoicePersonalizationService`: Customized communication preferences
- `PrivacyManager`: User-controlled data protection
- `SafetyBackgroundService`: Unobtrusive emergency features

## Development Philosophy

### Happiness-First Development
- Design features that promote joy and positive communication
- Prioritize user empowerment and relationship growth
- Make safety features supportive, not prominent
- Focus on building trust and intimacy through technology

### Privacy by Design
- Encrypt all personal and intimate data
- Give users complete control over their information
- Minimize data collection to essential relationship insights
- Transparent privacy practices and data handling

## Testing

### Testing Philosophy
- Test for positive user experiences and relationship outcomes
- Verify privacy and security protections
- Ensure communication features promote healthy interactions
- Validate emergency features work when needed but stay unobtrusive

```bash
flutter test                    # All tests
flutter test test/path/to/file  # Specific test file
flutter test --coverage        # With coverage
```

## Development Workflow

### Git Guidelines
- Include Jira task code in commits: `APP-XXX: description`
- Focus commit messages on user value and relationship benefits
- Run comprehensive tests before committing
- Follow conventional commit format for clarity

### Code Quality
- Follow Dart style guide for clean, readable code
- Use strict linting rules for consistency
- Maintain high test coverage for user trust
- Document APIs with focus on positive outcomes

## Deployment

### iOS Production Build
```bash
mise build:ios-prod
# or
./build_ios_prod.sh
```

### Android Production Build
```bash
flutter build apk --release
flutter build appbundle --release  # For Play Store
```

## Documentation

- **CLAUDE.md**: Comprehensive development guidelines
- **docs/**: Product requirements focused on user happiness and health
- **lib/docs/**: Feature documentation emphasizing positive outcomes
- **API Documentation**: Generated from code with user-benefit focus

## Contributing

1. Write PRDs that prioritize user happiness and relationship health
2. Follow test-first development with positive outcome validation
3. Design features that enhance intimacy and communication
4. Maintain comprehensive documentation focused on user benefits
5. Use provided development tools to ensure quality and privacy

## Privacy & Security

Steady Yes takes privacy seriously because intimate data requires the highest protection:
- **End-to-end encryption** for all communication and personal data
- **Local data encryption** using military-grade SQLCipher
- **Biometric authentication** for secure access
- **Zero-knowledge architecture** - we can't access your intimate data
- **User-controlled retention** - you decide how long to keep your data
- **Transparent practices** - clear documentation of all data handling

## Support & Community

For support, questions, or to contribute to making relationships happier and healthier:
- CLAUDE.md for development guidelines
- docs/ directory for product vision and requirements
- Jira project for feature requests and improvements
- Community guidelines focused on positive, supportive interactions

## Intellectual Property

**Patent Pending**: This application and its innovative consent management and safety technologies are protected under:
- US Patent Application No. 19/061,480 (Allowed)
- International Patent Application No. PCT/US2025/32618

## License

Proprietary - Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

---

*Building technology that makes intimate relationships happier, healthier, and more fulfilling.* 💕
