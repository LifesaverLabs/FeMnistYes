# Safeword: Open-Source Consent Infrastructure for Campus Safety
## Project Proposal — Spring 2026

**Team Members:** [Your Name], [Partner Name]

---

## 1. Problem Statement

### What problem are we trying to solve?

Sexual assault remains pervasive on college campuses, with approximately 1 in 5 women and 1 in 16 men experiencing sexual assault during their undergraduate years (RAINN, 2024). Despite decades of awareness campaigns and policy changes, the fundamental infrastructure for communicating, documenting, and verifying consent in intimate relationships does not exist.

The core problem is twofold:

1. **Communication failure:** Partners lack structured tools for negotiating boundaries, communicating consent clearly, and establishing safety mechanisms before situations become dangerous.

2. **Documentation gap:** When consent violations occur, survivors often face "he said, she said" scenarios with no contemporaneous evidence, while well-meaning partners have no way to demonstrate their commitment to consent.

### How is the problem being handled currently?

Current approaches include:
- **Educational programs:** Title IX training and consent workshops focus on awareness but provide no in-the-moment tools
- **Affirmative consent policies:** Legal standards exist but remain abstract—there's no practical mechanism for implementing them
- **Safety apps:** Existing apps (Noonlight, bSafe) focus solely on emergency response after harm occurs, not prevention
- **Verbal communication:** Relies entirely on memory and goodwill, with no backup when communication fails

### Why does the problem need improvement?

Prevention-focused technology is virtually nonexistent. No current solution combines:
- Voice-activated safety mechanisms that work during intimate situations
- Structured consent workflows that partners complete together
- Speaker identification to verify who is present and consenting
- Emergency integration as a backup when prevention fails

The Safeword app addresses this gap by creating consent infrastructure—technology that makes healthy communication easier and provides safety nets when it fails.

---

## 2. Proposed Solution

### What is our solution?

Safeword is an open-source mobile application (iOS/Android) that provides:

1. **Wake Word Detection:** Voice-activated safety phrases ("pineapple," "red light," custom words) that can trigger check-ins or emergency responses without requiring phone access

2. **Structured Consent Flows:** Guided workflows where partners establish ground rules, discuss boundaries, and document mutual agreement before intimate situations

3. **Speaker Identification:** Voice biometric verification ensuring the correct individuals are present and participating in consent discussions

4. **Emergency Integration:** Seamless connection to Noonlight professional dispatch services when safety phrases indicate danger

5. **Consent History & Scoring:** Longitudinal tracking of consent practices with "Five Nines" reliability metrics (99.999% accuracy goal)

### Why is our solution better?

| Current Approach | Safeword Advantage |
|------------------|-------------------|
| Emergency-only apps | Prevention-first with emergency backup |
| Abstract consent policies | Concrete, guided consent workflows |
| Verbal agreements from memory | Documented, timestamped consent records |
| Single-user safety apps | Two-person mutual consent verification |
| Proprietary closed systems | Open-source, community-auditable code |

Safeword shifts the paradigm from "respond to assault" to "prevent assault through better communication infrastructure." The open-source model enables campus communities to adopt, customize, and contribute to the platform.

---

## 3. Proposed Approach

### What needs to be done?

Our work focuses on two parallel tracks:

**Track A: Demo Readiness (Health Sensing & Relationship Reinforcement)**

| Task | Current State | Target State |
|------|---------------|--------------|
| Wake word detection demo | Working | Optimized battery usage, reliable background operation |
| Consent flow happy path | Working | Polished UI, clear user feedback, demo-ready |
| Consent flow sad path | Partial | Complete emergency escalation demo, disclaimer compliance |
| Speaker ID verification | Working (noisy) | Improved accuracy, graceful fallback when verification fails |
| Session summary & scoring | Working | Refined "Five Nines" metrics display |

**Track B: Open-Source Community Readiness**

| Task | Current State | Target State |
|------|---------------|--------------|
| Documentation | 85% complete | Complete contributor guides, video walkthroughs |
| Test coverage | ~40% | 70%+ with critical path coverage |
| App Store compliance | 40% (blockers) | Resolve privacy policy hosting, age ratings, disclaimers |
| Good first issues | Not labeled | 15+ labeled issues for new contributors |
| Community channels | None | GitHub Discussions enabled, response guidelines |

### What can be delivered in the timeframe of a semester?

**Month 1-2: Foundation & Demo Polish**
- Fix App Store submission blockers (privacy policy URLs, emergency disclaimers, export compliance)
- Optimize app size (currently 230+ MB, target <100 MB by removing redundant ML models)
- Polish consent flow UI for demo presentations
- Improve speaker ID fallback behavior

**Month 2-3: Feature Completion & Testing**
- Implement partner sync via Bluetooth/NFC (database ready, transport layer needed)
- Expand test coverage to 70%+ on critical paths
- Complete consent history UI polish
- Document all demo scenarios with scripts

**Month 3-4: Community Launch Preparation**
- Label and document 15+ "good first issues"
- Create video documentation for contributor onboarding
- Enable GitHub Discussions with moderation guidelines
- Prepare campus deployment guide for student organizations
- Conduct demo presentations with feedback iteration

**Deliverables Summary:**
1. Demo-ready app with working happy path and sad path scenarios
2. App Store-ready builds (pending final submission)
3. Open-source repository with comprehensive contributor onboarding
4. Campus deployment guide for student organization adoption

### How is the work divided between team members?

| Responsibility | Team Member 1 | Team Member 2 |
|----------------|---------------|---------------|
| Wake word & speaker ID optimization | Primary | Support |
| Consent flow UI polish | Support | Primary |
| Partner sync implementation | Primary | Support |
| Test coverage expansion | Shared | Shared |
| Documentation & community prep | Support | Primary |
| Demo scripting & presentations | Shared | Shared |
| App Store compliance | Primary | Support |

Both team members will participate in code review, demo presentations, and community engagement. Weekly sync meetings will ensure coordination and address blockers.

---

## References

- RAINN (2024). Campus Sexual Violence Statistics. https://www.rainn.org/statistics/campus-sexual-violence
- Safeword Repository: https://github.com/anthropics/safeword (pending public release)
- US Patent 12,347,301 B1: System and Method for Consent Verification

---

*Word count: ~950 words (approximately 2 pages formatted)*
