# Steady Yes!! Coding Guide for GitHub Copilot

## App Description
Steady Yes!! is a mobile app built with Flutter for helping users navigate healthy romantic and sexual consent. The app includes:
- Bluetooth-based pairing between phones
- Encrypted communication
- Wakeword detection with speaker verification
- Complete Consent flow with biometric and PIN verification
- Aftercare check-ins and emergency response
- Achievements for ethical behavior

## Project Stack
- Flutter (Dart)
- TFLite + ONNX for ML
- `flutter_blue_plus` for BLE
- `flutter_secure_storage` for secure credentials
- Spring WebFlux backend with WebSocket support

## Code Style & Architecture
- Use `BaseScaffold` and `SteadyYesAppBar` for all screens
- Group widgets into `/presentation/widgets/`
- Follow clean architecture: `models`, `services`, `presentation`, `data`
- Prefer `StatefulWidget` only when state is truly local; otherwise use `Provider`
- Respect privacy and consent in all logic

## Consent Flow Reminders
- Registration includes PIN and biometrics
- Pairing uses BLE with ECDH key exchange (via QR code and public keys)
- Each consent must be actively confirmed by both parties
- Consent must be revocable at any point
- Show safe word status and alert options visibly

## Wakeword Use
- Use `flutter_wake_word` with ONNX models
- Detect wakewords offline and match against FRILL speaker profiles
- Support user-defined wakewords with DaVoice contract constraints

## UX Reminders
- Prioritize accessibility and calm design
- Every major action should be confirmable
- Never collect data without explicit, revocable consent

## Example Copilot Goals
- Scaffold a new `AftercareResponseScreen` using `BaseScaffold`
- Create a Dart service that uses `flutter_secure_storage` to store and retrieve an encrypted consent token
- Add a new Bluetooth characteristic to exchange encrypted messages using a pre-shared ECDH key

## Copilot Don'ts
- Don't hardcode user identifiers or secrets
- Don't skip biometric or PIN validation when required
- Don't use global state unless strictly necessary

## Project Values
Safety, clarity, autonomy, and transparency.