# Security Policy

## Reporting a Vulnerability

The Safeword project takes security seriously. Given the sensitive nature of this application—handling consent data, personal voice recordings, and emergency services—we prioritize the responsible handling of security vulnerabilities.

### How to Report

**Please do NOT report security vulnerabilities through public GitHub issues.**

Instead, please report them via email to:

**security@lifesaverlabs.org**

### What to Include

When reporting a vulnerability, please include:

1. **Description**: A clear description of the vulnerability
2. **Impact**: What an attacker could achieve by exploiting it
3. **Steps to Reproduce**: Detailed steps to reproduce the issue
4. **Affected Components**: Which parts of the codebase are affected
5. **Suggested Fix**: If you have ideas for how to fix it (optional)

### What to Expect

- **Acknowledgment**: We will acknowledge receipt within 48 hours
- **Assessment**: We will assess the vulnerability and determine its severity
- **Updates**: We will keep you informed of our progress
- **Resolution**: We aim to resolve critical vulnerabilities within 7 days
- **Credit**: With your permission, we will credit you in the security advisory

### Scope

The following are in scope for security reports:

- Authentication and authorization bypasses
- Data exposure (consent records, voice embeddings, personal information)
- Encryption weaknesses or key management issues
- Emergency feature failures (false triggers or failure to trigger)
- Injection vulnerabilities (SQL, command, etc.)
- Privacy violations
- Insecure data storage

### Out of Scope

The following are generally out of scope:

- Denial of service attacks
- Social engineering attacks
- Physical attacks against devices
- Issues in third-party dependencies (report these upstream, but let us know)
- Issues requiring physical access to an unlocked device

## Security Considerations for Contributors

If you're contributing code, please be mindful of:

### Data Protection

- All sensitive data must be encrypted at rest using SQLCipher
- Voice embeddings and consent records are particularly sensitive
- Never log sensitive data, even in debug builds

### Authentication

- Biometric and PIN authentication protect sensitive features
- Never bypass authentication checks, even for testing
- Handle authentication failures gracefully

### Emergency Features

- Emergency features must fail safely (trigger help, not silence)
- Test emergency code paths thoroughly
- Never introduce delays in emergency response

### Third-Party Services

- Noonlight integration handles real emergency dispatch
- API keys must never be committed to version control
- Use the secrets templates provided in the repository

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| develop | :white_check_mark: |
| main    | :white_check_mark: |

As an early-stage project, we support the current development and main branches.

## Security-Related Configuration

See [SETUP.md](safeword-mobile/docs/contributing/SETUP.md) for information on:

- Setting up development secrets
- Configuring API keys
- Managing Firebase credentials

## Acknowledgments

We thank the security researchers who help keep Safeword safe. Contributors who report valid security issues will be acknowledged here (with permission).

---

*This security policy was last updated: December 2025*
