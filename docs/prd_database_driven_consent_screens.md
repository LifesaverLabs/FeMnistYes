# Product Requirements Document: Database-Driven Consent Screens

## Executive Summary

This PRD outlines the implementation of database-driven functionality for the SobrietyCheckScreen and GroundRulesScreen in the Steady Yes mobile application. This enhancement will transform these currently hard-coded screens into dynamic, configurable components that can be updated without app releases, support A/B testing, and provide valuable analytics on user consent patterns.

### Goals
1. Enable dynamic content management for consent screens without app updates
2. Support A/B testing of different consent flows and messaging
3. Collect **local-only** analytics on consent patterns (privacy-first approach)
4. Ensure legal compliance with versioning and audit trails
5. Enable personalization based on user preferences and history
6. Support multi-language localization
7. Maintain user privacy by keeping consent data local unless explicitly required for safety/legal reasons

### Success Metrics
- 90% reduction in app update frequency for consent flow changes
- <100ms additional load time for database-driven screens
- 100% data integrity for consent records
- Zero consent flow failures due to database issues
- Ability to deploy consent flow changes within 1 hour
- 0% unnecessary server transmission of consent data

## User Stories

### As a User
1. I want my consent choices to remain private on my device
2. I want consent screens to load quickly and work offline
3. I want my consent preferences to be remembered across sessions
4. I want clear, understandable consent options
5. I want to see consent options in my preferred language
6. I want assurance that my intimate consent data isn't transmitted unless absolutely necessary

### As a Product Manager
1. I want to update consent questions without releasing a new app version
2. I want to A/B test different consent flows
3. I want **aggregated, anonymized** analytics on consent patterns
4. I want to personalize consent flows based on user segments

### As a Legal/Compliance Officer
1. I want version tracking for all consent text changes
2. I want audit trails of user consent decisions stored locally
3. I want to ensure consent flows meet regulatory requirements
4. I want to quickly update consent text for legal changes
5. I want data available for legal proceedings only when properly authorized

### As a Developer
1. I want a clean API for accessing consent configuration
2. I want proper error handling and fallback mechanisms
3. I want efficient caching to minimize database queries
4. I want clear migration paths for schema updates
5. I want clear rules about when data can be transmitted to servers

## Functional Requirements

### 1. Database Schema

#### 1.1 Sobriety Check Tables

**sobriety_check_items**
- Stores checkbox items for sobriety confirmation
- Fields: item_id, text, display_order, is_active, item_type, created_at, updated_at
- Supports both checkbox and dropdown item types
- **Storage**: Local database only

**intoxication_levels**
- Defines intoxication level options for dropdown
- Fields: level_id, display_text, severity_level, requires_warning, blocks_consent, display_order, is_active
- Severity levels: 0=sober, 1=tipsy, 2=moderate, 3=high
- **Storage**: Local database only

**sobriety_check_responses**
- Records user responses to sobriety checks
- Links to consent sessions for audit trail
- Tracks both checkbox selections and intoxication level choice
- **Storage**: Local database only
- **Server Sync**: Only when session is flagged as reportable

#### 1.2 Ground Rules Tables

**ground_rules**
- Stores all ground rule definitions
- Fields: rule_id, no_text, yes_text, category, is_changeable, display_order, page_number, is_active
- Null yes_text indicates non-changeable rules
- Categories: safety, consent, communication, physical, aftercare
- **Storage**: Local database only

**ground_rule_selections**
- Records user selections for each session
- Tracks whether user selected 'no' or 'yes' option
- Timestamps all selections for audit purposes
- **Storage**: Local database only
- **Server Sync**: Only when session is flagged as reportable

**ground_rule_templates**
- Predefined sets of ground rules
- Supports default templates and custom configurations
- Enables quick setup of standard rule sets
- **Storage**: Local database only

### 2. Data Access Layer

#### 2.1 SobrietyCheckRepository
```dart
class SobrietyCheckRepository {
  Future<List<SobrietyCheckItem>> getSobrietyCheckItems();
  Future<List<IntoxicationLevel>> getIntoxicationLevels();
  Future<void> saveSobrietyCheckResponses(String sessionId, List<SobrietyResponse> responses);
  Future<List<SobrietyCheckHistory>> getSobrietyCheckHistory(String userId);
  Future<SobrietyCheckConfig> getConfiguration();
  // No automatic server sync methods
}
```

