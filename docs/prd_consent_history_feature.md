# Product Requirements Document: Consent History Feature

## 1. Executive Summary

### 1.1 Overview
The Consent History feature provides users with a comprehensive view of their consent session data organized by partner relationships and chronological patterns. This feature enables users to track consent communication patterns, review session outcomes, and maintain personal records while respecting privacy through automatic data purging.

### 1.2 Goals
- **Primary**: Enable users to review and analyze their consent session history for personal growth and relationship insights
- **Secondary**: Provide data visualization for consent communication patterns and trends
- **Tertiary**: Maintain user privacy through configurable data retention policies

### 1.3 Success Metrics
- User engagement with history screen (weekly active users viewing history)
- Session completion rate improvement after users review their history
- User retention of data beyond 6-month default purge period
- Positive user feedback on consent communication insights

## 2. Background & Context

### 2.1 Current State
The Steady Yes app currently captures comprehensive consent session data but lacks a unified interface for users to review their historical patterns and growth. Users can view individual session summaries but cannot easily track trends across multiple sessions or relationships.

### 2.2 Existing Infrastructure
The following components provide the foundation for this feature:

- **SessionSummaryScreen** (`lib/presentation/screens/session_summary/session_summary_screen.dart`): Captures session ratings, safeword events, elapsed time, and stores `userRatedFinalScore` and `partnerRatedFinalScore`
- **AfternoonAfterScreen** (`lib/presentation/screens/consent/afternoon_after/afternoon_after_screen.dart`): Collects follow-up feedback about consent strength, pressure, and repeatability
- **SeverityScreen** (`lib/presentation/screens/consent/severity_screen.dart`): Allows users to specify follow-up actions after consent violations
- **ConsentSessionCubit**: Manages session state and provides `loadSessionHistory()` and `getConsentSessionsByUserId()`
- **Database Layer**: Stores `ConsentSession` records with comprehensive session metadata

### 2.3 User Needs
- **Relationship Tracking**: Users want to see consent patterns within specific relationships
- **Personal Growth**: Users want to track improvement in consent communication over time
- **Privacy Control**: Users need control over data retention and purging
- **Pattern Recognition**: Users benefit from visualizing trends and identifying areas for improvement

## 3. User Stories & Use Cases

### 3.1 Primary User Stories
1. **As a user**, I want to view my consent session history organized by partner so I can track relationship-specific patterns
2. **As a user**, I want to see visual trends of my consent scores over time so I can identify improvement areas
3. **As a user**, I want to review specific session details including safeword events and follow-up feedback
4. **As a user**, I want control over how long my data is retained for privacy reasons
5. **As a user**, I want to compare consent patterns across different relationships

### 3.2 Use Cases
- **Daily Review**: User checks recent sessions for reflection and learning
- **Relationship Assessment**: User reviews patterns before important conversations with partner
- **Personal Growth Tracking**: User monitors improvement in consent communication skills
- **Privacy Management**: User adjusts data retention settings based on comfort level

## 4. Functional Requirements

### 4.1 History Screen Organization

#### 4.1.1 Navigation
- Accessed through the existing "Progress & History" tab (currently `HistoryHerstoryHomeScreen`)
- Maintains consistent navigation patterns with existing app structure

#### 4.1.2 Session Grouping
- **Partner Grouping**: Sessions grouped by linked partner relationship
  - Each partner group displays as an expandable folder
  - Folder shows date range: "Jan–Mar 2024" format
  - Session count indicator on folder
- **Standalone Sessions**: Sessions without linked partners appear as individual entries
- **Chronological Ordering**: Most recent sessions/groups appear first

#### 4.1.3 Folder Contents
- Sessions listed chronologically within each partner folder
- Each session shows:
  - Date and start time
  - Session duration
  - Final consent score (color-coded: green ≥150, yellow 100-149, red <100)
  - Session mode (Fast Bystander, Complete Consent, Healthy Consent)
  - Optional user notes preview

### 4.2 Session Detail View

#### 4.2.1 Core Session Data
- **Scores Display**:
  - `userRatedFinalScore` and `partnerRatedFinalScore` with visual indicators
  - `timeWeightedScore` with explanation of calculation
  - `sessionFinalScore` from real-time consent tracking
