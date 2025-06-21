# GitHub Actions CI/CD Workflows

This directory contains the CI/CD workflows for the Steady Yes mobile application.

## Workflows Overview

### 1. CI - Test & Analyze (`ci.yml`)
**Triggers**: Pull requests and pushes to `develop` and `main` branches

**Purpose**: Ensures code quality and prevents broken builds from being merged

**Jobs**:
- **analyze**: Runs Flutter analyzer and checks code formatting
- **test**: Executes all unit and widget tests with coverage reporting
- **build-android**: Verifies Android build compiles successfully
- **build-ios**: Verifies iOS build compiles successfully
- **security-scan**: Checks for vulnerabilities in dependencies
- **check-secrets**: Scans for accidentally committed secrets

### 2. CD - Android Deploy (`cd-android.yml`)
**Triggers**: 
- Push to `main` branch
- Version tags (`v*.*.*`)
- Manual dispatch with track selection

**Purpose**: Builds and deploys Android app to Google Play Store

**Features**:
- Automatic version management from git tags
- Multiple deployment tracks (internal, alpha, beta, production)
- Signed AAB and APK generation
- Artifact upload for manual distribution
- Automatic Play Store deployment

### 3. CD - iOS Deploy (`cd-ios.yml`)
**Triggers**: 
- Push to `main` branch
- Version tags (`v*.*.*`)
- Manual dispatch with deployment target selection

**Purpose**: Builds and deploys iOS app to TestFlight/App Store

**Features**:
- Certificate and provisioning profile management
- Automatic version and build number updates
- TestFlight deployment
- App Store submission support
- dSYM upload for crash reporting

### 4. Release Management (`release.yml`)
**Triggers**: Manual dispatch with version input

**Purpose**: Manages version bumping and release creation

**Features**:
- Automatic version incrementing (major, minor, patch)
- Changelog generation from commits
- Git tag creation
- GitHub Release creation
- Triggers platform deployments

### 5. Deploy to Environment (`deploy-environment.yml`)
**Triggers**: Manual dispatch with environment and platform selection

**Purpose**: Deploys to different environments (dev, staging, production)

**Features**:
- Environment-specific Firebase configuration
- Different bundle IDs for each environment
- Platform-specific deployments
- Environment variable management

## Quick Start

### Running a CI Build
CI builds run automatically on PRs. To manually test:
```bash
git checkout -b feature/my-feature
# Make changes
git push origin feature/my-feature
# Open PR - CI will run automatically
```

### Creating a Release
1. Go to Actions tab in GitHub
2. Select "Release Management" workflow
3. Click "Run workflow"
4. Choose release type (major, minor, patch)
5. Optionally specify custom version
6. Select platforms to deploy

### Deploying to an Environment
1. Go to Actions tab
2. Select "Deploy to Environment"
3. Choose environment (development, staging, production)
4. Select platform(s)
5. Run workflow

## Required Secrets

See [SECRETS_SETUP.md](../SECRETS_SETUP.md) for detailed setup instructions.

### Critical Secrets:
- API Keys (Google Maps, Noonlight, etc.)
- Android signing credentials
- iOS certificates and provisioning profiles
- App Store Connect API credentials
- Firebase service accounts

## Troubleshooting

### Build Failures

**Flutter version mismatch**:
- Check `FLUTTER_VERSION` in workflow matches your local version
- Update in workflow files if needed

**Missing secrets**:
- Verify all required secrets are configured
- Check secret names match exactly (case-sensitive)

**Android signing issues**:
- Ensure keystore is properly base64 encoded
- Verify passwords and alias are correct

**iOS certificate issues**:
- Check certificate hasn't expired
- Ensure provisioning profile matches certificate
- Verify Team ID is correct

### Deployment Issues

**Google Play upload fails**:
- Check service account has proper permissions
- Verify app package name matches Play Console
- Ensure version code is incremented

**TestFlight upload fails**:
- Verify App Store Connect API key is valid
- Check provisioning profile includes all capabilities
- Ensure bundle ID matches App Store Connect

## Best Practices

1. **Always test locally first**:
   ```bash
   flutter analyze
   flutter test
   flutter build apk --debug
   flutter build ios --debug --no-codesign
   ```

2. **Use semantic versioning**: Major.Minor.Patch (e.g., 1.2.3)

3. **Write descriptive commit messages**: They appear in changelogs

4. **Review artifacts**: Download and test builds before production deployment

5. **Monitor deployments**: Check Slack notifications and GitHub Actions logs

## Workflow Customization

### Adding a New Job
```yaml
my-custom-job:
  name: My Custom Job
  runs-on: ubuntu-latest
  steps:
    - uses: actions/checkout@v4
    - name: Run custom task
      run: echo "Custom task"
```

### Adding Environment Variables
```yaml
env:
  MY_VAR: "value"
  ANOTHER_VAR: ${{ secrets.MY_SECRET }}
```

### Conditional Execution
```yaml
if: github.ref == 'refs/heads/main' || startsWith(github.ref, 'refs/tags/')
```

## Support

For issues with workflows:
1. Check GitHub Actions logs for detailed error messages
2. Verify all secrets are properly configured
3. Ensure your branch is up to date with main
4. Contact the development team if issues persist