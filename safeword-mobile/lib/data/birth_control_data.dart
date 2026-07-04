// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:math' as math;

/// Represents a birth control method with youthtime-based effectiveness data.
///
/// The "Youthtime" concept represents a 12-year period (ages 17-29) during which
/// most people are sexually active before considering permanent family decisions.
/// This allows for more meaningful long-term effectiveness comparisons.
class BirthControlMethodData {
  const BirthControlMethodData({
    required this.name,
    required this.annualFailureRate,
    required this.category,
    this.description,
  });

  /// Display name of the method
  final String name;

  /// Annual failure rate (typical use) as a decimal (e.g., 0.13 for 13%)
  final double annualFailureRate;

  /// Category of the method (e.g., 'LARC', 'Hormonal', 'Barrier', etc.)
  final String category;

  /// Optional description of the method
  final String? description;

  /// Number of years in the "Youthtime" period
  static const int youthtimeYears = 12;

  /// Calculates youthtime failure rate from annual failure rate.
  ///
  /// Formula: `youthtime_failure = 1 - (1 - annual_failure)^12`
  double get youthtimeFailureRate {
    if (annualFailureRate <= 0) {
      return 0;
    }
    if (annualFailureRate >= 1) {
      return 1;
    }
    return 1 - math.pow(1 - annualFailureRate, youthtimeYears).toDouble();
  }

  /// Number of pregnancies per 100,000 couples over the youthtime period.
  ///
  /// We use 100,000 (not 10,000) to align with true Five Nines reliability:
  /// - Score 5.0 = 1 per 100,000 = 99.999% (five nines)
  /// - Score 4.0 = 10 per 100,000 = 99.99% (four nines)
  /// - Score 3.0 = 100 per 100,000 = 99.9% (three nines)
  /// - Score 2.0 = 1,000 per 100,000 = 99% (two nines)
  /// - Score 1.0 = 10,000 per 100,000 = 90% (one nine)
  int get youthtimeFailuresPerHundredThousand =>
      (youthtimeFailureRate * 100000).round();

  /// Calculates the "Five Nines" score based on youthtime failures.
  ///
  /// Formula: `score = 5 - log10(pregnancies_per_100k)` when > 0
  ///
  /// This is a TRUE Five Nines reliability scale where each integer score
  /// represents one "nine" of reliability:
  /// - 5.0: ≤1 per 100k = 99.999% reliability (Five Nines)
  /// - 4.0: ≤10 per 100k = 99.99% reliability (Four Nines)
  /// - 3.0: ≤100 per 100k = 99.9% reliability (Three Nines)
  /// - 2.0: ≤1,000 per 100k = 99% reliability (Two Nines)
  /// - 1.0: ≤10,000 per 100k = 90% reliability (One Nine)
  /// - 0.0: >10,000 per 100k = <90% reliability (Zero Nines)
  double get score {
    final failures = youthtimeFailuresPerHundredThousand.toDouble();
    return BirthControlCalculator.calculateScore(failures);
  }

  /// Returns the score formatted for display (e.g., "2.9")
  String get scoreDisplay => score.toStringAsFixed(1);

  @override
  String toString() =>
      'BirthControlMethodData($name, annual: ${(annualFailureRate * 100).toStringAsFixed(1)}%, '
      'youthtime: $youthtimeFailuresPerHundredThousand/100k, score: $scoreDisplay)';
}

/// Provides calculation utilities for birth control effectiveness scoring.
class BirthControlCalculator {
  BirthControlCalculator._();

  /// Maximum displayable score (for ultra-reliable combinations)
  static const double maxScore = 6;

  /// Minimum displayable score
  static const double minScore = 0;

  /// The "Five Nines" goal score (99.999% reliability)
  static const double fiveNinesScore = 5;

  /// Baseline age for fertility normalization
  static const int baselineAge = 25;

  /// Baseline fertility rate at age 25
  static const double baselineFertilityRate = 0.85;