- **Session Metadata**:
  - Start/end time and duration
  - Consent mode and practice mode status
  - Location information (if available)
  - Session notes

#### 4.2.2 Safeword Events
- Chronological list of all safeword events from `SafewordEvents` table
- Each event shows:
  - Timestamp and timepoint within session
  - Safeword used
  - Score before/after event
  - Safeword type classification (positive, yellow, red)

#### 4.2.3 Follow-up Data
- **Afternoon After Feedback** (if available):
  - Consent strength rating
  - Pressure assessment
  - Respect level
  - Repeatability preference
- **Violation Reporting** (if applicable):
  - Severity assessment from `SeverityScreen`
  - Follow-up actions taken
  - Resolution status

#### 4.2.4 Conflict Recordings
- List of conflict recordings with human-readable names
- Audio playback controls (with appropriate warnings)
- Recording metadata (duration, file size)

### 4.3 Data Visualization & Analytics

#### 4.3.1 Individual Relationship Trends
- **Score Trend Charts**: Line graphs showing score progression over time
  - Separate lines for user and partner ratings
  - Time-weighted scores overlay
  - Interactive data points showing session details
- **Safeword Pattern Analysis**:
  - Frequency of different safeword types
  - Improvement in positive vs. negative safeword usage
- **Session Quality Metrics**:
  - Average session duration
  - Consistency in consent scores
  - Follow-up feedback trends

#### 4.3.2 Cross-Relationship Analytics
- **Comparative Analysis**:
  - Average scores across different partners
  - Consent communication improvement over time
  - Pattern recognition across relationships
- **Personal Growth Indicators**:
  - Overall trend in consent communication
  - Reduction in conflict incidents
  - Improvement in session outcomes

### 4.4 Privacy & Data Management

#### 4.4.1 Configurable Data Retention Policy
- **Retention Slider Interface**: User-configurable retention period with preset options:
  - **"Delete after reading"**: Sessions automatically deleted after viewing session summary
  - **"Delete after 24 hours"**: Data purged one day after session completion
  - **"Delete after 1 week"**: Weekly automatic purging cycle
  - **"Delete after 1 month"**: Monthly purging for short-term tracking
  - **"Delete after 3 months"**: Quarterly retention for pattern analysis
  - **"Delete after 6 months"**: Default setting for comprehensive history tracking
  - **"Extended retention"**: 12+ months with explicit privacy acknowledgment
  - **"Indefinite retention"**: No automatic purging with strong privacy warnings

- **Granular Retention Control**: Different retention periods for different data types:
  - **Session metadata**: Core session data (scores, duration, mode)
  - **Safeword events**: Detailed event logs and timelines
  - **Audio recordings**: Conflict recordings with separate retention controls
  - **Follow-up data**: Afternoon After and Severity Screen responses
  - **Analytics data**: Aggregated trends and pattern data

- **Smart Retention Suggestions**: 
  - App recommends retention periods based on user behavior patterns
  - Warnings for very short retention that may limit learning opportunities
  - Suggestions for longer retention when patterns show improvement trends

#### 4.4.2 Advanced Privacy Settings
- **Retention Override Hierarchy**: 
  - Global default setting applies to all new sessions
  - Per-partner relationship retention overrides
  - Individual session retention overrides for sensitive sessions
  
- **Data Type Exclusions**: Granular control over what data to retain:
  - Option to exclude audio recordings from retention
  - Choice to retain only aggregated analytics vs. detailed session data
  - Separate controls for partner-identifying information

- **Export Before Purge**: 
  - Automatic export warnings before data deletion
  - Export to encrypted PDF or JSON formats
  - Option to export anonymized data for personal research

- **Secure Deletion Protocols**:
  - Cryptographically secure data wiping
  - Multi-step confirmation for manual deletions
  - Irreversible deletion warnings with clear consequences

#### 4.4.3 Retention Policy Interface Design
- **Visual Slider Component**:
  - Intuitive slider with labeled retention periods
  - Visual indicators showing privacy risk levels (green to red gradient)
  - Real-time preview of how much historical data would be retained
  
