// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

class UserProfile {
  const UserProfile({
    required this.displayName,
    this.photoUrl,
    this.birthdate,
    this.affiliation,
    this.achievementIcons = const [],
  });
  final String displayName;
  final String? photoUrl;
  final DateTime? birthdate;
  final String? affiliation;
  final List<String> achievementIcons;

  int get age {
    if (birthdate == null) {
      return 0;
    }
    final today = DateTime.now();
    int age = today.year - birthdate!.year;
    if (today.month < birthdate!.month ||
        (today.month == birthdate!.month && today.day < birthdate!.day)) {
      age--;
    }
    return age;
  }
}
