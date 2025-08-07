# ConsentSettingsScreen Feature - Product Requirements Document

## Executive Summary

### Overview
The ConsentSettingsScreen represents a major architectural refactor introducing a **relationship-based consent configuration system**. Unlike the current per-session consent flows, this screen allows users to configure consent settings once per relationship partner, with automatic persistence and restoration when returning to the same partner. This creates a mature, relationship-oriented approach to consent management that builds relationship value over time while maintaining comprehensive consent coverage and celebrating relationship milestones.

### Goals
- **Primary Goal**: Create a partner-specific consent configuration system that persists settings across sessions with the same partner
- **Secondary Goal**: Build relationship value through milestone recognition and shared consent journey tracking
- **Tertiary Goal**: Streamline repeat sessions with established partners while ensuring complete reconfiguration when partners change

### Success Metrics
- **Repeat User Efficiency**: Time from app launch to active listening with same partner decreases by 40%
- **Relationship Engagement**: Users actively track and celebrate relationship milestones through the app
- **Configuration Quality**: Users maintain higher average scores with established partners over time
- **Partner Transition Compliance**: 100% of users properly reconfigure settings when changing partners

## User Stories and Use Cases

### Primary User Stories

1. **As a user starting a new relationship**, I want to configure comprehensive consent settings for my new partner and record our first kiss date so that we can build a meaningful consent journey together.

2. **As a user with an established partner**, I want my previous consent configurations to be automatically restored and our relationship milestones to be celebrated so that each session reinforces our relationship progress.

3. **As a user who needs to change partners**, I want to be clearly warned that changing the partner name will reset all settings and be prompted to confirm this significant change so that I make the transition intentionally.

4. **As a user in a developing relationship**, I want to see our kissaversary celebrations and relationship milestones so that the app becomes part of our shared relationship story.

5. **As a user reviewing past sessions**, I want to see exactly what consent configurations were active during any historical session so that we can track how our relationship and consent practices have evolved.

### Future User Stories (Implementation Planned)

1. **As a user who wants to involve my partner**, I want to share my consent configurations with my partner for mutual review and biometric confirmation so that we both participate actively in our consent preparation.

## Functional Requirements

### Partner Management and Relationship Context

#### Enhanced Partner Header and Identification
- **Editable Header**: Show "You and [Editable Partner Name]" prominently at top of ConsentSettingsScreen
- **Partner Name Editing**: Allow users to tap and edit partner name directly in header
- **Initial State**: If no partner configured, show placeholder text encouraging user to enter partner name
- **Visual Design**: Clear, relationship-focused header emphasizing partnership context and celebrating the relationship

#### Partner Change Detection and Protection System

##### Partner Name Change Confirmation Flow
When user attempts to change partner name:

1. **Change Detection**: Monitor for any character changes in partner name field
2. **Confirmation Dialog**: Present warning dialog with the following elements:
   - **Title**: "Change Partner?"
   - **Message**: "Changing your partner's name will reset all your Consent Settings. You'll need to reconfigure birth control, STD discussions, recording permissions, and safeword practice for your new partner."
   - **Actions**: 
     - "Cancel" (returns to previous name, no changes)
     - "Confirm Change" (proceeds to first kiss date collection)

3. **First Kiss Date Collection**: If user confirms partner change:
   - **Dialog Title**: "When was your first kiss?"
   - **Options**: 
     - "We've already kissed" → Date picker for past date
     - "We haven't kissed yet" → Date picker for future date (first planned kiss)
     - "Skip for now" → No kissaversary tracking
   - **Purpose**: Calculate kissaversary for relationship milestone celebrations

4. **Settings Reset Execution**: After first kiss date collection:
   - Clear all partner-specific consent configurations
   - Reset all topic completion states
   - Reset score to base level for consent mode
   - Create new partner record with first kiss date
   - Show confirmation that settings have been reset

#### Partner-Specific Data Persistence and Retention

##### Long-term Data Retention Policy
- **Retention Duration**: Partner configurations retained indefinitely as long as any consent sessions exist for that user
- **Historical Access**: Partner configurations at time of each consent session accessible from consent history
- **Data Integrity**: Maintain complete audit trail of consent configuration changes per partner
- **Privacy Protection**: Partner data completely isolated between different partners

