# Contributing to Safeword

Thank you for your interest in contributing to Safeword. This project exists to help prevent sexual assault and unwanted harm through technology that supports consent practices. Every contribution matters.

## Before You Begin

Please read and understand:

1. **[CODE_OF_CONDUCT.md](./CODE_OF_CONDUCT.md)** - Our community standards
2. **[SETUP.md](./SETUP.md)** - Environment setup instructions
3. **[LICENSE.md](../../LICENSE.md)** - Kohlberg Kommons dual license (CC0 + MIT)
4. **[INTELLECTUAL_PROPERTY.md](../../INTELLECTUAL_PROPERTY.md)** - Patent disclosure and ethical use requirements

## Ethical Use Reminder

Safeword is released under a permissive license, but the underlying technology is protected by patents held by Lifesaver Labs Public Benefit Corporation. These patents exist to ensure the technology serves its intended purpose: preventing harm and supporting consent.

**If you fork or branch this code**, your use is subject to patent enforcement if your application veers from the mission of preventing sexual assault, supporting consent practices, or protecting people from harm. We welcome builders who share our values.

## How to Contribute

### 1. Find Something to Work On

- Check [PROJECT_STATUS.md](../PROJECT_STATUS.md) for known gaps and priorities
- Look for issues labeled `good first issue` or `help wanted`
- Propose new features by opening an issue first

### 2. Set Up Your Environment

Follow the instructions in [SETUP.md](./SETUP.md) to get a working development environment.

### 3. Create a Branch

```bash
# Fork the repository on GitHub, then:
git clone https://github.com/YOUR_USERNAME/safeword_flutter.git
cd safeword_flutter
git checkout -b feature/your-feature-name
```

Use descriptive branch names:
- `feature/add-consent-history-export`
- `fix/speaker-verification-crash`
- `docs/improve-setup-guide`

### 4. Make Your Changes

- Follow the existing code style (see [Code Style](#code-style) below)
- Write tests for new functionality
- Update documentation if needed
- Keep commits focused and atomic

### 5. Test Your Changes

```bash
# Run the linter
flutter analyze

# Run tests
flutter test

# Build to verify no compilation errors
flutter build ios --no-codesign
flutter build apk --debug
```

### 6. Submit a Pull Request

- Push your branch to your fork
- Open a PR against the `develop` branch
- Fill out the PR template completely
- Link any related issues

## Code Style

### Dart/Flutter Conventions

- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- Use `dart format` for consistent formatting
- Sort imports using `dart run import_sorter:main`
- Maximum line length: 120 characters

### File Organization

```
lib/
├── features/          # Feature modules (clean architecture)
├── models/            # Data models
├── presentation/      # UI (screens, widgets)
├── service/           # Business logic and services
└── database/          # Database layer
```

### Naming Conventions

- Files: `snake_case.dart`
- Classes: `PascalCase`
- Functions/variables: `camelCase`
- Constants: `camelCase` or `SCREAMING_SNAKE_CASE` for true constants

### Comments and Documentation

- Add comments only where logic isn't self-evident
- Document public APIs with `///` doc comments
- Don't add comments to unchanged code in your PR

## Commit Messages

Use clear, descriptive commit messages:

```
APP-XXX: Brief description of what changed

- More detail if needed
- Another detail
```

If you don't have a Jira task code, use a descriptive prefix:
- `feat:` for new features
- `fix:` for bug fixes
- `docs:` for documentation
- `refactor:` for code restructuring
- `test:` for adding tests

## Pull Request Guidelines

### PR Size

- Keep PRs focused on a single concern
- Large features should be broken into smaller PRs
- If a PR touches more than 10 files, consider splitting it

### PR Description

Your PR description should include:
- What the change does
- Why it's needed
- How to test it
- Screenshots for UI changes

### Review Process

1. Automated checks must pass (CI/CD)
2. At least one maintainer review required
3. Address feedback promptly
4. Squash commits when merging (if requested)

## Testing Requirements

### For Bug Fixes

- Add a test that reproduces the bug
- Verify the test fails before your fix
- Verify the test passes after your fix

### For New Features

- Unit tests for business logic
- Widget tests for UI components
- Integration tests for critical paths

### Test Location

```
test/
├── features/          # Feature-specific tests
├── service/           # Service tests
├── presentation/      # Widget tests
└── integration_test/  # End-to-end tests
```

## Security Considerations

### Never Commit Secrets

- API keys, tokens, and credentials must never be committed
- Use `lib/secrets_dev.dart` (gitignored) for local development
- See [SETUP.md](./SETUP.md) for secrets configuration

### Security-Sensitive Changes

If your PR touches:
- Authentication or authorization
- Encryption or key management
- Data storage or transmission
- Emergency features

Please note this in your PR description for extra review attention.

## Getting Help

- **Questions about contributing**: Open a GitHub issue with `[Question]` prefix
- **Setup problems**: Check [SETUP.md](./SETUP.md) troubleshooting section
- **Project direction**: See [PROJECT_STATUS.md](../PROJECT_STATUS.md)

## Recognition

Contributors are recognized in:
- Git commit history
- Release notes for significant contributions
- The project's contributors list

## Contact

- **GitHub Issues**: For bugs, features, and questions
- **Lifesaver Labs**: team@lifesaverlabs.org
- **David Clayman**: david@clayman.org

---

Thank you for helping make consent technology accessible to everyone.
