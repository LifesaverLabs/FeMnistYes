# Bluetooth Pairing Research Notes

I did everything I could to get Bluetooth pairing working but it's currently in a failing state. Let me explain what my goals and strategy were so that I can come back to this later this month or next.

Goal: Pair two phones (any combination of Android or iOS) over Bluetooth and perform an encrypted handshake, then begin encrypted communication.

Status: Currently the QR code display and advertisement step causes iOS to crash. When Android advertises and iOS scans, the connection scan is attempted but no device with the expected service UUID is found, and of course after that no match of the pairingToken as advertised in the service data is found. I was able to get pairing to be working once, but that was on an older model of changing the advertised name of the device to SteadyYes-FirstPartUUID, and I don't want to change the name of the device or insert manufacturing/manufacturer data; I just want to inject data into the service data and match on that. It might be that I'm exceeding the limits of what can be shared in the service data by trying to inject this full UUID.v4 pairingToken there instead of a shorter handle that can be mutually recognized like "Steady Yes - A3942594" that's 1 per 10 million unique and shared through the QR code as well.

It looks like I can send a UUID v4 in 16 bytes if it's byte-encoded or base64 encoded, and I'm limited to 31 bytes in total in the service data section of the Bluetooh advertisement. 