##### Session-Configuration Linking
```sql
-- Extend consent_sessions table to capture configuration snapshot
ALTER TABLE consent_sessions ADD COLUMN partner_config_snapshot TEXT; -- JSON snapshot of all configurations at session time
ALTER TABLE consent_sessions ADD COLUMN partner_id INTEGER REFERENCES partners(partner_id);
ALTER TABLE consent_sessions ADD COLUMN relationship_duration_days INTEGER; -- Days since first kiss at time of session
```

### Relationship Milestone System

#### Kissaversary Tracking and Celebrations
- **Monthly Celebrations**: Celebrate kissaversary each month for first 6 months
- **Annual Celebrations**: Celebrate kissaversary annually after 6 months
- **Calculation**: Based on first kiss date collected during partner setup
- **Display Integration**: Show upcoming kissaversary dates and days together in header area

#### Milestone Recognition System
```dart
enum RelationshipMilestone {
  firstWeek,           // 7 days since first kiss
  oneMonth,            // 1 month kissaversary
  twoMonth,            // 2 month kissaversary
  threeMonth,          // 3 month kissaversary
  fourMonth,           // 4 month kissaversary
  fiveMonth,           // 5 month kissaversary
  sixMonth,            // 6 month kissaversary
  oneYear,             // 1 year kissaversary
  twoYear,             // 2 year kissaversary
  // ... continuing annually
  firstSession,        // First consent session together
  tenthSession,        // 10th session milestone
  fiftiethSession,     // 50th session milestone
  hundredthSession,    // 100th session milestone
  perfectScore,        // First perfect score together
  consistentHigh,      // 5 sessions in a row with A+ scores
}
```

#### Milestone Celebration Integration
- **Header Badges**: Special badges or indicators for recent milestones
- **Session Start**: Milestone celebrations before starting safeword sessions
- **Score Context**: Milestone achievements contributing to overall relationship score context
- **Historical View**: Milestone timeline accessible from relationship history

### Extensible Topic Configuration System

#### Consent Topic Framework Architecture
The ConsentSettingsScreen must be built with a pluggable architecture that allows easy addition of new consent topics without requiring core system changes.

##### Core Topic Interface
```dart
abstract class ConsentTopic {
  String get topicId;
  String get displayName;
  IconData get icon;
  ConsentTopicType get topicType;
  int get displayOrder;
  
  // Configuration methods
  Future<ConsentTopicConfig?> loadConfig(int partnerId);
  Future<void> saveConfig(int partnerId, ConsentTopicConfig config);
  String generateSummary(ConsentTopicConfig config);
  int calculateScoreContribution(ConsentTopicConfig config);
  
  // Navigation methods
  Future<ConsentTopicConfig?> navigateToConfiguration(BuildContext context, ConsentTopicConfig? currentConfig);
  
  // Validation and requirements
  bool isRequired(String consentMode);
  bool isConfigurationValid(ConsentTopicConfig config);
  Duration? getRefreshInterval(); // How often should this topic be revisited?
}
```

##### Topic Registration System
```dart
class ConsentTopicRegistry {
  static final Map<String, ConsentTopic> _topics = {};
  
  static void registerTopic(ConsentTopic topic) {
    _topics[topic.topicId] = topic;
  }
  
  static List<ConsentTopic> getTopicsForMode(String consentMode) {
    return _topics.values
        .where((topic) => topic.isRequired(consentMode) || topic.isConfigurationValid(/* current config */))
        .toList()
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
  }
  
  static ConsentTopic? getTopic(String topicId) => _topics[topicId];
}
```

#### Current Topic Implementations

1. **Birth Control Topic**
   - **Topic ID**: `birth_control`
   - **Summary**: "Hormonal IUD + Condoms (Age 28)"
   - **Score Display**: Current contribution (e.g., "+23 points")
   - **Status**: "Configured 3 days ago" or "Needs setup"
   - **Detail Level**: Method names and age, no risk percentages
   - **Navigation**: Routes to existing `BirthControlScreen`

