# Product Requirements Document: Phone Bump Linking Feature

## 1. Executive Summary

### 1.1 Overview
The Phone Bump Linking feature enables secure, ephemeral connection establishment between two Steady Yes mobile devices through multiple linking strategies: NFC tap-to-pair, QR code scanning, and ephemeral code entry. This feature establishes secure peer-to-peer communication channels using ECDH key exchange for both Bluetooth Low Energy (BLE) and WebRTC connections without compromising device privacy by maintaining original advertised names.

### 1.2 Goals
- **Primary**: Enable secure, user-friendly device pairing for consent session participants
- **Secondary**: Establish encrypted peer-to-peer communication channels for real-time consent coordination
- **Tertiary**: Provide multiple linking strategies to accommodate different user preferences and technical limitations

### 1.3 Success Metrics
- Device pairing success rate >95% across all linking strategies
- Average pairing time <30 seconds for NFC and QR methods
- Zero false positive pairings through verification codes
- User satisfaction rating >4.5/5 for pairing experience
- Secure key exchange success rate >99.9%

## 2. Background & Context

### 2.1 Current State
The Steady Yes app currently relies on manual partner identification and consent coordination. Users cannot easily establish secure connections with their partners' devices for real-time consent communication, emergency coordination, or session synchronization.

### 2.2 User Needs
- **Quick Pairing**: Users need fast, intuitive device connection methods
- **Security Verification**: Users must confirm they're connecting to the correct partner's device
- **Multiple Options**: Users need alternative pairing methods for different scenarios
- **Privacy Protection**: Device names and identities must remain private during pairing
- **Seamless Communication**: Established connections should enable real-time consent coordination

### 2.3 Technical Requirements
- Server-mediated pairing for security and reliability
- ECDH key exchange for end-to-end encryption
- Support for both online and offline pairing scenarios
- Cross-platform compatibility (iOS/Android)
- Fallback mechanisms for failed pairing attempts

## 3. Technical Architecture

### 3.1 Flutter Package Dependencies

#### Core Pairing Packages
- **NFC**: `flutter_nfc_kit` (v3.3.1+) - Comprehensive NFC functionality with NDEF support
- **Alternative NFC**: `nfc_manager` (v3.2.0+) - Lightweight NFC operations for basic tap-to-pair
- **Bluetooth**: `flutter_blue_plus` (v1.32.0+) - Cross-platform BLE with device pairing support
- **QR Generation**: `qr_flutter` (v4.1.0+) - QR code generation with customization
- **QR Scanning**: `mobile_scanner` (v5.0.0+) - Universal barcode/QR scanner with MLKit
- **WebRTC**: `flutter_webrtc` (v0.11.0+) - Secure peer-to-peer communication
- **Cryptography**: `cryptography` (v2.7.0+) - ECDH key exchange implementation

#### Supporting Packages
- **Permission Handling**: `permission_handler` (existing in project)
- **Network**: `dio` or `http` for server communication
- **State Management**: Existing BLoC pattern integration
- **UI Components**: Existing design system components

### 3.2 Linking Strategies

#### Strategy 1: NFC Tap-to-Pair (Primary)
1. **Initiation**: User selects "Link with Partner" → "Tap Phones"
2. **NFC Exchange**: Devices exchange ephemeral pairing tokens via NDEF
3. **Server Registration**: Both devices register tokens with secure pairing service
4. **Verification**: Display matching 6-digit verification codes on both devices
5. **Confirmation**: Users confirm codes match before proceeding
6. **Key Exchange**: Server facilitates ECDH public key exchange
7. **Connection Establishment**: Secure BLE and WebRTC channels established

#### Strategy 2: QR Code Linking (Secondary)
1. **Initiation**: User selects "Link with Partner" → "QR Code"
2. **QR Generation**: Primary device generates QR code with ephemeral token
3. **QR Scanning**: Secondary device scans QR code using camera
4. **Server Registration**: Both devices register with pairing service
5. **Verification**: Display matching 6-digit verification codes
6. **Key Exchange**: ECDH key exchange via server
7. **Connection Establishment**: Secure channels established

#### Strategy 3: Ephemeral Code Entry (Fallback)
1. **Initiation**: User selects "Link with Partner" → "Enter Code"
2. **Code Generation**: Primary device generates 8-character alphanumeric code
3. **Code Entry**: Secondary device user manually enters the code
4. **Server Verification**: Server validates code and initiates pairing
5. **Verification**: Display matching 6-digit verification codes
6. **Key Exchange**: ECDH key exchange via server
7. **Connection Establishment**: Secure channels established

## 4. Detailed Technical Specifications