#### 2.2 GroundRulesRepository
```dart
class GroundRulesRepository {
  Future<List<GroundRule>> getGroundRules({String? category, int? pageNumber});
  Future<List<GroundRuleTemplate>> getTemplates();
  Future<void> saveGroundRuleSelections(String sessionId, List<RuleSelection> selections);
  Future<List<GroundRuleHistory>> getGroundRuleHistory(String userId);
  Future<GroundRulesConfig> getConfiguration();
  // No automatic server sync methods
}
```

#### 2.3 ConsentDataSyncRepository
```dart
class ConsentDataSyncRepository {
  // Only called in specific circumstances
  Future<void> syncEmergencySession(String sessionId, EmergencyReason reason);
  Future<void> syncReportableSession(String sessionId, ReportingAuthority authority);
  Future<void> syncForLegalRequest(String sessionId, LegalAuthorization auth);
  
  // Anonymized aggregated data only
  Future<void> submitAnonymizedAnalytics(AggregatedStats stats);
}
```

### 3. State Management

#### 3.1 SobrietyCheckBloc
- States: Loading, Loaded, Error, Submitting, Submitted
- Events: LoadSobrietyCheck, UpdateCheckbox, SelectIntoxicationLevel, SubmitSobrietyCheck
- Handles validation logic and navigation flow
- **No automatic server sync**

#### 3.2 GroundRulesBloc
- States: Loading, Loaded, Error, Submitting, Submitted
- Events: LoadGroundRules, ToggleRule, NextPage, PreviousPage, SubmitRules
- Manages pagination and rule toggling logic
- **No automatic server sync**

### 4. Privacy-First Data Strategy

#### 4.1 Local-Only Storage
- All consent responses stored in encrypted local database
- No automatic cloud backup of consent data
- User can manually export their data if desired
- Data deletion on app uninstall

#### 4.2 Server Sync Triggers
Server sync only occurs when:
1. **Emergency Triggered**: User activates emergency services
2. **Session Flagged**: User or partner flags session as problematic
3. **Legal Request**: Valid court order or warrant
4. **User Consent**: User explicitly chooses to share for support/help

#### 4.3 Data Transmitted During Sync
When sync is triggered, only relevant data is sent:
- Session ID and timestamps
- Relevant consent responses for the specific incident
- No historical data unless specifically required
- Encrypted transmission with end-to-end encryption

### 5. Caching Strategy

#### 5.1 Local Cache
- Cache consent configurations for 4 hours
- Store user's previous selections for quick access
- Implement cache invalidation on version changes
- **All caching is local-only**

#### 5.2 Offline Support
- Ship app with default consent data
- Sync configuration updates from server (templates only, not user data)
- All user responses stay local

### 6. Analytics Approach

#### 6.1 Local Analytics
- Track completion rates locally
- Generate anonymized aggregate statistics
- No personally identifiable information

#### 6.2 Server Analytics
- Only receive anonymized, aggregated data
- Example: "75% of users selected 'no spanking' rule"
- No individual user tracking
- Opt-in analytics with clear disclosure

## Technical Requirements

### 1. Performance
- Screen load time: <200ms with cached data
- Database query time: <50ms for consent data retrieval
- Configuration sync time: <2 seconds
- Offline capability: 100% functionality without network

### 2. Security
- Encrypt all consent data at rest using SQLCipher
- No automatic cloud backup
- Secure transmission only when explicitly required
- Local biometric/PIN protection for sensitive data
- Audit logging stored locally

### 3. Privacy
- Zero server knowledge of routine consent sessions
- No tracking pixels or analytics on consent screens
- Clear data retention policies (local only)
- User control over all data sharing

### 4. Data Integrity
- ACID compliance for local consent transactions
- Local backup mechanism (encrypted)
- Data validation at multiple layers
- Checksums for configuration integrity

## Non-Functional Requirements

### 1. Accessibility
- WCAG 2.1 AA compliance
- Screen reader support
- High contrast mode support
- Font size adjustability