2. **STD Talk Topic**
   - **Topic ID**: `std_talk`
   - **Summary**: "Discussed with test results shared"
   - **Score Display**: "+15 points" 
   - **Status**: "Completed 1 week ago" or "Not completed"
   - **Detail Level**: Completion status and recency, no personal health details
   - **Navigation**: Routes to existing `STDTalkScreen`

3. **Conflict Recording Permissions Topic** 
   - **Topic ID**: `recording_consent`
   - **Summary**: "Both parties consented (CA two-party)"
   - **Score Display**: "+5 points"
   - **Status**: "Configured" or "Needs consent"
   - **Detail Level**: Consent status and legal requirement, no personal details
   - **Navigation**: Routes to extracted recording consent screen

4. **Safeword Refresher Topic**
   - **Topic ID**: `safeword_practice`
   - **Summary**: "2+ safewords practiced"
   - **Score Display**: "+3 points"
   - **Status**: "Practiced 2 days ago" or "Needs practice"
   - **Detail Level**: Practice recency and requirement met, no specific safewords
   - **Navigation**: Routes to existing `SafewordRefresherScreen`

5. **Practice Mode Topic**
   - **Topic ID**: `practice_mode`
   - **Summary**: Simple toggle with current state
   - **Context**: "This partner" indicator
   - **Persistence**: Remember setting per partner
   - **Navigation**: In-place toggle, no separate screen

#### Future Topic Examples

6. **Ground Rules Topic** (Future Implementation)
   - **Topic ID**: `ground_rules`
   - **Summary**: "5 boundaries discussed and agreed"
   - **Score Display**: "+20 points"
   - **Status**: "Updated 3 days ago" or "Needs discussion"
   - **Detail Level**: Number of rules configured, last update time
   - **Navigation**: Routes to future `GroundRulesScreen`

7. **Intimacy Preferences Topic** (Future Implementation)
   - **Topic ID**: `intimacy_preferences`
   - **Summary**: "Preferences shared and confirmed"
   - **Score Display**: "+10 points"
   - **Status**: "Configured" or "Needs setup"
   - **Detail Level**: Configuration completion status
   - **Navigation**: Routes to future preferences configuration screen

#### Topic Configuration Data Model
```dart
class ConsentTopicConfig {
  final String topicId;
  final int partnerId;
  final Map<String, dynamic> configData;
  final String summary;
  final DateTime? completedAt;
  final int scoreContribution;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Extensible validation
  bool isValid() => true; // Override in specific implementations
  bool needsRefresh() => false; // Override for time-sensitive topics
}
```

### Future Feature Framework

#### Partner Sharing and Biometric Confirmation (Future Implementation)
- **Configuration Sharing**: Send consent configurations to partner for review
- **Mutual Review**: Both partners can review and approve configurations
- **Biometric Confirmation**: Both partners provide biometric confirmation of consent configurations
- **Shared Dashboard**: Joint view of consent configurations and relationship progress
- **Architecture Preparation**: Design current system to support future sharing features

## Technical Requirements

### Enhanced Database Schema

#### Extended Partners Table
```sql
-- Add relationship milestone tracking to existing partners table
ALTER TABLE partners ADD COLUMN first_kiss_date DATE;
ALTER TABLE partners ADD COLUMN kissaversary_celebration_enabled BOOLEAN DEFAULT 1;
ALTER TABLE partners ADD COLUMN milestone_notifications_enabled BOOLEAN DEFAULT 1;
ALTER TABLE partners ADD COLUMN total_sessions INTEGER DEFAULT 0;
ALTER TABLE partners ADD COLUMN best_score INTEGER;
ALTER TABLE partners ADD COLUMN average_score REAL;
```

