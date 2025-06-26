# Product Requirements Document: Sherpa ONNX Package Experimentation

## Executive Summary

### Overview
This PRD outlines the requirements for experimenting with the sherpa_onnx package as a potential replacement for the flutter_wake_word package in the Steady Yes mobile application. Additionally, we will explore sherpa_onnx's speaker identification capabilities to identify whether the speaker is the device owner, registered partner, or an unregistered person. The experimentation will be conducted in two phases to minimize risk and ensure a smooth transition.

### Goals
1. Resolve the libonnxruntime.so incompatibility conflict between flutter_wake_word and sherpa_onnx packages
2. Evaluate sherpa_onnx as a viable alternative for wake word detection
3. Test continuous speech recognition capabilities with specific phrase detection
4. Implement speaker identification to distinguish between device owner, registered partner, and unknown speakers
5. Assess performance, accuracy, and resource usage of sherpa_onnx
6. Create an extensible system for adding new safety phrases over time
7. Evaluate sherpa_onnx as a unified solution for both ASR and speaker identification

### Success Metrics
- Successful deactivation of flutter_wake_word without breaking core app functionality
- Successful integration of sherpa_onnx with English streaming ASR
- Accurate detection of all target phrases with >90% accuracy
- Speaker identification accuracy >95% for registered voices
- Correct classification of unknown speakers
- Easy addition of new phrases without code changes
- Performance metrics comparable or better than current implementation
- No significant increase in battery consumption or memory usage
- Simultaneous ASR and speaker ID without performance degradation

## User Stories

### As a Developer
- I want to experiment with sherpa_onnx without breaking the existing wake word functionality
- I want to compare performance metrics between flutter_wake_word and sherpa_onnx
- I want to ensure the transition is reversible if sherpa_onnx doesn't meet requirements

### As a Product Owner
- I want to ensure the app maintains its safety-critical functionality during experimentation
- I want to evaluate if sherpa_onnx provides better accuracy for consent-related phrases
- I want to understand the trade-offs between the two packages

### As a User
- I want the app to continue detecting my safe words reliably
- I want the app to recognize when I'm speaking versus someone else
- I want my partner's voice to be recognized separately from mine
- I want to be alerted if an unregistered person speaks certain phrases
- I want minimal impact on battery life and app performance
- I want accurate detection of my spoken commands

## Functional Requirements

### Phase 1: Flutter Wake Word Deactivation

#### 1.1 Code Commenting and Deactivation
- Comment out all flutter_wake_word related code in:
  - `WakeWordManager` service
  - `ListeningHomeScreen` UI
  - `SafewordRefresherScreen` UI
  - Any other files using flutter_wake_word
- Maintain code structure for easy reactivation if needed
- Add clear comment markers indicating sherpa_onnx experimentation

#### 1.2 Package Deactivation
- Comment out flutter_wake_word dependency in pubspec.yaml
- Ensure app builds and runs without flutter_wake_word
- Verify no runtime errors related to missing wake word functionality

#### 1.3 UI Adjustments
- Display appropriate placeholder or disabled state in listening screens
- Add experimentation notice to affected screens
- Ensure app navigation remains functional

### Phase 2: Sherpa ONNX Integration

#### 2.1 Package Integration
- Add sherpa_onnx dependency to pubspec.yaml
- Configure package for both iOS and Android platforms
- Resolve any dependency conflicts

#### 2.2 Model Integration
- Download and integrate English streaming ASR model
- Configure model paths for both platforms
- Implement model loading and initialization

#### 2.3 Continuous Speech Recognition
- Implement continuous audio streaming to sherpa_onnx
- Process real-time transcriptions
- Implement phrase detection logic for initial set:
  - "Red Light"
  - "Yellow Light"  
  - "Green Light"
  - "Code Red"
  - "Yes Yes"
  - "Yes Yes Yes"
  - "Game On"
  - "You're hurting me"
- Design system to easily add new phrases over time
- Implement configurable phrase list (not hard-coded)

#### 2.4 Speaker Identification Integration
- Implement speaker enrollment for device owner
- Implement speaker enrollment for partner(s)
- Create speaker verification pipeline
- Integrate speaker ID with ASR pipeline
- Handle multi-speaker scenarios
- Store and manage speaker embeddings securely

#### 2.5 Event Handling
- Create event handlers for phrase detections
- Include speaker identity in detection events
- Map detected phrases to appropriate app responses based on speaker
- Implement different actions based on speaker identity
- Implement logging for detection events with speaker information

#### 2.6 UI Integration
- Update ListeningHomeScreen to show real-time transcriptions
- Display speaker identity alongside transcriptions
- Show confidence scores for speaker identification
- Display detection events visually with speaker context
- Add debugging information for experimentation
- Create UI for speaker enrollment process

## Technical Requirements

### Architecture Changes
- Modular implementation to allow easy switching between wake word engines
- Abstract interface for wake word/phrase detection
- Preserve existing app architecture where possible
- Configurable phrase detection system with:
  - External configuration file for phrases
  - Runtime phrase addition/removal capability
  - Phrase-to-action mapping system
  - Support for phrase variations and fuzzy matching
- Speaker identification system with:
  - Speaker enrollment and verification interfaces
  - Secure storage for speaker embeddings
  - Integration with existing user/partner profiles
  - Real-time speaker verification during ASR

### Platform-Specific Requirements

