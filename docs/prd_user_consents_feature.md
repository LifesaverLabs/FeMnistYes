# Product Requirements Document: User Consents Feature

## 1. Executive Summary

### 1.1 Purpose
This document outlines the requirements for implementing a comprehensive user consents management feature within the Steady Yes mobile application. The feature will enable users to review, agree to, and manage various legal agreements and commitments including Terms & Conditions, Privacy Policy, Safety Commitment, and other consent-related documents.

### 1.2 Goals
- Ensure legal compliance with consent requirements
- Provide transparent and accessible consent management
- Track and audit consent history
- Enable granular consent controls
- Support consent updates and re-confirmation

## 2. Problem Statement

### 2.1 Current State
Currently, the application lacks a centralized system for managing user consents and agreements. This creates:
- Legal compliance risks
- Inability to track user consent history
- No clear mechanism for updating terms and obtaining re-consent
- Lack of transparency around what users have agreed to

### 2.2 Desired State
A comprehensive consent management system that:
- Clearly presents all required agreements
- Records consent with timestamps and versions
- Allows users to review their consent history
- Supports mandatory and optional consents
- Enables consent withdrawal where legally permitted

## 3. User Stories

### 3.1 New User Onboarding
**As a** new user  
**I want to** review and agree to necessary terms during signup  
**So that** I can access the app while understanding my rights and obligations

### 3.2 Existing User Updates
**As an** existing user  
**I want to** be notified when terms are updated  
**So that** I can review changes and provide updated consent

### 3.3 Consent Management
**As a** user  
**I want to** view and manage my consent history  
**So that** I understand what I've agreed to and can modify optional consents

### 3.4 Legal Compliance
**As a** compliance officer  
**I want to** audit user consent records  
**So that** we can demonstrate regulatory compliance

## 4. Functional Requirements

### 4.1 Consent Types

#### 4.1.1 Mandatory Consents
- **Terms & Conditions**: Core service agreement
- **Privacy Policy**: Data collection and usage policies
- **Age Verification**: Confirmation of minimum age requirement (18+)

#### 4.1.2 Optional Consents
- **Marketing Communications**: Email/push notification preferences
- **Data Sharing**: Partner data sharing agreements
- **Research Participation**: Consent for anonymized data usage
- **Safety Commitment**: Additional safety features and protocols

### 4.2 Consent Presentation

#### 4.2.1 Initial Presentation
- Display during onboarding flow
- Clear, readable formatting
- Version and last updated date visible
- Scroll tracking to ensure full review
- Separate acceptance for each consent type

#### 4.2.2 Updates Presentation
- In-app notification for updated terms
- Highlight changes since last version
- Grace period for review (where applicable)
- Forced re-consent for critical updates

### 4.3 Consent Recording

#### 4.3.1 Data Captured
- User ID
- Consent type
- Document version
- Timestamp (UTC)
- IP address
- Device information
- Acceptance method (checkbox, button, etc.)
- Location (if available)

#### 4.3.2 Storage Requirements

**Dual Storage Architecture**
- **Local Storage (SQLite)**:
  - Primary storage in encrypted SQLite database on device
  - Enables offline consent viewing
  - Fast access for consent checks
  - Encrypted using device-specific keys
  
- **Remote Storage (Steady Yes Server)**:
  - Permanent centralized storage for all consent records
  - Master source of truth for audit and compliance
  - Enables cross-device consent synchronization
  - Required for legal compliance and dispute resolution
  
- **Synchronization**:
  - Real-time sync when online
  - Queue consent actions when offline
  - Conflict resolution: server timestamp takes precedence
  - Retry mechanism for failed syncs
  
- **Additional Requirements**:
  - Immutable audit log on both local and server
  - Retention per legal requirements (minimum 7 years)
  - Regular integrity checks between local and remote

### 4.4 Consent Management Interface

#### 4.4.1 Consent Dashboard
- List all consent types and status
- Show acceptance date and version
- Link to view full agreement text
- Options to update optional consents

#### 4.4.2 History View
- Chronological list of all consent actions
- Filter by consent type
- Export capability for user records

## 5. Technical Requirements

### 5.1 Database Schema