#### Partner Consent Configurations Table
```sql
CREATE TABLE partner_consent_configs (
  config_id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT NOT NULL,
  partner_id INTEGER NOT NULL,
  topic_id TEXT NOT NULL, -- Extensible topic identifier (e.g., 'birth_control', 'std_talk', 'ground_rules', 'intimacy_preferences')
  config_data TEXT NOT NULL, -- JSON data specific to each topic type
  config_summary TEXT, -- Human readable summary for display
  completed_at TIMESTAMP,
  score_contribution INTEGER,
  version INTEGER DEFAULT 1, -- For tracking configuration changes over time
  topic_version TEXT DEFAULT '1.0', -- Schema version for this specific topic type
  refresh_interval_days INTEGER, -- How often this topic should be revisited (NULL = never expires)
  is_required BOOLEAN DEFAULT 0, -- Whether this topic is required for the current consent mode
  display_order INTEGER DEFAULT 100, -- Order for displaying topics in UI
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (partner_id) REFERENCES partners(partner_id),
  UNIQUE(user_id, partner_id, topic_id)
);
```

#### Topic Registry Configuration Table
```sql
CREATE TABLE consent_topic_registry (
  topic_id TEXT PRIMARY KEY,
  display_name TEXT NOT NULL,
  description TEXT,
  icon_name TEXT, -- Icon identifier for UI
  topic_type TEXT NOT NULL, -- 'configuration', 'discussion', 'practice', 'toggle', 'custom'
  default_display_order INTEGER NOT NULL,
  schema_version TEXT DEFAULT '1.0',
  min_app_version TEXT, -- Minimum app version required for this topic
  max_score_contribution INTEGER DEFAULT 0,
  refresh_interval_days INTEGER, -- Default refresh interval
  is_enabled BOOLEAN DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Initialize with current topics
INSERT INTO consent_topic_registry (topic_id, display_name, topic_type, default_display_order, max_score_contribution, refresh_interval_days) VALUES
('birth_control', 'Birth Control', 'configuration', 10, 25, NULL),
('std_talk', 'STD Discussion', 'discussion', 20, 15, 90),
('recording_consent', 'Recording Permissions', 'configuration', 30, 5, NULL),
('safeword_practice', 'Safeword Practice', 'practice', 40, 3, 30),
('practice_mode', 'Practice Mode', 'toggle', 50, 0, NULL);

-- Future topics can be added dynamically
-- ('ground_rules', 'Ground Rules', 'discussion', 15, 20, 180),
-- ('intimacy_preferences', 'Intimacy Preferences', 'configuration', 25, 10, NULL);
```

#### Relationship Milestones Table
```sql
CREATE TABLE relationship_milestones (
  milestone_id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id TEXT NOT NULL,
  partner_id INTEGER NOT NULL,
  milestone_type TEXT NOT NULL, -- RelationshipMilestone enum values
  milestone_date DATE NOT NULL,
  achieved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  celebrated BOOLEAN DEFAULT 0,
  celebration_data TEXT, -- JSON for celebration details
  FOREIGN KEY (partner_id) REFERENCES partners(partner_id),
  UNIQUE(user_id, partner_id, milestone_type, milestone_date)
);
```

#### Session Configuration Snapshots
```sql
-- Extend existing consent_sessions table
ALTER TABLE consent_sessions ADD COLUMN partner_config_snapshot TEXT; -- JSON of all configurations at session start
ALTER TABLE consent_sessions ADD COLUMN partner_id INTEGER REFERENCES partners(partner_id);
ALTER TABLE consent_sessions ADD COLUMN relationship_duration_days INTEGER;
ALTER TABLE consent_sessions ADD COLUMN session_number_with_partner INTEGER; -- Incremental session count with this partner
```

### Extensible Configuration Management Service