  /// Calculates youthtime failure rate from annual failure rate.
  ///
  /// Formula: `1 - (1 - annual_failure)^years`
  static double calculateYouthtimeFailure(
    final double annualFailure, {
    final int years = 12,
  }) {
    if (annualFailure <= 0) {
      return 0;
    }
    if (annualFailure >= 1) {
      return 1;
    }
    return 1 - math.pow(1 - annualFailure, years).toDouble();
  }

  /// Calculates the score from failures per 100,000 couples.
  ///
  /// Formula: `score = 5 - log10(failures_per_100k)`
  /// Bounded between [minScore] and [maxScore].
  ///
  /// This is a TRUE Five Nines reliability scale:
  /// - Score 5.0 = 1 per 100k = 99.999% (five nines)
  /// - Score 4.0 = 10 per 100k = 99.99% (four nines)
  /// - Score 3.0 = 100 per 100k = 99.9% (three nines)
  /// - Score 2.0 = 1,000 per 100k = 99% (two nines)
  /// - Score 1.0 = 10,000 per 100k = 90% (one nine)
  static double calculateScore(final double failuresPerHundredThousand) {
    if (failuresPerHundredThousand <= 0) {
      return maxScore;
    }
    final rawScore = 5.0 - (math.log(failuresPerHundredThousand) / math.ln10);
    return rawScore.clamp(minScore, maxScore);
  }

  /// Calculates the combined annual failure rate for multiple layered methods.
  ///
  /// When methods are used together, their annual failure rates multiply:
  /// `combined = method1_annual * method2_annual * ...`
  static double calculateCombinedAnnualFailure(
    final List<double> annualFailureRates,
  ) {
    if (annualFailureRates.isEmpty) {
      return 1;
    }
    return annualFailureRates.fold(1, (final prev, final rate) => prev * rate);
  }

  /// Calculates the combined youthtime failure rate for multiple layered methods.
  ///
  /// First combines annual rates, then converts to youthtime.
  static double calculateCombinedYouthtimeFailure(
    final List<double> annualFailureRates, {
    final int years = 12,
  }) {
    final combinedAnnual = calculateCombinedAnnualFailure(annualFailureRates);
    return calculateYouthtimeFailure(combinedAnnual, years: years);
  }

  /// Calculates the combined score for multiple layered methods.
  static double calculateCombinedScore(final List<double> annualFailureRates) {
    final youthtimeFailure = calculateCombinedYouthtimeFailure(
      annualFailureRates,
    );
    final failuresPerHundredThousand = youthtimeFailure * 100000;
    return calculateScore(failuresPerHundredThousand);
  }

  /// Adjusts a method's failure rate based on the female partner's age.
  ///
  /// Older ages have lower natural fertility, which reduces the effective
  /// pregnancy risk. This normalizes against the age 25 baseline.
  static double calculateAgeAdjustedFailure(
    final double methodFailure,
    final double ageBasedFertilityRate,
  ) {
    if (baselineFertilityRate <= 0) {
      return methodFailure;
    }
    return methodFailure * (ageBasedFertilityRate / baselineFertilityRate);
  }

  /// Formats a score for display (one decimal place).
  static String formatScore(final double score) => score.toStringAsFixed(1);

  /// Formats failures per 100k for display (as integer with commas).
  static String formatFailures(final int failures) {
    if (failures >= 100000) {
      final hundredThousands = failures ~/ 100000;
      final remainder = failures % 100000;
      final thousands = remainder ~/ 1000;
      final units = remainder % 1000;
      return '$hundredThousands${thousands.toString().padLeft(2, '0')},${units.toString().padLeft(3, '0')}';
    }
    if (failures >= 1000) {
      final thousands = failures ~/ 1000;
      final remainder = failures % 1000;
      return '$thousands,${remainder.toString().padLeft(3, '0')}';
    }
    return failures.toString();
  }
}

/// Contains all birth control method data with youthtime statistics.
class BirthControlMethods {
  BirthControlMethods._();

  // ==========================================================================
  // Long-Acting Reversible Contraception (LARC)
  // ==========================================================================

