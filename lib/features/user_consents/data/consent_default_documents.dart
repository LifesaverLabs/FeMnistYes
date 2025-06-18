// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import '../domain/consent_document.dart';
import '../domain/consent_type.dart';

class ConsentDefaultDocuments {
  
  static ConsentDocument getDocument(ConsentTypeId typeId) {
    final now = DateTime.now();
    final documentId = '${typeId.value}_v1_${now.millisecondsSinceEpoch}';
    
    switch (typeId) {
      case ConsentTypeId.termsAndConditions:
        return ConsentDocument(
          documentId: documentId,
          consentTypeId: typeId,
          version: '1.0',
          title: 'Terms & Conditions',
          content: _termsAndConditionsContent,
          summary: 'Core service agreement for using Steady Yes!',
          effectiveDate: now,
          createdAt: now,
          isActive: true,
          requiresReConsent: false,
        );
        
      case ConsentTypeId.privacyPolicy:
        return ConsentDocument(
          documentId: documentId,
          consentTypeId: typeId,
          version: '1.0',
          title: 'Privacy Policy',
          content: _privacyPolicyContent,
          summary: 'How we collect, use, and protect your data',
          effectiveDate: now,
          createdAt: now,
          isActive: true,
          requiresReConsent: false,
        );
        
      case ConsentTypeId.ageVerification:
        return ConsentDocument(
          documentId: documentId,
          consentTypeId: typeId,
          version: '1.0',
          title: 'Age Verification',
          content: _ageVerificationContent,
          summary: 'Confirmation that you are 18 years or older',
          effectiveDate: now,
          createdAt: now,
          isActive: true,
          requiresReConsent: false,
        );
        
      case ConsentTypeId.marketingCommunications:
        return ConsentDocument(
          documentId: documentId,
          consentTypeId: typeId,
          version: '1.0',
          title: 'Marketing Communications',
          content: _marketingContent,
          summary: 'Receive updates and promotional content',
          effectiveDate: now,
          createdAt: now,
          isActive: true,
          requiresReConsent: false,
        );
        
      case ConsentTypeId.dataSharing:
        return ConsentDocument(
          documentId: documentId,
          consentTypeId: typeId,
          version: '1.0',
          title: 'Partner Data Sharing',
          content: _dataSharingContent,
          summary: 'Share anonymized data with trusted partners',
          effectiveDate: now,
          createdAt: now,
          isActive: true,
          requiresReConsent: false,
        );
        
      case ConsentTypeId.researchParticipation:
        return ConsentDocument(
          documentId: documentId,
          consentTypeId: typeId,
          version: '1.0',
          title: 'Research Participation',
          content: _researchContent,
          summary: 'Contribute to consent education research',
          effectiveDate: now,
          createdAt: now,
          isActive: true,
          requiresReConsent: false,
        );
        
      case ConsentTypeId.safetyCommitment:
        return ConsentDocument(
          documentId: documentId,
          consentTypeId: typeId,
          version: '1.0',
          title: 'Safety Commitment',
          content: _safetyCommitmentContent,
          summary: 'Additional safety features and protocols',
          effectiveDate: now,
          createdAt: now,
          isActive: true,
          requiresReConsent: false,
        );
    }
  }
  