```dart
class PartnerConsentConfigService {
  /// Load all configurations for current partner
  Future<Map<String, ConsentTopicConfig>> loadConfigsForPartner(int partnerId);
  
  /// Load configuration for specific topic
  Future<ConsentTopicConfig?> loadTopicConfig(int partnerId, String topicId);
  
  /// Save individual configuration with automatic summary generation
  Future<void> saveTopicConfig(ConsentTopicConfig config);
  
  /// Clear all configurations when partner changes
  Future<void> clearConfigsForPartner(int partnerId);
  
  /// Clear specific topic configuration
  Future<void> clearTopicConfig(int partnerId, String topicId);
  
  /// Create configuration snapshot for session
  Future<String> createConfigSnapshot(int partnerId);
  
  /// Restore configurations from historical snapshot
  Future<Map<String, ConsentTopicConfig>> loadConfigsFromSnapshot(String snapshot);
  
  /// Check which configurations need refresh
  Future<List<String>> getTopicsNeedingRefresh(int partnerId);
  
  /// Get topics available for specific consent mode
  Future<List<String>> getAvailableTopics(String consentMode);
}

class ConsentTopicRegistryService {
  /// Register a new topic type (for app updates)
  Future<void> registerTopic(ConsentTopicDefinition definition);
  
  /// Get all available topic types
  Future<List<ConsentTopicDefinition>> getAllTopicTypes();
  
  /// Get topic definition by ID
  Future<ConsentTopicDefinition?> getTopicDefinition(String topicId);
  
  /// Check if topic is available in current app version
  bool isTopicAvailable(String topicId, String appVersion);
  
  /// Update topic registry from server (for dynamic topic additions)
  Future<void> updateTopicRegistry();
}

class ConsentTopicDefinition {
  final String topicId;
  final String displayName;
  final String description;
  final String iconName;
  final ConsentTopicType topicType;
  final int defaultDisplayOrder;
  final String schemaVersion;
  final String minAppVersion;
  final int maxScoreContribution;
  final int? refreshIntervalDays;
  final bool isEnabled;
  
  // Factory method to create topic implementation
  ConsentTopic createImplementation();
}
```

### Milestone Management Service

```dart
class RelationshipMilestoneService {
  /// Check for new milestones based on current date and relationship data
  Future<List<RelationshipMilestone>> checkForNewMilestones(int partnerId);
  
  /// Record milestone achievement
  Future<void> achieveMilestone(int partnerId, RelationshipMilestone milestone);
  
  /// Get upcoming milestones for display
  Future<List<RelationshipMilestone>> getUpcomingMilestones(int partnerId);
  
  /// Calculate relationship duration
  Duration calculateRelationshipDuration(DateTime firstKissDate);
  
  /// Get kissaversary celebration dates
  List<DateTime> getKissaversaryDates(DateTime firstKissDate);
}
```

### Partner Change Management

#### Partner Name Change Handler
```dart
class PartnerChangeHandler {
  /// Handle partner name change with confirmation flow
  Future<bool> handlePartnerNameChange(
    BuildContext context,
    String oldPartnerName,
    String newPartnerName,
  ) async {
    // Show confirmation dialog
    final confirmed = await _showPartnerChangeConfirmation(context, oldPartnerName, newPartnerName);
    if (!confirmed) return false;
    
    // Collect first kiss date
    final firstKissDate = await _collectFirstKissDate(context);
    
    // Execute partner transition
    await _executePartnerTransition(newPartnerName, firstKissDate);
    
    return true;
  }
  
  Future<bool> _showPartnerChangeConfirmation(BuildContext context, String oldName, String newName);
  Future<DateTime?> _collectFirstKissDate(BuildContext context);
  Future<void> _executePartnerTransition(String partnerName, DateTime? firstKissDate);
}
```

### Extensible Topic Implementation Examples