### 4.1 NFC Implementation

#### Flutter NFC Kit Integration
```dart
// Primary NFC functionality
class NFCPairingService {
  final FlutterNfcKit _nfcKit = FlutterNfcKit();
  
  Future<String> generatePairingToken() async {
    // Generate cryptographically secure ephemeral token
    final bytes = List<int>.generate(32, (i) => Random.secure().nextInt(256));
    return base64Url.encode(bytes);
  }
  
  Future<bool> initiateNFCPairing() async {
    final availability = await _nfcKit.nfcAvailability;
    if (availability != NFCAvailability.available) return false;
    
    final token = await generatePairingToken();
    await _nfcKit.writeNDEFRecords([
      ndef.NDEFRecord.createText('steadyyes-pair:$token')
    ]);
    
    return await _registerPairingToken(token, PairingRole.initiator);
  }
  
  Future<String?> listenForNFCPairing() async {
    final tag = await _nfcKit.poll();
    final records = await _nfcKit.readNDEFRecords();
    
    for (final record in records) {
      if (record.text?.startsWith('steadyyes-pair:') == true) {
        final token = record.text!.substring('steadyyes-pair:'.length);
        await _registerPairingToken(token, PairingRole.responder);
        return token;
      }
    }
    return null;
  }
}
```

#### NFC Security Considerations
- **No Device Identity**: NFC exchange only contains ephemeral pairing tokens
- **Time-Limited Tokens**: Tokens expire after 5 minutes
- **Single-Use**: Each token can only be used once
- **Range Limitation**: NFC requires <4cm proximity, preventing remote attacks

### 4.2 QR Code Implementation

#### QR Generation with Security
```dart
class QRPairingService {
  Future<String> generateSecureQR() async {
    final pairingData = {
      'token': await _generateEphemeralToken(),
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'version': '1.0',
      'device_id': await _getEphemeralDeviceId()
    };
    
    return jsonEncode(pairingData);
  }
  
  Widget buildQRDisplay(String qrData) {
    return QrImageView(
      data: qrData,
      version: QrVersions.auto,
      size: 250.0,
      errorStateBuilder: (cxt, err) => Text('QR Generation Failed'),
      constrainErrorBounds: true,
    );
  }
}
```

#### QR Scanning with Mobile Scanner
```dart
class QRScannerService {
  Future<String?> scanPairingQR() async {
    final controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
    
    return await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MobileScanner(
          controller: controller,
          onDetect: (capture) {
            final List<Barcode> barcodes = capture.barcodes;
            for (final barcode in barcodes) {
              if (barcode.rawValue?.startsWith('{') == true) {
                _processPairingQR(barcode.rawValue!);
                Navigator.pop(context, barcode.rawValue!);
              }
            }
          },
        ),
      ),
    );
  }
}
```

### 4.3 Server-Mediated Pairing Architecture

#### Pairing Service API Design
```dart
class PairingServerService {
  static const String baseUrl = 'https://api.steadyyes.com/v1/pairing';
  
  Future<PairingSession> registerPairingToken(String token, PairingRole role) async {
    final response = await _dio.post('$baseUrl/register', data: {
      'token': token,
      'role': role.name,
      'device_capabilities': await _getDeviceCapabilities(),
      'public_key': await _ecdhService.generatePublicKey(),
    });
    
    return PairingSession.fromJson(response.data);
  }
  
  Future<PairingMatch?> pollForMatch(String sessionId) async {
    final response = await _dio.get('$baseUrl/poll/$sessionId');
    return response.statusCode == 200 
        ? PairingMatch.fromJson(response.data)
        : null;
  }
  
  Future<bool> confirmPairing(String sessionId, String verificationCode) async {
    final response = await _dio.post('$baseUrl/confirm', data: {
      'session_id': sessionId,
      'verification_code': verificationCode,
    });
    return response.statusCode == 200;
  }
}
```

#### Server Verification Code Generation
- **6-digit numeric codes**: Easy to read and compare between devices
- **Cryptographically derived**: Based on both devices' public keys and session data
- **Time-synchronized**: Valid for 10 minutes after generation
- **Collision-resistant**: Extremely low probability of duplicate codes

### 4.4 ECDH Key Exchange Implementation

