// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

/// Enum representing different types of consents
enum ConsentTypeId {
  termsAndConditions('terms_and_conditions'),
  privacyPolicy('privacy_policy'),
  ageVerification('age_verification'),
  marketingCommunications('marketing_communications'),
  dataSharing('data_sharing'),
  researchParticipation('research_participation'),
  safetyCommitment('safety_commitment');

  const ConsentTypeId(this.value);
  
  final String value;

  static ConsentTypeId fromString(final String value) =>
      ConsentTypeId.values.firstWhere(
        (final type) => type.value == value,
        orElse: () => throw ArgumentError('Unknown consent type: $value'),
      );
}

/// Categories for grouping consent types
enum ConsentCategory {
  legal('LEGAL'),
  privacy('PRIVACY'),
  safety('SAFETY'),
  marketing('MARKETING'),
  research('RESEARCH');

  const ConsentCategory(this.value);
  
  final String value;

  static ConsentCategory fromString(final String value) =>
      ConsentCategory.values.firstWhere(
        (final cat) => cat.value == value,
        orElse: () => throw ArgumentError('Unknown category: $value'),
      );
}

/// Model representing a consent type
class ConsentType {
  const ConsentType({
    required this.id,
    required this.name,
    required this.description,
    required this.isMandatory,
    required this.category,
  });

  factory ConsentType.fromString(final String value) {
    final id = ConsentTypeId.fromString(value);
    return ConsentType.fromId(id);
  }

  factory ConsentType.fromId(final ConsentTypeId id) {
    switch (id) {
      case ConsentTypeId.termsAndConditions:
        return const ConsentType(
          id: ConsentTypeId.termsAndConditions,
          name: 'Terms & Conditions',
          description: 'Core service agreement for using Steady Yes',
          isMandatory: true,
          category: ConsentCategory.legal,
        );
      case ConsentTypeId.privacyPolicy:
        return const ConsentType(
          id: ConsentTypeId.privacyPolicy,
          name: 'Privacy Policy',
          description: 'How we collect, use, and protect your data',
          isMandatory: true,
          category: ConsentCategory.privacy,
        );
      case ConsentTypeId.ageVerification:
        return const ConsentType(
          id: ConsentTypeId.ageVerification,
          name: 'Age Verification',
          description: 'Confirmation that you are 18 years or older',
          isMandatory: true,
          category: ConsentCategory.legal,
        );
      case ConsentTypeId.marketingCommunications:
        return const ConsentType(
          id: ConsentTypeId.marketingCommunications,
          name: 'Marketing Communications',
          description: 'Receive updates and promotional content',
          isMandatory: false,
          category: ConsentCategory.marketing,
        );
      case ConsentTypeId.dataSharing:
        return const ConsentType(
          id: ConsentTypeId.dataSharing,
          name: 'Partner Data Sharing',
          description: 'Share anonymized data with trusted partners',
          isMandatory: false,
          category: ConsentCategory.privacy,
        );
      case ConsentTypeId.researchParticipation:
        return const ConsentType(
          id: ConsentTypeId.researchParticipation,
          name: 'Research Participation',
          description: 'Contribute to consent education research',
          isMandatory: false,
          category: ConsentCategory.research,
        );
      case ConsentTypeId.safetyCommitment:
        return const ConsentType(
          id: ConsentTypeId.safetyCommitment,
          name: 'Safety Commitment',
          description: 'Additional safety features and protocols',
          isMandatory: false,
          category: ConsentCategory.safety,
        );
    }
  }
  final ConsentTypeId id;
  final String name;
  final String description;
  final bool isMandatory;
  final ConsentCategory category;

  static List<ConsentType> get all =>
      ConsentTypeId.values.map(ConsentType.fromId).toList();

  static List<ConsentType> get mandatory =>
      all.where((final type) => type.isMandatory).toList();

  static List<ConsentType> get optional =>
      all.where((final type) => !type.isMandatory).toList();
}