  static const hormonalImplant = BirthControlMethodData(
    name: 'Hormonal Implant',
    annualFailureRate: 0.001, // 0.1% (Nexplanon)
    category: 'LARC',
    description: 'Small rod inserted under skin, lasts 3-5 years',
  );

  static const hormonalIUD = BirthControlMethodData(
    name: 'Hormonal IUD',
    annualFailureRate: 0.008, // 0.8% (Mirena, Kyleena)
    category: 'LARC',
    description: 'Intrauterine device with hormones, lasts 3-7 years',
  );

  static const copperIUD = BirthControlMethodData(
    name: 'Copper IUD',
    annualFailureRate: 0.008, // 0.8% (Paragard)
    category: 'LARC',
    description: 'Hormone-free intrauterine device, lasts up to 10 years',
  );

  // ==========================================================================
  // Hormonal Methods (Short-Acting)
  // ==========================================================================

  static const hormonalPill = BirthControlMethodData(
    name: 'Hormonal Pill',
    annualFailureRate: 0.07, // 7% typical use
    category: 'Hormonal',
    description: 'Daily oral contraceptive pill',
  );

  static const patch = BirthControlMethodData(
    name: 'Patch',
    annualFailureRate: 0.07, // 7% typical use
    category: 'Hormonal',
    description: 'Weekly transdermal patch',
  );

  static const ring = BirthControlMethodData(
    name: 'Ring',
    annualFailureRate: 0.07, // 7% typical use
    category: 'Hormonal',
    description: 'Monthly vaginal ring (NuvaRing)',
  );

  static const shot = BirthControlMethodData(
    name: 'Shot',
    annualFailureRate: 0.04, // 4% typical use (Depo-Provera)
    category: 'Hormonal',
    description: 'Quarterly injection',
  );

  // ==========================================================================
  // Barrier Methods
  // ==========================================================================

  static const condoms = BirthControlMethodData(
    name: 'Condoms',
    annualFailureRate: 0.13, // 13% typical use
    category: 'Barrier',
    description: 'Male external condom',
  );

  static const femaleCondoms = BirthControlMethodData(
    name: 'Female Condoms',
    annualFailureRate: 0.21, // 21% typical use
    category: 'Barrier',
    description: 'Internal condom (FC2)',
  );

  static const diaphragm = BirthControlMethodData(
    name: 'Diaphragm',
    annualFailureRate: 0.17, // 17% typical use
    category: 'Barrier',
    description: 'Cervical barrier with spermicide',
  );

  static const spermicide = BirthControlMethodData(
    name: 'Spermicide',
    annualFailureRate: 0.21, // 21% typical use
    category: 'Barrier',
    description: 'Chemical contraceptive (foam, gel, film)',
  );

  // ==========================================================================
  // Natural/Behavioral Methods
  // ==========================================================================

  static const pullOutMethod = BirthControlMethodData(
    name: 'Pull Out Method',
    annualFailureRate: 0.20, // 20% typical use (withdrawal)
    category: 'Behavioral',
    description: 'Coitus interruptus / withdrawal',
  );

  static const cycleTiming = BirthControlMethodData(
    name: 'Cycle Timing (FAM)',
    annualFailureRate: 0.24, // 24% typical use
    category: 'Natural',
    description: 'Fertility awareness methods',
  );

  // ==========================================================================
  // Permanent Methods
  // ==========================================================================

  static const vasectomy = BirthControlMethodData(
    name: 'Vasectomy',
    annualFailureRate: 0.0015, // 0.15%
    category: 'Permanent',
    description: 'Male sterilization surgery',
  );

  static const tubalLigation = BirthControlMethodData(
    name: 'Tubal Ligation',
    annualFailureRate: 0.005, // 0.5%
    category: 'Permanent',
    description: 'Female sterilization surgery',
  );

  // ==========================================================================
  // Special Cases
  // ==========================================================================

  static const knownInfertility = BirthControlMethodData(
    name: 'Known Infertility',
    annualFailureRate: 0.0001, // ~0.01% (very rare reversal)
    category: 'Medical',
    description: 'Documented medical infertility',
  );