#### Secure Key Generation
```dart
class ECDHKeyExchangeService {
  late final KeyPair _deviceKeyPair;
  
  Future<void> initialize() async {
    final algorithm = X25519();
    _deviceKeyPair = await algorithm.newKeyPair();
  }
  
  Future<String> getPublicKeyBase64() async {
    final publicKey = await _deviceKeyPair.extractPublicKey();
    final bytes = await publicKey.extractBytes();
    return base64Url.encode(bytes);
  }
  
  Future<SecretKey> computeSharedSecret(String partnerPublicKeyBase64) async {
    final partnerKeyBytes = base64Url.decode(partnerPublicKeyBase64);
    final partnerPublicKey = SimplePublicKey(partnerKeyBytes, type: KeyPairType.x25519);
    
    final algorithm = X25519();
    return await algorithm.sharedSecretKey(
      keyPair: _deviceKeyPair,
      remotePublicKey: partnerPublicKey,
    );
  }
}
```

### 4.5 Bluetooth Pairing Integration

#### Flutter Blue Plus Configuration
```dart
class SecureBluetoothService {
  final FlutterBluePlus _bluetooth = FlutterBluePlus.instance;
  
  Future<bool> establishSecureConnection(String partnerDeviceId, SecretKey sharedKey) async {
    // Set up BLE advertising with encrypted service UUID
    final serviceUuid = await _deriveServiceUuid(sharedKey);
    
    await _bluetooth.startAdvertising(
      advName: 'Steady Yes', // Static name, no device identification
      txPowerLevel: TxPowerLevel.medium,
      connectable: true,
    );
    
    // Set up encrypted characteristics
    await _setupEncryptedCharacteristics(sharedKey);
    
    return true;
  }
  
  Future<String> _deriveServiceUuid(SecretKey sharedKey) async {
    final keyBytes = await sharedKey.extractBytes();
    final hash = sha256.convert(keyBytes + utf8.encode('steadyyes-service'));
    return _formatAsUuid(hash.bytes.take(16).toList());
  }
}
```

### 4.6 WebRTC Secure Channel

#### WebRTC Implementation with Flutter WebRTC
```dart
class SecureWebRTCService {
  late RTCPeerConnection _peerConnection;
  
  Future<void> initializeSecureConnection(SecretKey sharedKey) async {
    final configuration = {
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'},
        // Add TURN servers for NAT traversal
      ],
      'sdpSemantics': 'unified-plan',
    };
    
    _peerConnection = await createPeerConnection(configuration);
    
    // Set up encrypted data channel
    final dataChannelInit = RTCDataChannelInit()
      ..ordered = true
      ..maxRetransmits = 3;
      
    final dataChannel = await _peerConnection.createDataChannel(
      'secure-consent',
      dataChannelInit,
    );
    
    // Implement end-to-end encryption using shared key
    await _setupE2EEncryption(dataChannel, sharedKey);
  }
}
```

## 5. User Experience Flows

### 5.1 NFC Pairing Flow
1. **Setup Screen**: "Link with Partner" → "Tap Phones Together"
2. **Instruction Screen**: Visual guide showing phone positioning for NFC
3. **Listening State**: "Hold phones back-to-back" with proximity indicator
4. **Detection**: Haptic feedback and visual confirmation of NFC read
5. **Verification**: Display 6-digit code: "Confirm your partner sees: 123456"
6. **Confirmation**: Both users tap "Codes Match" or "Codes Different"
7. **Success**: "Devices linked! Secure connection established"

### 5.2 QR Pairing Flow
1. **Role Selection**: "Generate QR Code" or "Scan QR Code"
2. **QR Display**: Large QR code with 30-second countdown timer
3. **QR Scanning**: Camera view with scanning guides and instructions
4. **Verification**: Same 6-digit code confirmation as NFC
5. **Success**: Connection established confirmation

### 5.3 Ephemeral Code Flow
1. **Code Generation**: 8-character alphanumeric code display
2. **Code Entry**: Partner enters code on their device
3. **Verification**: 6-digit confirmation code process
4. **Success**: Connection established

## 6. Security & Privacy Requirements

### 6.1 Core Security Principles
- **Zero Device Identity Leakage**: Device names never change or broadcast
- **Ephemeral Tokens**: All pairing tokens expire and are single-use
- **End-to-End Encryption**: All communication encrypted with derived keys
- **Forward Secrecy**: New key exchange for each pairing session
- **Verification Required**: No automatic pairing without user confirmation

### 6.2 Privacy Protection
- **No Persistent Storage**: Pairing tokens not stored locally
- **Anonymous Pairing**: No personal information exchanged during pairing
- **Secure Deletion**: All pairing data deleted after session ends
- **Local Processing**: Cryptographic operations performed locally

### 6.3 Attack Mitigation
- **Replay Attacks**: Timestamps and nonces prevent token reuse
- **Man-in-the-Middle**: ECDH key exchange prevents interception
- **False Pairing**: Verification codes prevent accidental connections
- **Eavesdropping**: All communication encrypted end-to-end