- **Retention Impact Visualization**:
  - Chart showing how different retention periods affect trend analysis
  - Examples of insights available at different retention levels
  - Privacy vs. functionality trade-off visualization

- **Contextual Guidance**:
  - In-app explanations of why longer retention enables better insights
  - Privacy education about data risks and mitigation strategies
  - Recommendations based on user's consent communication goals

## 5. Technical Requirements

### 5.1 Data Model Extensions

#### 5.1.1 Required Database Changes
- **Partner Linkage**: Add `partner_id` field to `ConsentSessions` table
- **Additional Metadata**: Ensure all follow-up data is properly stored
- **Configurable Data Retention**: Enhanced retention control fields:
  - `retention_policy` (enum): Global user retention preference
  - `session_retention_override` (enum): Per-session retention override
  - `partner_retention_override` (enum): Per-partner relationship override
  - `scheduled_purge_date` (datetime): Calculated deletion date
  - `data_type_retention_flags` (JSON): Granular data type retention settings
  - `retention_warnings_acknowledged` (boolean): User privacy acknowledgments
- **Privacy Control Flags**: Enhanced privacy preference tracking

#### 5.1.2 New Database Tables (if needed)
```sql
-- Partner relationships
CREATE TABLE IF NOT EXISTS partner_relationships (
  relationship_id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  partner_identifier TEXT NOT NULL,
  relationship_name TEXT,
  retention_override TEXT, -- Retention policy for this relationship
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  is_active BOOLEAN DEFAULT TRUE
);

-- Session follow-up data
CREATE TABLE IF NOT EXISTS session_followup_data (
  followup_id TEXT PRIMARY KEY,
  session_id TEXT NOT NULL,
  afternoon_after_data TEXT, -- JSON blob
  severity_data TEXT, -- JSON blob
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (session_id) REFERENCES consent_sessions(session_id)
);

-- User retention preferences
CREATE TABLE IF NOT EXISTS user_retention_preferences (
  user_id TEXT PRIMARY KEY,
  global_retention_policy TEXT DEFAULT 'delete_after_6_months',
  session_metadata_retention TEXT DEFAULT 'same_as_global',
  safeword_events_retention TEXT DEFAULT 'same_as_global',
  audio_recordings_retention TEXT DEFAULT 'delete_after_1_month',
  followup_data_retention TEXT DEFAULT 'same_as_global',
  analytics_data_retention TEXT DEFAULT 'delete_after_12_months',
  privacy_acknowledgments TEXT, -- JSON array of acknowledged warnings
  last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- Retention policy enum values:
-- 'delete_after_reading', 'delete_after_24_hours', 'delete_after_1_week',
-- 'delete_after_1_month', 'delete_after_3_months', 'delete_after_6_months',
-- 'delete_after_12_months', 'indefinite_retention'
```

### 5.2 Architecture Components

#### 5.2.1 New Cubit/State Management
- **ConsentHistoryCubit**: Manages history screen state
  - `loadHistoryByPartner()`
  - `loadSessionDetail(sessionId)`
  - `updateRetentionSettings()`
  - `purgeHistoryData()`

- **RetentionManagementCubit**: Manages configurable data retention
  - `loadRetentionPreferences()`
  - `updateGlobalRetentionPolicy(RetentionPeriod period)`
  - `updateDataTypeRetention(DataType type, RetentionPeriod period)`
  - `updatePartnerRetentionOverride(partnerId, RetentionPeriod period)`
  - `calculateScheduledPurgeDates()`
  - `executeScheduledPurge()`
  - `validateRetentionSettings()`
  - `acknowledgePrivacyWarnings(List<String> warnings)`

#### 5.2.2 Screen Components
- **ConsentHistoryScreen**: Main history interface
- **SessionDetailScreen**: Individual session details
- **RetentionSettingsScreen**: Configurable data retention controls with slider interface
- **PartnerSessionsScreen**: Sessions for specific partner
- **DataTypeRetentionScreen**: Granular retention settings for different data types
- **PrivacyEducationScreen**: Privacy education and warning acknowledgment