```sql
-- Consent types definition
CREATE TABLE consent_types (
    consent_type_id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    is_mandatory BOOLEAN DEFAULT TRUE,
    category TEXT CHECK (category IN ('LEGAL', 'PRIVACY', 'SAFETY', 'MARKETING', 'RESEARCH')),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Consent documents/versions
CREATE TABLE consent_documents (
    document_id TEXT PRIMARY KEY,
    consent_type_id TEXT NOT NULL,
    version TEXT NOT NULL,
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    summary TEXT,
    effective_date DATETIME NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    requires_re_consent BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (consent_type_id) REFERENCES consent_types(consent_type_id),
    UNIQUE(consent_type_id, version)
);

-- User consent records (Local SQLite)
CREATE TABLE user_consents (
    consent_id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    document_id TEXT NOT NULL,
    action TEXT CHECK (action IN ('ACCEPTED', 'DECLINED', 'WITHDRAWN', 'EXPIRED')),
    timestamp DATETIME NOT NULL,
    ip_address TEXT,
    device_id TEXT,
    device_info TEXT,
    location_lat REAL,
    location_lon REAL,
    method TEXT CHECK (method IN ('CHECKBOX', 'BUTTON', 'SIGNATURE', 'VOICE', 'BIOMETRIC', 'AUTOMATIC')),
    -- Sync-related fields
    server_consent_id TEXT,
    sync_status TEXT DEFAULT 'PENDING' CHECK (sync_status IN ('PENDING', 'SYNCED', 'FAILED')),
    sync_attempts INTEGER DEFAULT 0,
    last_sync_attempt DATETIME,
    sync_error TEXT,
    created_at_local DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (document_id) REFERENCES consent_documents(document_id)
);

-- Consent audit log (immutable, stored both locally and on server)
CREATE TABLE consent_audit_log (
    log_id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT NOT NULL,
    consent_type_id TEXT NOT NULL,
    document_id TEXT NOT NULL,
    action TEXT NOT NULL,
    timestamp DATETIME NOT NULL,
    metadata TEXT,
    hash TEXT NOT NULL, -- SHA-256 hash of record for integrity
    server_log_id TEXT, -- Reference to server-side audit log entry
    sync_status TEXT DEFAULT 'PENDING' CHECK (sync_status IN ('PENDING', 'SYNCED', 'FAILED'))
);

-- Note: Server maintains its own audit log with additional fields:
-- - request_id (for API tracking)
-- - server_timestamp (authoritative time)
-- - client_ip (for security auditing)
-- - api_version (for compatibility tracking)
```

### 5.2 API Endpoints

```yaml
# Get all consent types
GET /api/consents/types
Response: List of consent types with current versions

# Get specific consent document
GET /api/consents/documents/{document_id}
Response: Full consent document with content

# Get user's consent status
GET /api/users/{user_id}/consents
Response: List of all consents with status

# Record consent action
POST /api/users/{user_id}/consents
Body: {
  document_id: string,
  action: string,
  metadata: object
}

# Get consent history
GET /api/users/{user_id}/consents/history
Response: Chronological list of consent actions
```

### 5.3 Data Synchronization

#### 5.3.1 Sync Strategy
```typescript
interface ConsentSyncPayload {
  local_consent_id: string;
  server_consent_id?: string;
  sync_status: 'PENDING' | 'SYNCED' | 'FAILED';
  sync_attempts: number;
  last_sync_attempt?: Date;
  sync_error?: string;
}
```

#### 5.3.2 Sync Process
1. **Immediate Sync** (when online):
   - Record consent locally with `sync_status: 'PENDING'`
   - Send to server via API
   - Update local record with server ID and `sync_status: 'SYNCED'`

2. **Offline Queue**:
   - Store consent locally with `sync_status: 'PENDING'`
   - Add to sync queue
   - Process queue when connection restored

3. **Conflict Resolution**:
   - Server maintains authoritative timestamp
   - Local conflicts logged but server version prevails
   - User notified of any consent discrepancies

#### 5.3.3 Server Backup Requirements
- Real-time replication to backup servers
- Daily encrypted backups to secure cloud storage
- Point-in-time recovery capability
- Geographic redundancy for compliance

### 5.4 Security Requirements

- All consent data encrypted at rest (both local and server)
- TLS 1.3 encryption for all API calls
- Certificate pinning for server communication
- Audit log integrity verification using cryptographic hashes
- Role-based access control for consent records
- Compliance with GDPR, CCPA requirements
- Regular security audits of consent storage