#### Adding a New Ground Rules Topic
```dart
class GroundRulesTopic extends ConsentTopic {
  @override
  String get topicId => 'ground_rules';
  
  @override
  String get displayName => 'Ground Rules';
  
  @override
  IconData get icon => Icons.rule;
  
  @override
  ConsentTopicType get topicType => ConsentTopicType.discussion;
  
  @override
  int get displayOrder => 15;
  
  @override
  Future<ConsentTopicConfig?> loadConfig(int partnerId) async {
    final service = GetIt.instance<PartnerConsentConfigService>();
    return await service.loadTopicConfig(partnerId, topicId);
  }
  
  @override
  Future<void> saveConfig(int partnerId, ConsentTopicConfig config) async {
    final service = GetIt.instance<PartnerConsentConfigService>();
    await service.saveTopicConfig(config);
  }
  
  @override
  Future<ConsentTopicConfig?> navigateToConfiguration(
    BuildContext context, 
    ConsentTopicConfig? currentConfig,
  ) async {
    // Navigate to GroundRulesScreen when implemented
    final result = await Navigator.of(context).pushNamed(
      '/groundRules',
      arguments: {
        'currentConfig': currentConfig,
        'partnerId': currentConfig?.partnerId,
        'consentMode': 'Complete Consent', // or get from context
      },
    );
    
    return result as ConsentTopicConfig?;
  }
  
  @override
  String generateSummary(ConsentTopicConfig config) {
    final rules = config.configData['rules'] as List? ?? [];
    final agreementTimestamp = config.configData['agreedAt'];
    
    if (rules.isEmpty) return 'No rules configured';
    
    return '${rules.length} boundaries discussed and agreed';
  }
  
  @override
  int calculateScoreContribution(ConsentTopicConfig config) {
    final rules = config.configData['rules'] as List? ?? [];
    // 4 points per rule, max 20 points for 5+ rules
    return (rules.length * 4).clamp(0, 20);
  }
  
  @override
  bool isRequired(String consentMode) {
    return consentMode == 'Complete Consent' || consentMode == 'Healthy Consent';
  }
  
  @override
  bool isConfigurationValid(ConsentTopicConfig config) {
    final rules = config.configData['rules'] as List? ?? [];
    final agreedAt = config.configData['agreedAt'];
    return rules.isNotEmpty && agreedAt != null;
  }
  
  @override
  Duration? getRefreshInterval() {
    return Duration(days: 180); // Refresh ground rules every 6 months
  }
}
```

#### ConsentSettingsScreen with Dynamic Topic Loading
```dart
class _ConsentSettingsScreenState extends State<ConsentSettingsScreen> {
  List<ConsentTopic> availableTopics = [];
  Map<String, ConsentTopicConfig> partnerConfigs = {};
  
  @override
  void initState() {
    super.initState();
    _initializeTopics();
  }
  
  Future<void> _initializeTopics() async {
    // Register all available topics
    _registerBuiltInTopics();
    
    // Load topics appropriate for current consent mode
    availableTopics = ConsentTopicRegistry.getTopicsForMode(widget.consentMode);
    
    // Check for any topics that need refresh
    if (currentPartner != null) {
      final configService = context.read<PartnerConsentConfigService>();
      final topicsNeedingRefresh = await configService.getTopicsNeedingRefresh(currentPartner!.partnerId);
      
      // Mark topics that need refresh
      for (final topic in availableTopics) {
        if (topicsNeedingRefresh.contains(topic.topicId)) {
          // Handle refresh indication in UI
        }
      }
    }
  }
  
  void _registerBuiltInTopics() {
    // Current topics
    ConsentTopicRegistry.registerTopic(BirthControlTopic());
    ConsentTopicRegistry.registerTopic(STDTalkTopic());
    ConsentTopicRegistry.registerTopic(RecordingConsentTopic());
    ConsentTopicRegistry.registerTopic(SafewordPracticeTopic());
    ConsentTopicRegistry.registerTopic(PracticeModeTopic());
    
    // Future topics - can be added in app updates without changing core screen logic
    ConsentTopicRegistry.registerTopic(GroundRulesTopic());
    // ConsentTopicRegistry.registerTopic(IntimacyPreferencesTopic());
    // ConsentTopicRegistry.registerTopic(FetishDiscussionTopic());
    // ConsentTopicRegistry.registerTopic(EmergencyContactsTopic());
  }
  
  Widget _buildTopicsList() {
    return ListView.builder(
      itemCount: availableTopics.length,
      itemBuilder: (context, index) {
        final topic = availableTopics[index];
        final config = partnerConfigs[topic.topicId];
        
        return ConsentTopicCard(
          topic: topic,
          config: config,
          onTap: () => _configureTopic(topic),
        );
      },
    );
  }
}
```

## User Interface Design Requirements

### Enhanced Header Design with Relationship Context

#### Relationship Header Layout
```
┌─────────────────────────────────────────────────────┐
│                You and [Sarah ✏️]                   │
│                                                     │
│  👫 Together 127 days • 12 sessions • Next: 6mo ❤️  │
│                                                     │
│        Current Consent Score: 103/110 (A+)         │
└─────────────────────────────────────────────────────┘
```

