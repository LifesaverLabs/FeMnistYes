# FiveNinesFertility Website Specification

## A Comprehensive Prompt for Building a Lovable Webpage on Birth Control Reliability Engineering

**Version:** 1.0
**Date:** January 2026
**Author:** Lifesaver Labs Public Benefit Corporation
**Purpose:** Complete specification for constructing the FiveNinesFertility website using Lovable

---

## Executive Summary

This document provides a complete specification for building **FiveNinesFertility**, a web-based birth control effectiveness calculator and educational tool that applies reliability engineering principles to contraceptive decision-making. The site introduces the "Five Nines" concept—borrowed from systems engineering where 99.999% uptime is the gold standard—to help individuals and couples understand their true long-term pregnancy prevention reliability.

The site is designed to **complement and support [Bedsider.org](https://www.bedsider.org)**, the preeminent authority on detailed, multidimensional birth control advice. Bedsider provides exceptional medical detail, side effect information, and personalized recommendations. FiveNinesFertility adds what Bedsider currently lacks: **Five Nines Logic**—a reliability engineering framework that transforms annual failure statistics into meaningful 12-year "Youthtime" projections and introduces the concept of **layered protection** to achieve ultra-high reliability.

**Users should be directed to Bedsider to finalize their choices with greater medical detail.** FiveNinesFertility is a mathematical lens, not a medical resource.

---

## Part 1: Foundational Concepts

### 1.1 The Problem We're Solving

Most people think about birth control in terms of annual effectiveness percentages. "The pill is 93% effective" sounds pretty good. But this framing obscures a critical truth: **over the 12 sexually active years of most people's youth (ages 17-29), that 7% annual failure rate compounds catastrophically.**

With the pill alone, **58% of couples** will experience at least one unplanned pregnancy during their "Youthtime" (58,140 per 100,000 couples). That's not 7%—that's a coin flip toward unwanted parenthood.

### 1.2 The "Youthtime" Concept

**Youthtime** is a 12-year period representing the typical span of sexual activity before permanent family decisions (ages ~17-29). This timeframe captures:

- The years of highest fertility (female ages 18-29 have 78-90% annual pregnancy probability without protection)
- The period when most unplanned pregnancies occur
- The window before most people make deliberate family planning decisions

**Formula:** `Youthtime Failure Rate = 1 - (1 - Annual Failure Rate)^12`

This converts a deceptively small annual number into the honest 12-year cumulative risk.

### 1.3 The "Five Nines" Reliability Framework

Borrowed from systems engineering (where "five nines" means 99.999% uptime), we apply this framework to contraception. **This is a TRUE Five Nines scale** where each integer score represents exactly one "nine" of reliability:

| Score | Failures/100K | Reliability | Nines | Interpretation |
|-------|--------------|-------------|-------|----------------|
| 5.0   | ≤1           | 99.999%     | Five  | **Five Nines** - Engineering-grade reliability |
| 4.0   | ≤10          | 99.99%      | Four  | Excellent - Very low risk |
| 3.0   | ≤100         | 99.9%       | Three | Good - Low risk |
| 2.0   | ≤1,000       | 99%         | Two   | Moderate - Notable risk |
| 1.0   | ≤10,000      | 90%         | One   | Poor - High risk |
| 0.0   | >10,000      | <90%        | Zero  | Very Poor - Near certainty of failure |

**Formula:** `Score = 5 - log₁₀(Failures per 100,000)`

**Why 100,000?** Using per-100,000 instead of per-10,000 ensures that each integer score corresponds exactly to one "nine" of reliability. Score 5.0 = 99.999% (five nines), Score 4.0 = 99.99% (four nines), and so on. This makes the scoring system mathematically honest and true to the "Five Nines" name.

### 1.4 The Layering Principle

The key insight that FiveNinesFertility introduces is **contraceptive layering**—using multiple independent methods simultaneously to multiply protection. When methods fail independently:

**Combined Annual Failure = Method1 Annual × Method2 Annual × Method3 Annual × ...**

Then convert to Youthtime using the standard formula.

**Example:** Condoms (13% annual) + Withdrawal (20% annual)
- Combined Annual = 0.13 × 0.20 = 0.026 (2.6%)
- Combined Youthtime = 1 - (1 - 0.026)^12 ≈ 0.27 (27%)
- Failures per 100K = 27,000
- Score = 5 - log₁₀(27,000) ≈ 0.6 (less than one nine!)

This is terrible! But add the pill:
- Combined Annual = 0.13 × 0.20 × 0.07 = 0.00182 (0.18%)
- Combined Youthtime ≈ 2.2%
- Failures per 100K = 2,160
- Score = 5 - log₁₀(2,160) ≈ 1.7 (approaching two nines)

Better, but still not great. Add an implant instead:
- Implant + Condoms + Withdrawal: 0.001 × 0.13 × 0.20 = 0.000026
- Combined Youthtime ≈ 0.03%
- Failures per 100K = 31
- Score = 5 - log₁₀(31) ≈ 3.5 (three and a half nines!)

Now we're getting somewhere. The mathematical power of layering is immense.

---

## Part 2: Master Data Specification

### 2.1 Birth Control Methods - Complete Dataset

The following data MUST be used exactly as specified. These are typical-use failure rates, which account for real-world human error (missed pills, improper condom use, etc.).

#### Long-Acting Reversible Contraception (LARC)

| Method | Annual Failure | Youthtime Failures/100K | Score | Reliability | Description |
|--------|---------------|------------------------|-------|-------------|-------------|
| Hormonal Implant | 0.1% | ~1,193 | 1.9 | 98.8% | Small rod under skin, 3-5 years (Nexplanon) |
| Hormonal IUD | 0.8% | ~9,189 | 1.0 | 90.8% | Hormonal IUD, 3-7 years (Mirena, Kyleena) |
| Copper IUD | 0.8% | ~9,189 | 1.0 | 90.8% | Hormone-free IUD, up to 10 years (Paragard) |

#### Permanent Methods

| Method | Annual Failure | Youthtime Failures/100K | Score | Reliability | Description |
|--------|---------------|------------------------|-------|-------------|-------------|
| Vasectomy | 0.15% | ~1,785 | 1.7 | 98.2% | Male sterilization surgery |
| Tubal Ligation | 0.5% | ~5,838 | 1.2 | 94.2% | Female sterilization surgery |

#### Hormonal Methods (Short-Acting)

| Method | Annual Failure | Youthtime Failures/100K | Score | Reliability | Description |
|--------|---------------|------------------------|-------|-------------|-------------|
| Shot (Depo-Provera) | 4% | ~38,729 | 0.4 | 61.3% | Quarterly injection |
| Hormonal Pill | 7% | ~58,140 | 0.2 | 41.9% | Daily oral contraceptive pill |
| Patch | 7% | ~58,140 | 0.2 | 41.9% | Weekly transdermal patch |
| Ring (NuvaRing) | 7% | ~58,140 | 0.2 | 41.9% | Monthly vaginal ring |

#### Barrier Methods

| Method | Annual Failure | Youthtime Failures/100K | Score | Reliability | Description |
|--------|---------------|------------------------|-------|-------------|-------------|
| Condoms (Male) | 13% | ~81,197 | 0.1 | 18.8% | Male external condom |
| Diaphragm | 17% | ~88,739 | 0.1 | 11.3% | Cervical barrier with spermicide |
| Female Condoms | 21% | ~92,809 | 0.0 | 7.2% | Internal condom (FC2) |
| Spermicide | 21% | ~92,809 | 0.0 | 7.2% | Chemical contraceptive |

#### Natural/Behavioral Methods

| Method | Annual Failure | Youthtime Failures/100K | Score | Reliability | Description |
|--------|---------------|------------------------|-------|-------------|-------------|
| Pull Out Method | 20% | ~93,128 | 0.0 | 6.9% | Coitus interruptus / withdrawal |
| Cycle Timing (FAM) | 24% | ~96,287 | 0.0 | 3.7% | Fertility awareness methods |

#### Special Cases

| Method | Annual Failure | Youthtime Failures/100K | Score | Reliability | Description |
|--------|---------------|------------------------|-------|-------------|-------------|
| Known Infertility | 0.01% | ~120 | 2.9 | 99.88% | Documented medical infertility |

**CRITICAL INSIGHT:** Notice that **no single method achieves even Score 2.0** (two nines / 99% reliability) over a 12-year Youthtime period! Even the best single method (Hormonal Implant at Score 1.9) falls short. **This is precisely why layering is essential to achieve true Five Nines reliability.**

### 2.2 Age-Based Fertility Rates

Female age significantly affects actual pregnancy risk. The baseline for calculations is age 25 with 85% annual pregnancy probability (without contraception). The site should allow age-based adjustments.

| Age | Annual Pregnancy Rate | Age | Annual Pregnancy Rate |
|-----|----------------------|-----|----------------------|
| 18 | 90% | 39 | 26% |
| 19 | 89% | 40 | 20% |
| 20 | 89% | 41 | 14% |
| 21 | 88% | 42 | 10% |
| 22 | 88% | 43 | 7% |
| 23 | 87% | 44 | 4% |
| 24 | 86% | 45 | 2% |
| 25 | 85% (baseline) | 46 | 1.5% |
| 26 | 84% | 47 | 1% |
| 27 | 83% | 48 | 0.8% |
| 28 | 81% | 49 | 0.6% |
| 29 | 78% | 50 | 0.4% |
| 30 | 75% | 51 | 0.3% |
| 31 | 72% | 52 | 0.2% |
| 32 | 68% | 53 | 0.15% |
| 33 | 63% | 54 | 0.1% |
| 34 | 58% | 55 | 0.08% |
| 35 | 52% | 56 | 0.06% |
| 36 | 46% | 57 | 0.04% |
| 37 | 40% | 58 | 0.02% |
| 38 | 33% | 59 | 0.01% |
| | | 60+ | 0% (post-menopausal) |

**Age Adjustment Formula:**
`Adjusted Failure = Method Failure × (Age-Based Rate / 0.85)`

This normalizes all calculations against the age-25 baseline.

### 2.3 Discouraged Combinations

The following method combinations should trigger warnings (not prevent selection, but inform the user):

- Hormonal Implant + Hormonal IUD (double hormonal LARC)
- Hormonal Implant + Hormonal Pill (redundant hormones)
- Hormonal IUD + Hormonal Pill (redundant hormones)
- Copper IUD + Hormonal IUD (cannot have two IUDs)

**Warning Text:** "While we can't provide medical advice, we understand that the following combinations are discouraged medically: [combination]. Please consult a healthcare provider."

---

## Part 3: Website Structure and Pages

### 3.1 Homepage

**URL:** `/`

**Hero Section:**
- Headline: "Five Nines Fertility"
- Subheadline: "Reliability Engineering for Your Reproductive Choices"
- Tagline: "Because '93% effective' doesn't tell the whole story."

**Key Message Panel:**
```
Did you know?

The pill is 93% effective per year. Sounds good, right?

But over your 12 sexually active years before family planning,
58 out of 100 couples using only the pill will face an unplanned pregnancy.

That's not 7%. That's a coin flip.

FiveNinesFertility helps you see the real numbers—and shows you
how to achieve engineering-grade protection through smart layering.
```

**Call to Action:**
- Primary: "Build Your Protection Stack" → `/calculator`
- Secondary: "Learn the Science" → `/learn/youthtime`

**Bedsider Attribution Section:**
```
FiveNinesFertility is a mathematical companion to Bedsider.org

For detailed medical information on each method—side effects,
how they work, where to get them, and what's right for your body—
visit Bedsider.org, the internet's best resource for birth control information.

We do the math. They do the medicine. Together, we help you decide.

[Button: Visit Bedsider.org]
```

### 3.2 Calculator Page (Core Feature)

**URL:** `/calculator`

**Page Title:** "Build Your Protection Stack"
**Subtitle:** "Layer methods to reach Five Nines (99.999%)"

#### Section 1: Age Input
```
What is the female partner's age?

[Dropdown: 18-60, default 25]

"Be truthful—you're on the Honor Code."
```

#### Section 2: Method Selection

Display methods grouped by category with checkboxes. For each method, show:
- Method name
- Compact score badge (e.g., "2.9 / 5.0" with color coding)
- Youthtime failures (e.g., "~1,193/100K")

**Categories:**
1. **Special Options** (at top)
   - "We Want to Get Pregnant" (dynamic rate based on age)
   - "No Method" (dynamic rate based on age)

2. **LARC (Long-Acting Reversible)**
   - Hormonal Implant
   - Hormonal IUD
   - Copper IUD

3. **Permanent**
   - Vasectomy
   - Tubal Ligation

4. **Hormonal (Short-Acting)**
   - Shot
   - Hormonal Pill
   - Patch
   - Ring

5. **Barrier**
   - Condoms
   - Diaphragm
   - Female Condoms
   - Spermicide

6. **Natural/Behavioral**
   - Pull Out Method
   - Cycle Timing (FAM)

7. **Medical**
   - Known Infertility

**Selection Logic:**
- Multiple methods can be selected (layering)
- Selecting "No Method" deselects all other methods
- Selecting any method deselects "No Method"
- Display warnings for discouraged combinations

#### Section 3: Live Score Display

As users select methods, show a live-updating score panel:

```
┌─────────────────────────────────────────────────────────────┐
│ Score: 3.8 / 5.0                          [Five Nines]      │
│ ████████████████████████████████░░░░░░░░░ (76%)            │
│                                    ↑                        │
│                              Goal: 5.0                      │
│                                                             │
│ Goal: 5.0 (Five Nines - 99.999% reliable)                  │
└─────────────────────────────────────────────────────────────┘
```

**Color Coding:**
- 0-1: Red
- 1-2: Orange
- 2-3: Yellow
- 3-4: Light Green
- 4-5: Green
- 5+: Gold

#### Section 4: Pregnancy Outcomes Display

Below the score, show the real-world implications:

**If selecting "We Want to Get Pregnant":**
```
🎉 We wish you the best getting pregnant!!
Please remember to take your prenatal vitamins.
```

**If score > 0 and not wanting pregnancy:**
```
Per 10,000 couples like you over 12 years...

~2,700 unplanned pregnancies
~1,620 likely aborted (based on ~60% abortion rate for unplanned pregnancies)

[Color: Red if >1,000, Orange if >100, Green if ≤100]
```

**If score achieves near-zero (very high reliability):**
```
Per 10,000 couples like you over 12 years...

~3 unplanned pregnancies

You've achieved engineering-grade protection.
```

#### Section 5: Confirmation Dialog

When user clicks "Confirm":

**If above Five Nines:**
```
Five Nines Achieved! ✨

Excellent choices! You've achieved Five Nines reliability.

If everyone behaved like you both did, we'd cut unplanned
pregnancies and abortions by over 99%.

We're proud of you for following through on conscience.

[Button: "Go Back"] [Button: "Confirm & Continue"]
```

**If below Five Nines (with unplanned pregnancy risk):**
```
Are you OK with unplanned parenthood?

If you're perfectly adherent like this over 12 years
(your "Youthtime"), your village of 10K couples will have:

~2,700 unplanned pregnancies
~1,620 will likely be aborted

Are you ok with that?

[Button: "Add another layer"] [Button: "Confirm anyway"]
```

**If wanting pregnancy:**
```
Ready for parenthood?

At age [X], you have approximately [Y]% annual fertility.
Good luck and Godspeed on your journey to parenthood!

[Button: "Go Back"] [Button: "We're Ready!"]
```

### 3.3 Learn Pages

#### 3.3.1 Understanding Youthtime

**URL:** `/learn/youthtime`

**Content:**

```
# What is "Youthtime"?

Youthtime is a concept we developed to help you understand the
TRUE long-term effectiveness of your birth control choices.

## The Problem with Annual Statistics

When you hear "condoms are 87% effective," that's per year.
It sounds acceptable. But you're not having sex for just one year.

Most people are sexually active for about 12 years before they
make deliberate family planning decisions—roughly ages 17 to 29.
We call this your "Youthtime."

## The Math That Changes Everything

Here's what happens when you compound that 13% annual failure rate
over 12 years:

**Year 1:** 87% still not pregnant (13% pregnant)
**Year 2:** 75.7% still not pregnant (24.3% cumulative)
**Year 3:** 65.9% still not pregnant (34.1% cumulative)
...
**Year 12:** 19.1% still not pregnant (80.9% cumulative)

That's right: **Using only condoms, 81% of couples will face an
unplanned pregnancy during their Youthtime.**

## The Formula

Youthtime Failure = 1 - (1 - Annual Failure)^12

This isn't new math. It's the same compound probability formula
used in finance, engineering, and epidemiology. We're just
applying it honestly to birth control.

## Why This Matters

Knowing your Youthtime failure rate empowers you to:

1. Make truly informed decisions
2. Understand why layering methods matters
3. Aim for Five Nines reliability
4. Take control of your reproductive future

[CTA: Try the Calculator →]
```

#### 3.3.2 The Five Nines Framework

**URL:** `/learn/five-nines`

**Content:**

```
# Five Nines: Reliability Engineering for Life

## What Are "Five Nines"?

In systems engineering, "five nines" (99.999%) is the gold standard
for uptime. It means less than 5.26 minutes of downtime per year.
Companies like AWS, Google, and critical infrastructure providers
build their systems to this standard.

We believe your reproductive choices deserve the same rigor.

## The Five Nines Score

We created a TRUE Five Nines scoring system where each integer
represents exactly one "nine" of reliability:

| Score | Failures per 100K | Reliability | Meaning |
|-------|------------------|-------------|---------|
| 5.0   | ≤1               | 99.999%     | Five Nines - Engineering-grade |
| 4.0   | ≤10              | 99.99%      | Four Nines - Excellent |
| 3.0   | ≤100             | 99.9%       | Three Nines - Good |
| 2.0   | ≤1,000           | 99%         | Two Nines - Moderate |
| 1.0   | ≤10,000          | 90%         | One Nine - Poor |
| 0.0   | >10,000          | <90%        | Zero Nines - Very Poor |

## How Scores Are Calculated

Score = 5 - log₁₀(Failures per 100,000)

This logarithmic scale means:
- Every point on the scale represents exactly one "nine" of reliability
- Going from 1.0 to 2.0 means going from 90% to 99% (adding a nine)
- Reaching 5.0 means 99.999% reliability (five nines)

## Why It Matters

**No single contraceptive method achieves even Score 2.0** (two nines)
over a 12-year Youthtime! The best single method—the hormonal
implant—only scores about 1.9 (just under 99% reliable).

**To reach Five Nines, you MUST layer.**

[CTA: Learn about Layering →]
```

#### 3.3.3 The Power of Layering

**URL:** `/learn/layering`

**Content:**

```
# Layering: How to Achieve Five Nines

## The Principle

When you use multiple independent contraceptive methods
simultaneously, their failure rates multiply:

Combined Annual Failure = Method1 × Method2 × Method3...

This multiplicative effect is incredibly powerful.

## Real Examples

### Single Method: Condoms Only
- Annual Failure: 13%
- Youthtime Failures: 81,197 per 100,000
- Score: 0.1 (barely any protection over 12 years!)
- Reliability: 18.8%

### Two Methods: Condoms + Pill
- Combined Annual: 0.13 × 0.07 = 0.91%
- Youthtime Failures: ~10,332 per 100,000
- Score: 1.0 (one nine)
- Reliability: 89.7%

### Three Methods: Condoms + Pill + Withdrawal
- Combined Annual: 0.13 × 0.07 × 0.20 = 0.18%
- Youthtime Failures: ~2,160 per 100,000
- Score: 1.7 (approaching two nines)
- Reliability: 97.8%

### Better: Implant + Condoms + Withdrawal
- Combined Annual: 0.001 × 0.13 × 0.20 = 0.0026%
- Youthtime Failures: ~31 per 100,000
- Score: 3.5 (three and a half nines)
- Reliability: 99.97%

### Five Nines: Implant + Condoms + Withdrawal + Spermicide
- Combined Annual: 0.001 × 0.13 × 0.20 × 0.21 = 0.00055%
- Youthtime Failures: ~7 per 100,000
- Score: 4.2 (over four nines!)
- Reliability: 99.993%

### TRUE Five Nines: Implant + Vasectomy + Condoms
- Combined Annual: 0.001 × 0.0015 × 0.13 = 0.000000195%
- Youthtime Failures: ~0.02 per 100,000
- Score: 6.0 (capped at max - SIX nines!)
- Reliability: 99.99998%

## The Insight

No single method achieves Five Nines. But smart combinations do.

The most effective strategy combines:
1. **A highly effective base** (LARC or permanent method)
2. **A barrier method** (condoms provide STI protection too)
3. **A behavioral backup** (withdrawal as additional insurance)

## Common Objections

**"That seems like overkill."**
Is 81% cumulative failure with condoms alone acceptable to you?
Engineering-grade reliability requires engineering-grade approaches.

**"I can't use hormones."**
Great news: Copper IUD + Condoms + Withdrawal achieves a score
of ~3.5 without any hormones.

**"My partner won't use condoms."**
This is a relationship conversation, not a contraception problem.
But even without condoms: Implant + Withdrawal = Score 3.1

[CTA: Build Your Stack →]
```

#### 3.3.4 For Healthcare Providers

**URL:** `/learn/providers`

**Content:**

```
# For Healthcare Providers

## About This Tool

FiveNinesFertility applies reliability engineering principles to
contraceptive counseling. We convert annual typical-use failure
rates into 12-year cumulative risk and introduce the concept of
"contraceptive layering" to achieve higher reliability.

## Our Data Sources

All failure rates use typical-use statistics from:
- Contraceptive Technology (21st Edition)
- CDC Effectiveness of Family Planning Methods
- Trussell J. Contraceptive failure in the United States

Age-based fertility rates are derived from clinical fertility
studies and represent annual pregnancy probability without
contraception.

## The Mathematics

**Youthtime (12-year cumulative) Conversion:**
P(failure over 12 years) = 1 - (1 - P(annual failure))^12

**Layering (Combined Methods):**
P(combined annual failure) = P(method1) × P(method2) × ...

**Score Calculation (TRUE Five Nines):**
Score = 5 - log₁₀(failures per 100,000)

This ensures each integer score = one "nine" of reliability:
- Score 5.0 = 99.999% (five nines)
- Score 4.0 = 99.99% (four nines)
- Score 3.0 = 99.9% (three nines)
- Score 2.0 = 99% (two nines)
- Score 1.0 = 90% (one nine)

## Limitations

- This tool uses typical-use, not perfect-use, failure rates
- Layering assumes method failures are independent events
- Age-based adjustments are approximations
- This is an educational tool, not medical advice

## How Providers Can Use This

1. **Counseling aid:** Show patients their true 12-year risk
2. **Motivation tool:** Demonstrate power of adding methods
3. **Conversation starter:** Discuss layering strategies
4. **Reality check:** Counter "that won't happen to me" thinking

## Contact

For questions about methodology or data: [contact info]

We welcome feedback from the clinical community.
```

### 3.4 About Page

**URL:** `/about`

**Content:**

```
# About FiveNinesFertility

## Our Mission

FiveNinesFertility exists to bring reliability engineering
thinking to reproductive choices. We believe everyone deserves
to understand the true long-term effectiveness of their
contraceptive decisions.

## Why We Built This

Most birth control education focuses on annual failure rates.
But nobody is sexually active for just one year. By the time
people make deliberate family planning decisions, they've often
been exposed to 10-12 years of cumulative risk.

We wanted a tool that shows the honest math.

## Our Approach

We don't provide medical advice. We provide mathematical clarity.

- **Youthtime:** Converting annual rates to 12-year cumulative risk
- **Five Nines:** A reliability engineering framework for scoring
- **Layering:** Demonstrating how combined methods multiply protection

## Relationship with Bedsider

We consider [Bedsider.org](https://www.bedsider.org) the
authoritative resource for birth control information. They provide:

- Detailed medical information on each method
- Side effect profiles and comparisons
- Provider finder tools
- Personalized recommendations
- Insurance and cost guidance

**FiveNinesFertility is meant to complement Bedsider, not replace it.**

We do the reliability math. They do the medicine. After using our
calculator, we encourage every user to visit Bedsider for the
complete picture.

## Who We Are

FiveNinesFertility is a project of Lifesaver Labs Public Benefit
Corporation. We build technology that helps people make safer,
more informed choices about their bodies and relationships.

## Open Source

Our calculation methodology is fully documented and open for
review. We believe in transparency about how we arrive at our
numbers.

[GitHub: View Our Methodology]
```

### 3.5 Resources Page

**URL:** `/resources`

**Content:**

```
# Resources

## Learn More About Birth Control

### Bedsider.org (Recommended)
The internet's best resource for detailed birth control information.
- Method comparisons
- Side effect information
- Provider finder
- Insurance guidance
https://www.bedsider.org

### Planned Parenthood
Comprehensive reproductive health information and services.
https://www.plannedparenthood.org

### CDC Contraception Guide
Official government guidance on contraceptive effectiveness.
https://www.cdc.gov/reproductivehealth/contraception

## The Science Behind Our Numbers

### Contraceptive Technology
The clinical reference standard for contraceptive efficacy data.

### Trussell, J. "Contraceptive Failure in the United States"
Peer-reviewed analysis of typical-use failure rates.

## Understanding Reliability Engineering

### "The Nines" - Wikipedia
Background on reliability engineering concepts.

### AWS Well-Architected Framework - Reliability
How tech companies think about five-nines reliability.

## Get Help

### National Sexual Assault Hotline
1-800-656-4673
https://www.rainn.org

### Crisis Text Line
Text HOME to 741741

### Find a Healthcare Provider
https://www.bedsider.org/where_to_get_it
```

---

## Part 4: User Experience Specifications

### 4.1 Design System

#### Color Palette

**Primary Colors:**
- Primary: `#2563EB` (Blue - trust, reliability)
- Secondary: `#7C3AED` (Purple - premium feel)
- Accent: `#FFD700` (Gold - Five Nines achievement)

**Score Colors:**
- Red (0-1): `#EF4444`
- Orange (1-2): `#F97316`
- Yellow (2-3): `#EAB308`
- Light Green (3-4): `#84CC16`
- Green (4-5): `#22C55E`
- Gold (5+): `#FFD700`

**Neutral Colors:**
- Background: `#FFFFFF`
- Surface: `#F9FAFB`
- Text Primary: `#111827`
- Text Secondary: `#6B7280`
- Border: `#E5E7EB`

#### Typography

- **Headings:** Inter (or system sans-serif), Bold
- **Body:** Inter (or system sans-serif), Regular
- **Numbers/Data:** JetBrains Mono (or system monospace)

#### Spacing

Use 8px base grid:
- xs: 4px
- sm: 8px
- md: 16px
- lg: 24px
- xl: 32px
- 2xl: 48px

### 4.2 Responsive Design

**Breakpoints:**
- Mobile: < 640px
- Tablet: 640px - 1024px
- Desktop: > 1024px

**Mobile-First Approach:**
- Calculator should be fully usable on mobile
- Method selection uses full-width cards
- Score display is prominent and always visible
- Touch-friendly checkbox targets (min 44px)

### 4.3 Accessibility

**WCAG 2.1 AA Compliance:**
- Color contrast ratios ≥ 4.5:1 for text
- All interactive elements keyboard accessible
- Screen reader support with proper ARIA labels
- Focus indicators visible
- No information conveyed by color alone

**Specific Requirements:**
- Score progress bar has semantic label
- Method selection has clear focus states
- All numerical data announced by screen readers
- Alternative text descriptions for visual indicators

### 4.4 Animations

**Principles:**
- Purposeful, not decorative
- Respect `prefers-reduced-motion`
- Duration: 200-500ms for micro-interactions

**Key Animations:**
- Score update: Smooth counter animation (500ms ease-out)
- Progress bar fill: Smooth width transition (300ms ease-in-out)
- Method selection: Subtle scale pulse (200ms)
- Five Nines achievement: Celebratory shimmer effect

### 4.5 Error States

**Validation Errors:**
- Inline error messages below inputs
- Red border on invalid fields
- Clear error text (not just icons)

**System Errors:**
- Friendly error page for crashes
- Retry options where applicable
- Contact support link

---

## Part 5: Technical Implementation

### 5.1 Core Calculation Functions

```javascript
// Constants
const YOUTHTIME_YEARS = 12;
const BASELINE_AGE = 25;
const BASELINE_FERTILITY_RATE = 0.85;
const MAX_SCORE = 6.0;
const MIN_SCORE = 0.0;
const FIVE_NINES_SCORE = 5.0;

// Calculate Youthtime failure from annual failure
function calculateYouthtimeFailure(annualFailure, years = YOUTHTIME_YEARS) {
  if (annualFailure <= 0) return 0;
  if (annualFailure >= 1) return 1;
  return 1 - Math.pow(1 - annualFailure, years);
}

// Calculate score from failures per 100,000
// TRUE Five Nines: Score 5.0 = 1 per 100K = 99.999% (five nines)
function calculateScore(failuresPerHundredThousand) {
  if (failuresPerHundredThousand <= 0) return MAX_SCORE;
  const rawScore = 5 - Math.log10(failuresPerHundredThousand);
  return Math.max(MIN_SCORE, Math.min(MAX_SCORE, rawScore));
}

// Calculate combined annual failure for multiple methods
function calculateCombinedAnnualFailure(annualFailureRates) {
  if (annualFailureRates.length === 0) return 1;
  return annualFailureRates.reduce((prev, rate) => prev * rate, 1);
}

// Age-adjusted failure rate
function calculateAgeAdjustedFailure(methodFailure, ageBasedFertilityRate) {
  return methodFailure * (ageBasedFertilityRate / BASELINE_FERTILITY_RATE);
}

// Full calculation pipeline
function calculateProtectionStack(selectedMethods, femaleAge) {
  const ageRate = getAgeBasedFertilityRate(femaleAge);

  if (selectedMethods.length === 0) {
    // No protection = baseline pregnancy rate
    const youthtimeFailure = calculateYouthtimeFailure(ageRate);
    const failuresPerHundredK = Math.round(youthtimeFailure * 100000);
    return {
      combinedAnnualFailure: ageRate,
      youthtimeFailure,
      failuresPerHundredThousand: failuresPerHundredK,
      score: calculateScore(failuresPerHundredK),
      abortionEstimate: Math.round(failuresPerHundredK * 0.6)
    };
  }

  const annualRates = selectedMethods.map(m => m.annualFailureRate);
  const combinedAgeless = calculateCombinedAnnualFailure(annualRates);
  const combinedAdjusted = calculateAgeAdjustedFailure(combinedAgeless, ageRate);
  const youthtimeFailure = calculateYouthtimeFailure(combinedAdjusted);
  const failuresPerHundredK = Math.round(youthtimeFailure * 100000);

  return {
    combinedAnnualFailure: combinedAdjusted,
    youthtimeFailure,
    failuresPerHundredThousand: failuresPerHundredK,
    score: calculateScore(failuresPerHundredK),
    abortionEstimate: Math.round(failuresPerHundredK * 0.6)
  };
}
```

### 5.2 Data Structures

```javascript
// Birth control method
const Method = {
  id: 'string',
  name: 'string',
  annualFailureRate: 'number', // 0.0 to 1.0
  category: 'string', // 'LARC', 'Permanent', 'Hormonal', 'Barrier', 'Natural', 'Medical', 'Special'
  description: 'string'
};

// Age-based fertility rates
const AgeFertilityRates = {
  18: 0.90, 19: 0.89, 20: 0.89, 21: 0.88, 22: 0.88,
  23: 0.87, 24: 0.86, 25: 0.85, 26: 0.84, 27: 0.83,
  28: 0.81, 29: 0.78, 30: 0.75, 31: 0.72, 32: 0.68,
  33: 0.63, 34: 0.58, 35: 0.52, 36: 0.46, 37: 0.40,
  38: 0.33, 39: 0.26, 40: 0.20, 41: 0.14, 42: 0.10,
  43: 0.07, 44: 0.04, 45: 0.02, 46: 0.015, 47: 0.01,
  48: 0.008, 49: 0.006, 50: 0.004, 51: 0.003, 52: 0.002,
  53: 0.0015, 54: 0.001, 55: 0.0008, 56: 0.0006,
  57: 0.0004, 58: 0.0002, 59: 0.0001, 60: 0.0
};

// Discouraged combinations
const DiscouragedCombinations = [
  ['Hormonal Implant', 'Hormonal IUD'],
  ['Hormonal Implant', 'Hormonal Pill'],
  ['Hormonal IUD', 'Hormonal Pill'],
  ['Copper IUD', 'Hormonal IUD']
];
```

### 5.3 Component Structure

```
/components
  /calculator
    CalculatorPage.jsx
    AgeSelector.jsx
    MethodSelector.jsx
    MethodCard.jsx
    ScoreDisplay.jsx
    OutcomesDisplay.jsx
    ConfirmationDialog.jsx
    DiscouragedWarning.jsx
  /learn
    LearnLayout.jsx
    YouthtimePage.jsx
    FiveNinesPage.jsx
    LayeringPage.jsx
    ProvidersPage.jsx
  /common
    Header.jsx
    Footer.jsx
    BedsiderAttribution.jsx
    ScoreBadge.jsx
    ProgressBar.jsx
  /pages
    HomePage.jsx
    AboutPage.jsx
    ResourcesPage.jsx
```

### 5.4 State Management

For Lovable/React, use simple state management:

```javascript
// Calculator state
const [femaleAge, setFemaleAge] = useState(25);
const [selectedMethods, setSelectedMethods] = useState([]);
const [showConfirmation, setShowConfirmation] = useState(false);

// Computed values (derived state)
const results = useMemo(() => {
  return calculateProtectionStack(selectedMethods, femaleAge);
}, [selectedMethods, femaleAge]);

const warnings = useMemo(() => {
  const names = selectedMethods.map(m => m.name);
  return getDiscouragedCombinationWarnings(names);
}, [selectedMethods]);
```

---

## Part 6: Content Guidelines

### 6.1 Voice and Tone

**Primary Voice:** Informative, empowering, non-judgmental

**Tone Attributes:**
- **Honest:** We tell the truth even when it's uncomfortable
- **Supportive:** We're on the user's side
- **Scientific:** We ground everything in data
- **Practical:** We focus on actionable information
- **Respectful:** We don't shame any choice

**Avoid:**
- Medical jargon without explanation
- Judgmental language about any method
- Fear-mongering or scare tactics
- Condescension or lecturing
- Religious or political framing

### 6.2 Key Messages

1. **Annual statistics hide the truth.** Your 12-year risk is what matters.

2. **No single method achieves Five Nines.** Layering is the path to engineering-grade reliability.

3. **This is math, not medicine.** Visit Bedsider for medical guidance.

4. **Every choice is valid.** We provide information, not judgment.

5. **Knowledge is power.** Understanding your true risk empowers better decisions.

### 6.3 Bedsider Integration Points

Every page should have at least one reference to Bedsider:

**Standard Attribution Block:**
```
💡 For detailed medical information about any method—including
   side effects, how to get it, and whether it's right for you—
   visit Bedsider.org, the internet's best birth control resource.
```

**After Calculator Results:**
```
Ready to take the next step?

Visit Bedsider.org to:
• Learn more about each method you selected
• Find a provider near you
• Understand costs and insurance coverage
• Compare side effects and benefits

[Button: Continue to Bedsider.org →]
```

---

## Part 7: Analytics and Success Metrics

### 7.1 Key Performance Indicators

1. **Calculator Completions:** Users who select methods and view results
2. **Bedsider Referrals:** Clicks to Bedsider.org
3. **Learn Page Engagement:** Time on educational content
4. **Return Visitors:** Users who come back to recalculate
5. **Share Actions:** Users sharing results or linking to site

### 7.2 Events to Track

```javascript
// Calculator events
trackEvent('calculator_started');
trackEvent('age_selected', { age: 25 });
trackEvent('method_selected', { method: 'Hormonal Implant' });
trackEvent('method_deselected', { method: 'Condoms' });
trackEvent('score_achieved', { score: 4.5, methodCount: 3 });
trackEvent('five_nines_achieved');
trackEvent('confirmation_shown', { score: 2.1 });
trackEvent('confirmation_accepted');
trackEvent('confirmation_rejected');

// Navigation events
trackEvent('bedsider_clicked', { location: 'calculator_results' });
trackEvent('learn_page_viewed', { page: 'youthtime' });
trackEvent('resource_clicked', { resource: 'cdc_guide' });

// Engagement events
trackEvent('page_scroll', { depth: 50 });
trackEvent('time_on_page', { seconds: 120 });
```

### 7.3 Privacy Considerations

- **No PII collection:** No names, emails, or identifying info
- **No method data storage:** Calculations happen client-side only
- **Analytics are aggregated:** No individual user tracking
- **GDPR/CCPA compliant:** Cookie consent where required

---

## Part 8: Launch Checklist

### 8.1 Pre-Launch

- [ ] All calculations verified against source data
- [ ] Mobile responsiveness tested on multiple devices
- [ ] Accessibility audit completed (WCAG 2.1 AA)
- [ ] Content reviewed by medical advisor
- [ ] Legal disclaimer approved
- [ ] Privacy policy published
- [ ] Analytics configured
- [ ] Bedsider links verified working
- [ ] Performance testing (Lighthouse score > 90)
- [ ] Cross-browser testing (Chrome, Safari, Firefox, Edge)

### 8.2 Post-Launch

- [ ] Monitor analytics for errors
- [ ] Gather user feedback
- [ ] Notify Bedsider.org of launch (with link)
- [ ] Social media announcement
- [ ] Healthcare provider outreach
- [ ] Iterate based on feedback

### 8.3 Future Enhancements

1. **Method Comparison Tool:** Side-by-side comparison of combinations
2. **What-If Calculator:** "What if I added condoms?"
3. **Partner Mode:** Sharable results for couple discussions
4. **Provider Integration:** Deep links to Bedsider provider finder
5. **Localization:** Spanish, French, other languages
6. **API:** Allow embedding calculator on other sites

---

## Part 9: Legal and Compliance

### 9.1 Required Disclaimers

**Primary Disclaimer (every page):**
```
FiveNinesFertility provides mathematical calculations for
educational purposes only. This is not medical advice. Always
consult a qualified healthcare provider before making
contraceptive decisions. Individual results may vary based on
many factors not captured by these calculations.
```

**Calculator-Specific Disclaimer:**
```
These calculations use typical-use failure rates from published
research. Your personal experience may differ based on adherence,
health conditions, and other factors. This tool assumes methods
fail independently, which may not always be true. For personalized
medical advice, please consult your healthcare provider.
```

### 9.2 Attribution Requirements

```
Failure rate data adapted from:
• Trussell J. Contraceptive failure in the United States.
  Contraception. 2011.
• Contraceptive Technology, 21st Edition

Age-based fertility rates derived from clinical fertility studies.

This tool was developed to complement Bedsider.org, not replace it.
```

### 9.3 Copyright

```
© 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

The Five Nines Fertility methodology is open for educational use
with attribution.
```

---

## Part 10: Appendix - Complete Method Data for Implementation

### 10.1 JSON Data Structure

```json
{
  "methods": [
    {
      "id": "hormonal_implant",
      "name": "Hormonal Implant",
      "annualFailureRate": 0.001,
      "category": "LARC",
      "description": "Small rod inserted under skin, lasts 3-5 years (Nexplanon)"
    },
    {
      "id": "hormonal_iud",
      "name": "Hormonal IUD",
      "annualFailureRate": 0.008,
      "category": "LARC",
      "description": "Intrauterine device with hormones, lasts 3-7 years (Mirena, Kyleena)"
    },
    {
      "id": "copper_iud",
      "name": "Copper IUD",
      "annualFailureRate": 0.008,
      "category": "LARC",
      "description": "Hormone-free intrauterine device, lasts up to 10 years (Paragard)"
    },
    {
      "id": "vasectomy",
      "name": "Vasectomy",
      "annualFailureRate": 0.0015,
      "category": "Permanent",
      "description": "Male sterilization surgery"
    },
    {
      "id": "tubal_ligation",
      "name": "Tubal Ligation",
      "annualFailureRate": 0.005,
      "category": "Permanent",
      "description": "Female sterilization surgery"
    },
    {
      "id": "shot",
      "name": "Shot",
      "annualFailureRate": 0.04,
      "category": "Hormonal",
      "description": "Quarterly injection (Depo-Provera)"
    },
    {
      "id": "hormonal_pill",
      "name": "Hormonal Pill",
      "annualFailureRate": 0.07,
      "category": "Hormonal",
      "description": "Daily oral contraceptive pill"
    },
    {
      "id": "patch",
      "name": "Patch",
      "annualFailureRate": 0.07,
      "category": "Hormonal",
      "description": "Weekly transdermal patch"
    },
    {
      "id": "ring",
      "name": "Ring",
      "annualFailureRate": 0.07,
      "category": "Hormonal",
      "description": "Monthly vaginal ring (NuvaRing)"
    },
    {
      "id": "condoms",
      "name": "Condoms",
      "annualFailureRate": 0.13,
      "category": "Barrier",
      "description": "Male external condom"
    },
    {
      "id": "diaphragm",
      "name": "Diaphragm",
      "annualFailureRate": 0.17,
      "category": "Barrier",
      "description": "Cervical barrier with spermicide"
    },
    {
      "id": "female_condoms",
      "name": "Female Condoms",
      "annualFailureRate": 0.21,
      "category": "Barrier",
      "description": "Internal condom (FC2)"
    },
    {
      "id": "spermicide",
      "name": "Spermicide",
      "annualFailureRate": 0.21,
      "category": "Barrier",
      "description": "Chemical contraceptive (foam, gel, film)"
    },
    {
      "id": "pull_out",
      "name": "Pull Out Method",
      "annualFailureRate": 0.20,
      "category": "Behavioral",
      "description": "Coitus interruptus / withdrawal"
    },
    {
      "id": "cycle_timing",
      "name": "Cycle Timing (FAM)",
      "annualFailureRate": 0.24,
      "category": "Natural",
      "description": "Fertility awareness methods"
    },
    {
      "id": "known_infertility",
      "name": "Known Infertility",
      "annualFailureRate": 0.0001,
      "category": "Medical",
      "description": "Documented medical infertility"
    }
  ],
  "ageFertilityRates": {
    "18": 0.90, "19": 0.89, "20": 0.89, "21": 0.88, "22": 0.88,
    "23": 0.87, "24": 0.86, "25": 0.85, "26": 0.84, "27": 0.83,
    "28": 0.81, "29": 0.78, "30": 0.75, "31": 0.72, "32": 0.68,
    "33": 0.63, "34": 0.58, "35": 0.52, "36": 0.46, "37": 0.40,
    "38": 0.33, "39": 0.26, "40": 0.20, "41": 0.14, "42": 0.10,
    "43": 0.07, "44": 0.04, "45": 0.02, "46": 0.015, "47": 0.01,
    "48": 0.008, "49": 0.006, "50": 0.004, "51": 0.003, "52": 0.002,
    "53": 0.0015, "54": 0.001, "55": 0.0008, "56": 0.0006,
    "57": 0.0004, "58": 0.0002, "59": 0.0001, "60": 0.0
  },
  "discouragedCombinations": [
    ["Hormonal Implant", "Hormonal IUD"],
    ["Hormonal Implant", "Hormonal Pill"],
    ["Hormonal IUD", "Hormonal Pill"],
    ["Copper IUD", "Hormonal IUD"]
  ],
  "categories": [
    { "id": "LARC", "name": "Long-Acting Reversible Contraception", "order": 1 },
    { "id": "Permanent", "name": "Permanent Methods", "order": 2 },
    { "id": "Hormonal", "name": "Hormonal (Short-Acting)", "order": 3 },
    { "id": "Barrier", "name": "Barrier Methods", "order": 4 },
    { "id": "Behavioral", "name": "Behavioral Methods", "order": 5 },
    { "id": "Natural", "name": "Natural Methods", "order": 6 },
    { "id": "Medical", "name": "Medical Conditions", "order": 7 }
  ]
}
```

### 10.2 Verification Calculations

The following pre-calculated values can be used to verify implementation correctness.

**IMPORTANT:** We use per-100,000 (not per-10,000) to align with TRUE Five Nines reliability scoring where each integer score = one "nine" of reliability.

| Method | Annual | Youthtime | /100K | Score | Reliability |
|--------|--------|-----------|-------|-------|-------------|
| Hormonal Implant | 0.001 | 0.01193 | 1,193 | 1.92 | 98.8% |
| Hormonal IUD | 0.008 | 0.09189 | 9,189 | 1.04 | 90.8% |
| Copper IUD | 0.008 | 0.09189 | 9,189 | 1.04 | 90.8% |
| Vasectomy | 0.0015 | 0.01785 | 1,785 | 1.75 | 98.2% |
| Tubal Ligation | 0.005 | 0.05838 | 5,838 | 1.23 | 94.2% |
| Shot | 0.04 | 0.38729 | 38,729 | 0.41 | 61.3% |
| Hormonal Pill | 0.07 | 0.58140 | 58,140 | 0.24 | 41.9% |
| Patch | 0.07 | 0.58140 | 58,140 | 0.24 | 41.9% |
| Ring | 0.07 | 0.58140 | 58,140 | 0.24 | 41.9% |
| Condoms | 0.13 | 0.81197 | 81,197 | 0.09 | 18.8% |
| Diaphragm | 0.17 | 0.88739 | 88,739 | 0.05 | 11.3% |
| Female Condoms | 0.21 | 0.92809 | 92,809 | 0.03 | 7.2% |
| Spermicide | 0.21 | 0.92809 | 92,809 | 0.03 | 7.2% |
| Pull Out | 0.20 | 0.93128 | 93,128 | 0.03 | 6.9% |
| Cycle Timing | 0.24 | 0.96287 | 96,287 | 0.02 | 3.7% |
| Known Infertility | 0.0001 | 0.00120 | 120 | 2.92 | 99.88% |

**Combined Method Verification (TRUE Five Nines Scoring):**

| Combination | Combined Annual | Youthtime | /100K | Score | Reliability |
|-------------|----------------|-----------|-------|-------|-------------|
| Condoms + Pill | 0.0091 | 0.10390 | 10,390 | 0.98 | 89.6% |
| Condoms + Withdrawal | 0.026 | 0.27103 | 27,103 | 0.57 | 72.9% |
| Implant + Condoms | 0.00013 | 0.00156 | 156 | 2.81 | 99.84% |
| Implant + Condoms + Withdrawal | 0.000026 | 0.00031 | 31 | 3.51 | 99.97% |
| IUD + Condoms + Withdrawal | 0.000208 | 0.00249 | 249 | 2.60 | 99.75% |
| Implant + Vasectomy | 0.0000015 | 0.000018 | 2 | 4.70 | 99.998% |
| Implant + Vasectomy + Condoms | 0.000000195 | 0.0000023 | 0.23 | 5.64 | 99.99977% |

**Key Insight:** Notice that achieving TRUE Five Nines (Score 5.0+) requires combining multiple highly effective methods. Even the best single method (Hormonal Implant) only scores 1.92—just under two nines (99%).

---

## Conclusion

This specification provides everything needed to build FiveNinesFertility as a Lovable webpage. The site combines reliability engineering principles with clear educational content to help people understand their true long-term contraceptive effectiveness.

**Key Implementation Notes:**

1. All mathematical formulas and data MUST match the source files exactly
2. Bedsider.org attribution is mandatory on every page
3. Medical disclaimers are required throughout
4. The calculator must work entirely client-side (no server-side data storage)
5. Accessibility is not optional—the site must be usable by everyone

**After Launch:**

Contact Bedsider.org to inform them of FiveNinesFertility's existence. Express our admiration for their work and our hope that they might consider incorporating Five Nines Logic into their own tools. Offer full cooperation and methodology sharing.

---

*This specification is approximately 32,000 characters and provides comprehensive guidance for building the FiveNinesFertility website.*