#### iOS
- Configure sherpa_onnx for iOS build system
- Handle iOS-specific audio permissions
- Ensure background audio processing capabilities

#### Android
- Configure sherpa_onnx for Android build system
- Handle Android-specific audio permissions
- Manage battery optimization exemptions

### Model Requirements
- English streaming ASR model compatible with sherpa_onnx
- Speaker identification/verification model compatible with sherpa_onnx
- Combined model size appropriate for mobile deployment
- Model performance suitable for real-time processing
- Support for concurrent ASR and speaker ID

### Performance Requirements
- Phrase detection latency < 500ms
- Speaker identification latency < 200ms
- Combined ASR + speaker ID latency < 700ms
- CPU usage < 40% during continuous recognition with speaker ID
- Memory usage < 300MB including both models
- Battery drain < 12% per hour of active use
- Speaker enrollment time < 30 seconds
- Speaker verification accuracy > 95%

## Non-Functional Requirements

### Security
- Ensure audio data remains on-device
- No transmission of audio to external servers
- Maintain existing app security standards
- Secure storage of speaker embeddings using encryption
- Prevent speaker spoofing attacks
- Implement anti-replay mechanisms
- Ensure speaker data privacy and consent

### Reliability
- Graceful handling of audio interruptions
- Recovery from model loading failures
- Fallback behavior for unsupported devices

### Accessibility
- Maintain existing accessibility features
- Visual feedback for hearing-impaired users
- Clear status indicators for detection state

### Documentation
- Code comments explaining sherpa_onnx integration
- Update CLAUDE.md with experimentation notes
- Document configuration and setup steps

## Implementation Plan

### Phase 1 Timeline (2 days)
- Day 1: Code analysis and commenting strategy
- Day 2: Deactivation and verification

### Phase 2 Timeline (5-6 days)
- Day 1: Package integration and configuration
- Day 2: ASR model integration and basic recognition
- Day 3: Speaker ID model integration and enrollment
- Day 4: Phrase detection and speaker-aware event handling
- Day 5: UI integration for both ASR and speaker ID
- Day 6: Testing and performance optimization

### Testing Strategy
- Unit tests for phrase detection logic
- Unit tests for speaker identification logic
- Integration tests for combined ASR + speaker ID pipeline
- Speaker enrollment and verification testing
- False acceptance/rejection rate testing
- Performance benchmarking
- Battery usage testing
- Cross-platform verification
- Security testing for speaker spoofing

## Risks and Mitigation

### Technical Risks
- **Risk**: Sherpa_onnx may not meet performance requirements
  - **Mitigation**: Keep flutter_wake_word code intact for easy rollback
  
- **Risk**: Platform-specific integration issues
  - **Mitigation**: Incremental testing on each platform

- **Risk**: Model size may be too large for mobile
  - **Mitigation**: Research model optimization techniques

### Product Risks
- **Risk**: Users may experience degraded functionality during experimentation
  - **Mitigation**: Conduct experimentation on separate branch
  
- **Risk**: Phrase detection accuracy may be lower than wake words
  - **Mitigation**: Tune detection thresholds and test extensively

## Open Questions

1. What is the optimal ASR model for mobile deployment?
2. What is the optimal speaker identification model for mobile deployment?
3. Should we support offline mode only or allow online models?
4. How do we handle multiple language support in the future?
5. What are the licensing implications of using sherpa_onnx?
6. Should we implement a hybrid approach using both packages?
7. What is the best way to handle phrase variations (e.g., "you're hurting me" vs "you are hurting me")?
8. Should phrases be case-sensitive or case-insensitive?
9. How do we handle partial phrase matches or similar phrases?
10. What is the optimal configuration format for the phrase list (JSON, YAML, etc.)?
11. How many speaker profiles should we support (just owner + partner, or multiple partners)?
12. What is the minimum audio duration needed for reliable speaker enrollment?
13. How do we handle voice changes due to illness, emotion, or aging?
14. Should we implement continuous speaker verification or only at phrase detection?
15. How do we handle privacy concerns around storing voice biometrics?

## Success Criteria

### Phase 1 Success
- App builds and runs without flutter_wake_word
- No crashes or critical errors
- UI appropriately indicates experimental state

### Phase 2 Success
- Sherpa_onnx successfully integrated
- All initial phrases detected with >90% accuracy
- Speaker identification working with >95% accuracy
- Successful differentiation between owner, partner, and unknown speakers
- Phrase configuration system working properly
- New phrases can be added without code changes
- Combined ASR + speaker ID meeting performance requirements
- Performance metrics meet requirements
- Positive evaluation for production consideration

## Future Considerations

- Potential migration path from flutter_wake_word to sherpa_onnx
- Support for custom wake words/phrases
- Multi-language support
- Integration with existing speaker identification services
- Voice liveness detection to prevent recording attacks
- Emotion detection from voice
- Multiple partner profile support
- Voice-based user authentication
- Integration with consent scoring based on speaker identity

## Appendix

### Related Documentation
- Sherpa ONNX documentation: https://github.com/k2-fsa/sherpa-onnx
- Current wake word implementation: `lib/service/wakeword_manager.dart`
- Speaker identification research: `lib/docs/speaker_identification_research.md`

### Experimentation Metrics to Track
- Detection accuracy rate
- False positive rate
- Processing latency
- Memory usage over time
- Battery consumption rate
- Model initialization time