#### Milestone Integration
- **Kissaversary Countdown**: "Next milestone: 6 month kissaversary in 3 days ❤️"
- **Achievement Badges**: Small badges for recent milestones
- **Relationship Stats**: Days together, session count, best score achieved
- **Visual Celebration**: Special styling for milestone days

### Configuration Display with Moderate Detail

#### Topic Configuration Cards
```
┌─────────────────────────────────────────────────────┐
│  ┌───────┐ Birth Control                ✓ +23 pts   │
│  │   ✓   │ Hormonal IUD + Condoms (Age 28)          │
│  │ [98%] │ Configured 3 days ago                    │
│  └───────┘                           [Review/Edit]  │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│  ┌───────┐ STD Discussion             ○ +15 pts     │
│  │   ○   │ Not completed with Sarah                 │
│  │ [+15] │ Ready to discuss                         │
│  └───────┘                              [Start]     │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│  ┌───────┐ Recording Permissions       ✓ +5 pts     │
│  │   ✓   │ Both parties consented (CA two-party)    │
│  │ [OK]  │ Configured 1 week ago                    │
│  └───────┘                           [Review/Edit]  │
└─────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────┐
│  ┌───────┐ Safeword Practice          ○ +3 pts      │
│  │   ○   │ 2+ safewords needed                      │
│  │ [+3]  │ Last practiced 1 week ago                │
│  └───────┘                              [Practice]  │
└─────────────────────────────────────────────────────┘
```

### Partner Change Confirmation Dialog

#### Partner Change Warning Dialog
```
┌─────────────────────────────────────────────────────┐
│                   Change Partner?                   │
│                                                     │
│  Changing your partner's name will reset all your  │
│  Consent Settings. You'll need to reconfigure:     │
│                                                     │
│  • Birth Control preferences                       │
│  • STD discussion status                           │
│  • Recording permissions                           │
│  • Safeword practice completion                    │
│                                                     │
│  This action cannot be undone.                     │
│                                                     │
│                [Cancel]  [Confirm Change]           │
└─────────────────────────────────────────────────────┘
```

#### First Kiss Date Collection Dialog
```
┌─────────────────────────────────────────────────────┐
│                When was your first kiss?            │
│                                                     │
│  This helps us celebrate your kissaversary and     │
│  track relationship milestones together.           │
│                                                     │
│  ○ We've already kissed    [Date Picker: Past]     │
│  ○ We haven't kissed yet   [Date Picker: Future]   │
│  ○ Skip for now           (No milestone tracking)  │
│                                                     │
│                    [Cancel]  [Continue]             │
└─────────────────────────────────────────────────────┘
```

### Milestone Celebration Integration

#### Milestone Notification
```
┌─────────────────────────────────────────────────────┐
│                  🎉 Milestone! 🎉                   │
│                                                     │
│              3 Month Kissaversary!                  │
│                                                     │
│   You and Sarah have been together for 3 months    │
│   since your first kiss on March 15th.             │
│                                                     │
│         Your consent journey continues to           │
│              grow stronger together!                │
│                                                     │
│                   [Continue]                        │
└─────────────────────────────────────────────────────┘
```

## Implementation Plan

### Phase 1: Core Partner Management and Configuration Storage (Week 1-2)
1. **Enhanced Database Schema**
   - Extend partners table with first kiss date and milestone fields
   - Create partner_consent_configs table
   - Create relationship_milestones table
   - Implement database migrations

2. **Basic Partner Header and Name Editing**
   - Create editable partner header
   - Implement partner name change detection
   - Basic confirmation dialog for partner changes
   - Partner transition core logic

3. **Configuration Service Foundation**
   - Implement PartnerConsentConfigService
   - Basic configuration loading and saving
   - Partner-specific configuration isolation

### Phase 2: Configuration Persistence and Topic Integration (Week 3-4)
1. **Topic Persistence Implementation**
   - Birth Control configuration storage and restoration
   - STD Talk completion tracking per partner
   - Recording consent per-partner storage
   - Safeword practice completion tracking

2. **Configuration Summary Generation**
   - Implement human-readable configuration summaries
   - Moderate detail level display logic
   - Configuration status indicators