## 7. Implementation Plan

### 7.1 Phase 1: Core Infrastructure (4 weeks)
- **Week 1**: Package integration and basic NFC functionality
- **Week 2**: QR code generation and scanning implementation
- **Week 3**: Server-side pairing service development
- **Week 4**: ECDH key exchange integration

### 7.2 Phase 2: Pairing Flows (3 weeks)
- **Week 5**: NFC tap-to-pair complete flow
- **Week 6**: QR code pairing flow implementation
- **Week 7**: Ephemeral code fallback system

### 7.3 Phase 3: Secure Channels (3 weeks)
- **Week 8**: Bluetooth Low Energy encrypted communication
- **Week 9**: WebRTC secure data channel implementation
- **Week 10**: End-to-end testing and security validation

### 7.4 Phase 4: Integration & Polish (2 weeks)
- **Week 11**: UI/UX refinement and accessibility
- **Week 12**: Performance optimization and edge case handling

## 8. Testing Strategy

### 8.1 Unit Testing
- Cryptographic functions validation
- Token generation and validation
- Key exchange algorithms
- Network communication handlers

### 8.2 Integration Testing
- End-to-end pairing flows
- Cross-platform compatibility
- Server communication reliability
- Error handling and recovery

### 8.3 Security Testing
- Penetration testing of pairing protocols
- Cryptographic implementation review
- Privacy protection validation
- Attack scenario simulation

### 8.4 User Testing
- Pairing success rates across user groups
- Usability testing for all three methods
- Accessibility compliance verification
- Performance testing on older devices

## 9. Platform-Specific Considerations

### 9.1 iOS Requirements
- **NFC**: Requires iOS 11+ and iPhone 7+
- **Permissions**: NSNFCReaderUsageDescription in Info.plist
- **Background**: NFC sessions automatically terminate in background
- **Camera**: NSCameraUsageDescription for QR scanning

### 9.2 Android Requirements
- **NFC**: Android 4.4+ with NFC hardware
- **Permissions**: NFC and CAMERA permissions required
- **Background**: NFC can be processed in background with proper setup
- **Bluetooth**: Location permission required for BLE scanning

### 9.3 Cross-Platform Compatibility
- **Package Versions**: Ensure consistent functionality across platforms
- **UI Adaptations**: Platform-specific UI guidelines
- **Permission Handling**: Unified permission request flows
- **Error Messages**: Consistent error handling across platforms

## 10. Success Metrics & KPIs

### 10.1 Technical Metrics
- Pairing success rate: >95%
- Average pairing time: <30 seconds
- Key exchange success: >99.9%
- False positive rate: <0.01%

### 10.2 User Experience Metrics
- User satisfaction: >4.5/5 rating
- Repeat usage rate: >80%
- Support ticket reduction: >50%
- Feature adoption rate: >60% within 3 months

### 10.3 Security Metrics
- Zero security incidents
- Successful penetration test results
- Cryptographic audit compliance
- Privacy protection validation

## 11. Risk Assessment & Mitigation

### 11.1 Technical Risks
- **Package Compatibility**: Regular updates and fallback implementations
- **Platform Differences**: Extensive cross-platform testing
- **Network Dependencies**: Offline mode and retry mechanisms
- **Performance Issues**: Optimization and profiling

### 11.2 Security Risks
- **Cryptographic Vulnerabilities**: Professional security audit
- **Implementation Flaws**: Code review and security testing
- **Side-Channel Attacks**: Secure coding practices
- **Key Management**: Proper key lifecycle management

### 11.3 User Experience Risks
- **Pairing Failures**: Clear error messages and recovery flows
- **Complexity**: Progressive disclosure and user education
- **Accessibility**: Comprehensive accessibility testing
- **Device Support**: Graceful degradation for older devices

## 12. Future Enhancements

### 12.1 Advanced Features
- **Multi-Device Sessions**: Support for group consent sessions
- **Persistent Pairing**: Optional device recognition for frequent partners
- **Enhanced Verification**: Biometric verification integration
- **Mesh Networking**: Decentralized pairing for privacy

### 12.2 Technical Improvements
- **Quantum-Resistant Cryptography**: Future-proof encryption algorithms
- **Improved Performance**: Optimized pairing protocols
- **Enhanced Privacy**: Zero-knowledge pairing protocols
- **Reduced Dependencies**: Custom implementation of core features

This PRD provides a comprehensive foundation for implementing secure, user-friendly phone bump linking functionality using verified Flutter packages that support the latest platform requirements for 2024-2025.