#### 5.2.3 Widget Library
- **SessionScoreWidget**: Reusable score display component
- **SafewordEventWidget**: Safeword event display
- **TrendChartWidget**: Chart component for trend visualization
- **SessionFolderWidget**: Expandable partner session folders
- **RetentionSliderWidget**: Configurable retention period slider with visual indicators
- **DataTypeToggleWidget**: Individual data type retention toggles
- **PrivacyRiskIndicatorWidget**: Visual privacy risk level indicator
- **RetentionImpactVisualizationWidget**: Shows how retention settings affect available insights

### 5.3 Retention System Implementation

#### 5.3.1 Retention Policy Engine
- **Policy Evaluation**: System calculates purge dates based on configurable retention periods
- **Hierarchical Overrides**: Partner-specific and session-specific overrides take precedence over global settings
- **Grace Periods**: Buffer time before actual deletion to allow user intervention
- **Soft Deletion**: Initial marking for deletion with recovery window before permanent removal

#### 5.3.2 Automated Purging System
- **Background Service**: Daily evaluation of scheduled purge dates
- **Notification System**: Warnings before data deletion with export options
- **Partial Purging**: Ability to purge specific data types while retaining others
- **Audit Trail**: Logging of all deletion activities for compliance

#### 5.3.3 Data Migration & Recovery
- **Export Functionality**: Secure export before deletion in multiple formats
- **Recovery Window**: 7-day recovery period for accidentally deleted data
- **Anonymization Options**: Convert sensitive data to anonymized analytics before deletion

### 5.4 Performance Requirements
- **Pagination**: Load history in chunks of 50 sessions
- **Lazy Loading**: Load session details only when accessed
- **Caching**: Cache frequently accessed data and retention calculations
- **Background Purging**: Automatic purging runs in background without UI impact
- **Real-time Retention Calculation**: Immediate updates to purge dates when settings change

## 6. Non-Functional Requirements

### 6.1 Security & Privacy
- **Authentication**: Maintain biometric and PIN authentication gates
- **Data Encryption**: All historical data remains encrypted at rest
- **Secure Deletion**: Cryptographically secure data purging
- **Access Logging**: Log access to sensitive historical data

### 6.2 Performance & Scalability
- **Response Time**: History screen loads within 2 seconds
- **Smooth Scrolling**: Maintain 60fps during list scrolling
- **Memory Management**: Efficient handling of large datasets
- **Offline Access**: Core functionality works without network

### 6.3 Usability & Accessibility
- **Intuitive Navigation**: Clear information hierarchy
- **Accessibility**: Screen reader support and high contrast modes
- **Responsive Design**: Adapts to different screen sizes
- **Consistent UI**: Follows existing app design patterns

## 7. Implementation Plan

### 7.1 Phase 1: Core Infrastructure & Retention System (Sprint 1-3)
- **Database Schema Updates**:
  - Add retention-related fields to existing tables
  - Create user_retention_preferences table
  - Update partner_relationships table with retention overrides
- **Basic Retention Management**:
  - Implement RetentionManagementCubit
  - Create retention policy evaluation engine
  - Build retention slider widget with preset options
- **Core History Features**:
  - Basic ConsentHistoryCubit implementation
  - Simple history list view with retention indicators
  - Session detail screen foundation

### 7.2 Phase 2: Advanced Retention & UI Features (Sprint 4-6)
- **Configurable Retention Interface**:
  - RetentionSettingsScreen with slider interface
  - DataTypeRetentionScreen for granular control
  - Privacy education and warning systems
  - Real-time retention impact visualization
- **Enhanced History Features**:
  - Partner grouping and folder structure
  - Data visualization components
  - Advanced filtering and search capabilities
- **Automated Purging System**:
  - Background purging service implementation
  - Notification system for pending deletions
  - Export functionality before data purging

### 7.3 Phase 3: Analytics, Recovery & Polish (Sprint 7-9)
- **Advanced Analytics**:
  - Trend analysis and charts with retention-aware data
  - Cross-relationship comparisons
  - Smart retention suggestions based on usage patterns