  static const String _termsAndConditionsContent = '''
# Steady Yes! Terms & Conditions

Last Updated: [Date]

## 1. Acceptance of Terms

By accessing and using the Steady Yes! mobile application ("App"), you agree to be bound by these Terms & Conditions ("Terms"). If you do not agree to these Terms, please do not use the App.

## 2. Description of Service

Steady Yes! provides a consent management and safety platform designed to:
- Facilitate clear communication of consent
- Provide emergency assistance features
- Enable wake word detection for safety
- Track and validate consent in real-time

## 3. User Requirements

You must:
- Be at least 18 years of age
- Provide accurate and complete information
- Maintain the confidentiality of your account
- Notify us immediately of any unauthorized use

## 4. Consent and Safety Features

### 4.1 Consent Tracking
The App allows you to:
- Create and manage consent agreements
- Track consent status in real-time
- Access consent history
- Withdraw consent at any time

### 4.2 Emergency Features
- Wake word detection for emergency situations
- Integration with emergency services
- Location sharing for safety purposes
- Panic button functionality

## 5. Privacy and Data Protection

Your privacy is important to us. Please review our Privacy Policy for information about how we collect, use, and protect your data.

## 6. User Responsibilities

You agree to:
- Use the App lawfully and respectfully
- Not misuse emergency features
- Keep your account information secure
- Report any bugs or vulnerabilities

## 7. Intellectual Property

All content, features, and functionality of the App are owned by Steady Yes! and are protected by international copyright, trademark, and other intellectual property laws.

## 8. Disclaimers

### 8.1 Service Availability
We strive to maintain service availability but cannot guarantee uninterrupted access.

### 8.2 Emergency Services
While we facilitate emergency assistance, we are not a replacement for professional emergency services.

### 8.3 Medical Advice
The App does not provide medical advice. Consult healthcare professionals for medical concerns.

## 9. Limitation of Liability

To the fullest extent permitted by law, Steady Yes! shall not be liable for any indirect, incidental, special, or consequential damages arising from your use of the App.

## 10. Indemnification

You agree to indemnify and hold harmless Steady Yes! from any claims arising from your use of the App or violation of these Terms.

## 11. Modifications

We may update these Terms from time to time. Continued use of the App after changes constitutes acceptance of the new Terms.

## 12. Termination

We may terminate or suspend your account for violations of these Terms. You may delete your account at any time.

## 13. Governing Law

These Terms are governed by the laws of [Jurisdiction], without regard to conflict of law principles.

## 14. Contact Information

For questions about these Terms, contact us at:
- Email: legal@steadyyes.com
- Address: [Company Address]

## 15. Entire Agreement

These Terms constitute the entire agreement between you and Steady Yes! regarding the use of the App.

By using Steady Yes!, you acknowledge that you have read, understood, and agree to be bound by these Terms & Conditions.
''';

  static const String _privacyPolicyContent = '''
# Steady Yes! Privacy Policy

Last Updated: [Date]

## 1. Introduction

Steady Yes! ("we," "our," or "us") is committed to protecting your privacy. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our mobile application.

## 2. Information We Collect

### 2.1 Personal Information
- Name and contact details
- Date of birth (for age verification)
- Email address
- Emergency contact information

### 2.2 Consent Data
- Consent records and timestamps
- Consent withdrawal information
- Session recordings (with permission)
- Wake word detections

### 2.3 Device Information
- Device ID and type
- Operating system
- IP address
- Location data (when permitted)

### 2.4 Usage Data
- App interactions
- Feature usage
- Performance metrics
- Crash reports

## 3. How We Use Your Information

We use your information to:
- Provide and maintain our services
- Verify your age and identity
- Process consent agreements
- Enable emergency features
- Improve user experience
- Comply with legal obligations

## 4. Data Sharing

### 4.1 We DO NOT sell your personal data

### 4.2 We may share data with:
- Emergency services (in emergency situations)
- Service providers (under strict agreements)
- Legal authorities (when required by law)
- Partners (only with your explicit consent)

## 5. Data Security

We implement industry-standard security measures:
- End-to-end encryption for sensitive data
- Secure cloud storage with encryption at rest
- Regular security audits
- Access controls and authentication
- Secure data transmission (TLS 1.3)

## 6. Data Retention

- Active user data: Maintained while account is active
- Consent records: 7 years (legal requirement)
- Deleted account data: Removed within 30 days
- Emergency records: Maintained as legally required

## 7. Your Rights

You have the right to:
- Access your personal data
- Correct inaccurate data
- Delete your account and data
- Export your data (GDPR compliance)
- Withdraw consent
- Opt-out of marketing communications

## 8. Children's Privacy

Steady Yes! is not intended for users under 18. We do not knowingly collect data from minors.

## 9. International Data Transfers

Your data may be transferred to servers in different countries. We ensure appropriate safeguards are in place.

## 10. Cookies and Tracking

The mobile app does not use cookies but may use:
- Analytics services (anonymized)
- Crash reporting tools
- Performance monitoring

## 11. Third-Party Services

We integrate with:
- Emergency service providers
- Cloud storage providers
- Analytics services

Each has their own privacy policy.

## 12. Changes to This Policy

We will notify you of material changes via:
- In-app notifications
- Email notifications
- Requiring re-consent for significant changes

## 13. California Privacy Rights

California residents have additional rights under CCPA:
- Right to know what data is collected
- Right to delete personal information
- Right to opt-out of data sales
- Right to non-discrimination

## 14. EU Privacy Rights

EU residents have rights under GDPR:
- Right to access
- Right to rectification
- Right to erasure
- Right to data portability
- Right to object

## 15. Contact Us

For privacy concerns or requests:
- Email: privacy@steadyyes.com
- Data Protection Officer: dpo@steadyyes.com
- Address: [Company Address]

## 16. Legal Basis for Processing

We process your data based on:
- Your consent
- Contract performance
- Legal obligations
- Legitimate interests

By using Steady Yes!, you acknowledge that you have read and understood this Privacy Policy.
''';