3. **Session Configuration Snapshots**
   - Capture configuration state at session start
   - Link historical sessions to configuration snapshots
   - Historical configuration access from consent history

### Phase 3: Relationship Milestones and Celebrations (Week 5-6)
1. **Milestone Tracking System**
   - Implement RelationshipMilestoneService
   - Kissaversary calculation and tracking
   - Session count and relationship duration tracking

2. **First Kiss Date Collection**
   - Enhanced partner change flow with first kiss date
   - Date picker implementation for past/future dates
   - Skip option for users who prefer not to track

3. **Milestone Celebrations**
   - Milestone achievement detection
   - Celebration notifications and displays
   - Integration with header and session start

### Phase 4: UI Polish and Advanced Features (Week 7-8)
1. **Enhanced User Interface**
   - Polished relationship header with milestone integration
   - Refined configuration cards with appropriate detail
   - Milestone celebration animations and styling

2. **Advanced Partner Management**
   - Partner statistics and relationship progression display
   - Score history and trends with specific partners
   - Relationship timeline and milestone history

3. **Future Feature Architecture**
   - Design hooks for partner sharing features
   - Biometric confirmation architecture preparation
   - Mutual review system foundation

## Success Criteria and Acceptance Criteria

### Functional Acceptance Criteria
- [ ] Partner name editable in header, changes trigger confirmation flow
- [ ] Partner change confirmation includes first kiss date collection
- [ ] All consent configurations automatically persist per partner
- [ ] Configurations completely reset when partner confirmed changed
- [ ] Previously configured topics auto-restore when returning to same partner
- [ ] Historical consent sessions link to configuration snapshots from that time

### Relationship Features Acceptance Criteria
- [ ] Kissaversary tracking works based on first kiss date
- [ ] Monthly milestones celebrated for first 6 months
- [ ] Annual milestones celebrated after 6 months
- [ ] Session count and relationship duration tracked per partner
- [ ] Milestone celebrations integrate smoothly with user flow

### Data Management Acceptance Criteria
- [ ] Partner configurations retained as long as consent sessions exist
- [ ] Configuration snapshots captured at every session start
- [ ] Historical session configurations accessible from consent history
- [ ] Complete data isolation between different partners
- [ ] Partner transition is atomic and complete

### User Experience Acceptance Criteria
- [ ] Partner change requires clear, intentional confirmation
- [ ] Configuration summaries provide appropriate detail without overwhelming
- [ ] Relationship context enhances rather than complicates consent preparation
- [ ] Milestone celebrations feel rewarding and relationship-affirming
- [ ] Return experience with same partner feels personalized and efficient

## Open Questions and Resolved Decisions

### Resolved Decisions
✅ **Partner Sharing**: Future implementation will include configuration sharing with partners
✅ **Data Retention**: Configurations retained as long as consent sessions exist for user
✅ **Partner Selection**: Always involves entering/editing name in header
✅ **Partner Change**: Confirmation dialog required with settings reset warning
✅ **First Kiss Tracking**: Collected during partner change for kissaversary calculations
✅ **Configuration Detail**: Moderate detail level, no anonymous comparisons
✅ **Milestone Recognition**: Kissaversary monthly for 6 months, then annually
✅ **Migration Strategy**: Not needed - no existing users

### Technical Decisions Needed
1. **Milestone Notification Timing**: Should milestone celebrations happen at session start, app launch, or specific times?
2. **Configuration Versioning**: How should we handle configuration schema changes over time?
3. **Performance Optimization**: What caching strategies for partner configurations and milestone calculations?
4. **Backup Strategy**: Should users be able to export/import partner configurations?

### Future Feature Decisions Needed
1. **Sharing Implementation**: What level of partner verification required for configuration sharing?
2. **Biometric Integration**: Which biometric methods for mutual confirmation?
3. **Privacy Controls**: What granular privacy controls for shared configurations?
4. **Multi-Device Sync**: How should partner configurations sync across user's devices?

---

*This PRD represents the complete specification for the relationship-focused ConsentSettingsScreen feature. The partner-persistent model with milestone tracking transforms consent preparation into a relationship-building journey that grows more valuable and personalized over time while maintaining complete privacy and security between different relationships.*