- **Data Recovery & Migration**:
  - Soft deletion with recovery window
  - Data export in multiple formats
  - Anonymization options for sensitive data
- **Performance & Polish**:
  - Performance optimizations for large datasets
  - User testing and UX refinements
  - Comprehensive retention policy testing

### 7.4 Phase 4: Advanced Features & Compliance (Sprint 10-12)
- **Enhanced Privacy Controls**:
  - Partner-specific retention overrides
  - Individual session retention controls
  - Advanced privacy risk assessment
- **Compliance & Audit**:
  - Audit trail for all retention activities
  - Compliance reporting features
  - Legal jurisdiction-specific retention requirements
- **User Education & Adoption**:
  - In-app tutorials for retention configuration
  - Onboarding flow for retention preferences
  - Analytics on retention setting effectiveness

## 8. Open Questions & Decisions Needed

### 8.1 Data Model Questions
- **Partner Identification**: How should partners be identified and linked to sessions?
  - Option A: Partner profiles with persistent IDs
  - Option B: Anonymous partner identifiers
  - Option C: User-defined relationship names

- **Follow-up Data Storage**: Are `AfternoonAfterScreen` and `SeverityScreen` data currently persisted?
  - If not, what storage strategy should be used?
  - Should this data be included in the main sessions table or separate tables?

### 8.2 Privacy & Legal Questions
- **Data Retention Compliance**: What are the legal requirements for data retention in different jurisdictions?
- **User Consent**: Do we need explicit consent for extended data retention beyond 6 months?
- **Partner Privacy**: How do we handle privacy when data involves multiple parties?
- **Configurable Retention Legal Implications**: 
  - Are there minimum retention periods required by law in any jurisdictions?
  - How do we handle "delete after reading" for legally required audit trails?
  - What privacy warnings are legally required for different retention periods?
- **Right to Deletion**: How do we balance user's right to delete data with partner's privacy rights?
- **Cross-Border Data Retention**: How do retention policies differ across international jurisdictions?

### 8.3 UX Design Questions
- **Information Density**: How much detail should be shown in list views vs. detail views?
- **Chart Types**: What visualization types are most helpful for users?
- **Notification Strategy**: Should users be notified before data purging?
- **Retention Slider Design**:
  - Should the slider be linear or logarithmic (given the wide range from hours to indefinite)?
  - How should we visually indicate privacy risk levels on the slider?
  - What's the optimal number of preset retention periods to offer?
- **Default Retention Settings**: What should be the default retention period for new users?
- **Retention Impact Communication**: How do we clearly show users what insights they'll lose with shorter retention periods?
- **Recovery UX**: How should the data recovery process work for accidentally deleted data?

### 8.4 Technical Implementation Questions
- **Background Purging Performance**: How do we ensure automated purging doesn't impact app performance?
- **Retention Calculation Efficiency**: How do we efficiently calculate and update purge dates for large datasets?
- **Data Export Formats**: What formats should be supported for data export before deletion?
- **Partial Data Deletion**: How do we handle cases where some data types are deleted while others are retained?
- **Retention Override Conflicts**: How do we resolve conflicts between global, partner, and session-specific retention settings?

## 9. Future Enhancements

### 9.1 Advanced Analytics
- Machine learning insights into consent communication patterns
- Predictive analysis for relationship health indicators
- Personalized recommendations for improvement

### 9.2 Export & Sharing
- PDF report generation for personal records
- Anonymized data export for research participation
- Integration with health tracking apps

### 9.3 Partner Collaboration
- Shared history views (with mutual consent)
- Joint goal setting for consent communication
- Partner feedback integration

## 10. Appendix

### 10.1 Related Documentation
- `docs/prd_user_consents_feature.md` - User consents system
- `CLAUDE.md` - Development guidelines and architecture
- Database schema documentation in `lib/database/`

### 10.2 Technical References
- Flutter charting libraries evaluation
- Privacy compliance guidelines
- Data retention best practices

---

**Document Status**: Draft  
**Last Updated**: January 2025  
**Next Review**: After technical architecture review  
**Stakeholders**: Product, Engineering, Privacy, Legal