  /// All available birth control methods
  static const List<BirthControlMethodData> allMethods = [
    // LARC (most effective)
    hormonalImplant,
    hormonalIUD,
    copperIUD,
    // Permanent
    vasectomy,
    tubalLigation,
    // Hormonal short-acting
    shot,
    hormonalPill,
    patch,
    ring,
    // Barrier
    condoms,
    femaleCondoms,
    diaphragm,
    spermicide,
    // Natural/Behavioral
    pullOutMethod,
    cycleTiming,
    // Special
    knownInfertility,
  ];

  /// Methods sorted by effectiveness (lowest failure rate first)
  static List<BirthControlMethodData> get methodsByEffectiveness {
    final methods = List<BirthControlMethodData>.from(allMethods);
    methods.sort(
      (final a, final b) => a.annualFailureRate.compareTo(b.annualFailureRate),
    );
    return methods;
  }

  /// Methods grouped by category
  static Map<String, List<BirthControlMethodData>> get methodsByCategory {
    final grouped = <String, List<BirthControlMethodData>>{};
    for (final method in allMethods) {
      grouped.putIfAbsent(method.category, () => []).add(method);
    }
    return grouped;
  }
}

/// Age-based pregnancy probability data.
///
/// Represents the annual probability of pregnancy for women of different ages
/// when no contraception is used. Based on clinical fertility data.
class AgeBasedFertility {
  AgeBasedFertility._();

  /// Map of age to annual pregnancy probability (no contraception)
  static const Map<int, double> rates = {
    18: 0.90,
    19: 0.89,
    20: 0.89,
    21: 0.88,
    22: 0.88,
    23: 0.87,
    24: 0.86,
    25: 0.85,
    26: 0.84,
    27: 0.83,
    28: 0.81,
    29: 0.78,
    30: 0.75,
    31: 0.72,
    32: 0.68,
    33: 0.63,
    34: 0.58,
    35: 0.52,
    36: 0.46,
    37: 0.40,
    38: 0.33,
    39: 0.26,
    40: 0.20,
    41: 0.14,
    42: 0.10,
    43: 0.07,
    44: 0.04,
    45: 0.02,
    46: 0.015,
    47: 0.01,
    48: 0.008,
    49: 0.006,
    50: 0.004,
    51: 0.003,
    52: 0.002,
    53: 0.0015,
    54: 0.001,
    55: 0.0008,
    56: 0.0006,
    57: 0.0004,
    58: 0.0002,
    59: 0.0001,
    60: 0.0,
  };

  /// Minimum supported age
  static const int minAge = 18;

  /// Maximum supported age
  static const int maxAge = 60;

  /// Gets the pregnancy rate for a given age.
  ///
  /// Returns 0.0 for ages outside the supported range.
  static double getRate(final int age) {
    if (age < minAge) {
      return rates[minAge] ?? 0.90;
    }
    if (age > maxAge) {
      return 0;
    }
    return rates[age] ?? 0.0;
  }

  /// Checks if the given age represents natural menopause (zero fertility)
  static bool isPostMenopausal(final int age) => age >= 60;
}

/// Combinations of birth control methods that are medically discouraged.
class DiscouragedCombinations {
  DiscouragedCombinations._();

  /// Sets of method names that should not be used together
  static const List<Set<String>> combinations = [
    {'Hormonal Implant', 'Hormonal IUD'},
    {'Hormonal Implant', 'Hormonal Pill'},
    {'Hormonal IUD', 'Hormonal Pill'},
    {'Copper IUD', 'Hormonal IUD'},
  ];

  /// Checks if the selected methods include any discouraged combinations.
  ///
  /// Returns a list of warning strings for any found discouraged combinations.
  static List<String> getWarnings(final Set<String> selectedMethodNames) {
    final warnings = <String>[];
    for (final combo in combinations) {
      if (combo.every(selectedMethodNames.contains)) {
        warnings.add(combo.join(' and '));
      }
    }
    return warnings;
  }
}