  static const String _ageVerificationContent = '''
# Age Verification Required

Steady Yes! is designed for adult users only. You must be 18 years of age or older to use this application.

## Why Age Verification?

- Legal compliance with consent laws
- Protection of minors
- Age-appropriate content and features
- Responsible platform management

## Verification Process

By confirming your age, you attest that:
- You are 18 years of age or older
- You understand this is a legal declaration
- Providing false information may result in account termination

## Legal Implications

Misrepresenting your age may:
- Violate terms of service
- Result in immediate account termination
- Have legal consequences

By proceeding, you confirm you meet the age requirements.
''';

  static const String _marketingContent = '''
# Marketing Communications Consent

## What You're Agreeing To

By opting in to marketing communications, you agree to receive:

### Email Communications
- Product updates and new features
- Safety tips and best practices
- Educational content about consent
- Community newsletters

### Push Notifications
- Feature announcements
- Safety reminders
- Event invitations

## Your Control

You can:
- Unsubscribe at any time
- Choose specific types of communications
- Update your preferences in settings
- Request removal from all lists

## Our Commitment

We promise to:
- Never sell your contact information
- Send relevant content only
- Respect your communication preferences
- Provide easy unsubscribe options

This consent is optional and does not affect your use of Steady Yes! core features.
''';

  static const String _dataSharingContent = '''
# Partner Data Sharing Agreement

## Overview

This agreement allows Steady Yes! to share anonymized, aggregated data with trusted partners for improving consent education and safety.

## What Data May Be Shared

### Anonymized Data Only:
- Aggregated usage statistics
- Consent pattern trends
- Safety feature effectiveness
- Demographic distributions (age groups, regions)

### Never Shared:
- Personal identifying information
- Individual consent records
- Location data
- Contact information

## Our Partners

We only work with:
- Academic research institutions
- Non-profit safety organizations
- Healthcare research groups
- Verified consent education platforms

## How Data Is Used

Partner uses are limited to:
- Consent education research
- Safety improvement studies
- Public health initiatives
- Anonymous statistical analysis

## Your Rights

You can:
- Opt-out at any time
- Request information about our partners
- Ask about specific data shared
- Withdraw this consent without affecting app usage

## Data Protection

All shared data is:
- Fully anonymized
- Aggregated with other users
- Stripped of identifiers
- Encrypted in transit

This consent is optional and you can change your mind at any time.
''';

  static const String _researchContent = '''
# Research Participation Consent

## Contributing to Consent Education

By participating in research, you help improve understanding of consent communication and safety.

## What This Involves

### Data Collection:
- Anonymous usage patterns
- Consent interaction metrics
- Feature effectiveness data
- Optional surveys

### You Control:
- Which studies to join
- What data to share
- When to withdraw
- Survey participation

## Research Goals

Your participation helps:
- Improve consent education
- Develop better safety features
- Understand communication patterns
- Create educational resources

## Privacy Protection

- All data is anonymized
- No personal identifiers are used
- Research follows ethical guidelines
- Independent review board approved

## Benefits

- Contribute to important research
- Help improve consent culture
- Receive research updates (optional)
- Early access to new features (when available)

## Withdrawal

You can withdraw from research:
- At any time
- Without explanation
- Without affecting app access
- With data deletion option

This is completely voluntary and optional.
''';

  static const String _safetyCommitmentContent = '''
# Safety Commitment Agreement

## Enhanced Safety Features

By accepting this commitment, you gain access to additional safety features and agree to use them responsibly.

## Additional Features Include

### Advanced Emergency Options
- Priority emergency routing
- Extended wake word library
- Multiple emergency contacts
- Location history for safety

### Enhanced Monitoring
- Continuous safety check-ins
- Automated timeout alerts
- Pattern recognition for concerning behavior
- Trusted contact notifications

### Community Safety
- Safety score sharing with partners
- Verified profile badges
- Community reporting tools
- Safety resource access

## Your Responsibilities

You agree to:
- Use features for genuine safety needs
- Not abuse emergency systems
- Keep emergency contacts updated
- Report any misuse you observe

## Data Usage

These features require:
- Additional location permissions
- Background monitoring
- Contact list access
- Network state monitoring

## Important Notes

- Features require active internet connection
- Some features may impact battery life
- Emergency services are not guaranteed
- This is not a replacement for 911

By accepting, you commit to responsible use of these enhanced safety features.
''';
}