## 6. User Interface Design

### 6.1 Onboarding Flow

```
[Welcome Screen]
       ↓
[Age Verification]
       ↓
[Terms & Conditions]
    - Full text display
    - Version info
    - Scroll to bottom required
    - [Accept] [Decline] buttons
       ↓
[Privacy Policy]
    - Similar layout
       ↓
[Optional Consents]
    - Checkboxes for each
    - Skip option
       ↓
[Account Creation]
```

### 6.2 Consent Management Screen

```
┌─────────────────────────────────┐
│  Consent Management             │
├─────────────────────────────────┤
│ Mandatory Agreements            │
│ ┌─────────────────────────────┐ │
│ │ ✓ Terms & Conditions        │ │
│ │   Version 2.1 • Jan 1, 2024 │ │
│ │   [View] [History]          │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ ✓ Privacy Policy            │ │
│ │   Version 1.5 • Dec 15, 2023│ │
│ │   [View] [History]          │ │
│ └─────────────────────────────┘ │
│                                 │
│ Optional Agreements             │
│ ┌─────────────────────────────┐ │
│ │ □ Marketing Communications  │ │
│ │   [Enable]                  │ │
│ └─────────────────────────────┘ │
│ ┌─────────────────────────────┐ │
│ │ ✓ Safety Commitment         │ │
│ │   Agreed on Nov 20, 2023    │ │
│ │   [View] [Withdraw]         │ │
│ └─────────────────────────────┘ │
└─────────────────────────────────┘
```

## 7. Business Rules

### 7.1 Consent Logic

1. **Mandatory Consents**
   - Must be accepted to use the app
   - Declining results in account deactivation
   - Cannot be withdrawn while using service

2. **Optional Consents**
   - Can be accepted/declined independently
   - Can be changed at any time
   - Default to declined if not explicitly accepted

3. **Version Updates**
   - Minor updates may not require re-consent
   - Major updates require explicit re-consent
   - Users have 30 days to accept new terms
   - After grace period, mandatory consents block app access

### 7.2 Special Considerations

1. **Minors Protection**
   - Age verification required before any consent
   - Users under 18 cannot create accounts
   - Special handling for misrepresented age discovery

2. **Withdrawal Rights**
   - Optional consents can be withdrawn anytime
   - Mandatory consent withdrawal = account termination
   - Data deletion requests honored per privacy laws

3. **Consent Fatigue Prevention**
   - Bundle related consents where possible
   - Clear, concise language
   - Progressive disclosure for complex terms

## 8. Success Metrics

### 8.1 Compliance Metrics
- 100% consent capture for new users
- <24 hour response time for consent updates
- 0 compliance violations

### 8.2 User Experience Metrics
- >90% completion rate for consent flow
- <3 minutes average time to complete
- <5% support tickets related to consents

### 8.3 Business Metrics
- Consent acceptance rates by type
- Optional consent opt-in rates
- User retention post-consent updates

## 9. Implementation Phases

### Phase 1: Core Infrastructure (Week 1-2)
- Database schema implementation
- Basic consent types setup
- API endpoint development

### Phase 2: Onboarding Integration (Week 3-4)
- New user consent flow
- Age verification
- Basic consent recording

### Phase 3: Management Interface (Week 5-6)
- Consent dashboard
- History viewing
- Update notifications

### Phase 4: Advanced Features (Week 7-8)
- Consent versioning
- Audit logging
- Export functionality
- Analytics integration

## 10. Open Questions

1. Should we implement biometric consent confirmation for high-risk agreements?
2. How long should the grace period be for non-critical updates?
3. Should we support multi-language consent documents?
4. What level of consent granularity for data sharing with partners?
5. Should voice-based consent acceptance be supported?

## 11. Appendix

### 11.1 Legal Requirements by Jurisdiction
- GDPR (EU): Explicit consent, right to withdraw, data portability
- CCPA (California): Clear notice, opt-out rights
- PIPEDA (Canada): Meaningful consent, limited collection

### 11.2 Competitive Analysis
- Competitor A: Simple checkbox approach, poor audit trail
- Competitor B: Comprehensive but complex, high abandonment
- Steady Yes approach: Balance of compliance and usability

### 11.3 Technical Dependencies
- Existing user authentication system
- Encrypted database infrastructure
- Push notification system for updates
- Document versioning system