### 2. Localization
- Support for 10+ languages initially
- RTL language support
- Cultural adaptation of consent flows
- Localized legal terminology

### 3. Compliance
- GDPR compliance through local-only storage
- CCPA compliance with no selling of data
- HIPAA compliance through encryption
- Age verification mechanisms

### 4. Transparency
- Clear indicators when data might be shared
- Explicit consent for any server transmission
- Data usage explanations in plain language
- No hidden data collection

## Implementation Plan

### Phase 1: Database Setup (Week 1-2)
1. Create database migration scripts
2. Add Drift table definitions
3. Implement local-only storage constraints
4. Create unit tests for database operations

### Phase 2: Repository Layer (Week 3-4)
1. Implement repository interfaces
2. Create mock repositories for testing
3. Implement local database repositories
4. Add sync repository with strict controls

### Phase 3: State Management (Week 5-6)
1. Create BLoC/Cubit implementations
2. Add state management tests
3. Implement local caching layer
4. Ensure no automatic server calls

### Phase 4: UI Integration (Week 7-8)
1. Update screens to use state management
2. Add loading and error states
3. Implement privacy indicators
4. Create UI tests

### Phase 5: Sync Mechanism (Week 9-10)
1. Implement emergency sync triggers
2. Create reportable session flow
3. Add legal request handling
4. Test sync scenarios

### Phase 6: Analytics & Monitoring (Week 11-12)
1. Implement local analytics collection
2. Create anonymization algorithms
3. Build opt-in analytics flow
4. Add privacy-preserving monitoring

### Phase 7: Testing & Rollout (Week 13-14)
1. End-to-end testing
2. Privacy audit
3. Security audit
4. Phased rollout plan

## Migration Strategy

### 1. Backward Compatibility
- Maintain hardcoded values as fallback
- Gradual migration of existing users
- No forced data upload during migration
- Clear communication about privacy features

### 2. Data Migration
- Keep all existing data local
- No automatic cloud migration
- User control over data location
- Archive legacy data locally

### 3. Rollback Plan
- Instant revert to hardcoded values
- Local database preserved
- No data loss on rollback
- User data remains private

## Open Questions

1. Should we implement peer-to-peer sync for partner consent verification?
2. How do we handle consent template updates while maintaining privacy?
3. Should we use homomorphic encryption for privacy-preserving analytics?
4. What level of detail is needed for emergency data transmission?
5. How do we verify legal requests while protecting user privacy?

## Risks and Mitigation

### Risk 1: Data Loss from Local-Only Storage
- **Mitigation**: Optional encrypted local backup, clear user education

### Risk 2: Legal Compliance Without Server Data
- **Mitigation**: Strong local audit trails, secure transmission when required

### Risk 3: Analytics Limitations
- **Mitigation**: Advanced anonymization techniques, optional opt-in detailed analytics

### Risk 4: Emergency Response Delays
- **Mitigation**: Optimized sync for emergency scenarios, pre-cached critical data

### Risk 5: Configuration Update Challenges
- **Mitigation**: Efficient diff-based updates, versioned configurations

## Success Criteria

1. **Privacy Success**
   - Zero unnecessary data transmissions
   - 100% user control over data sharing
   - Pass privacy audit
   - Positive user trust scores

2. **Technical Success**
   - 99.9% uptime for consent flows
   - <200ms screen load times
   - Zero data loss incidents
   - 100% offline functionality

3. **Business Success**
   - Maintain/improve consent completion rates
   - User satisfaction with privacy features
   - Reduced privacy concerns in user feedback
   - Competitive advantage through privacy

4. **Compliance Success**
   - Pass all regulatory audits
   - Complete local audit trails
   - Successful emergency data access
   - Meet legal requirements without compromising privacy

## Appendices

### A. Database Schema Diagrams
[To be added: Visual ERD diagrams]

### B. Privacy Flow Diagrams
[To be added: Data flow showing local-only storage]

### C. Emergency Sync Protocols
[To be added: Detailed emergency data transmission specs]

### D. Anonymization Specifications
[To be added: Technical details of analytics anonymization]