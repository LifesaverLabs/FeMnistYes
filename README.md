# Healthy Consent 1 - Steady Yes Mobile App

This is the first of many Healthy Consent experiments. My goal here is to get Picovoice wakeword detection on my "Mayday Mayday" file working in a way that I can copy easily into future projects with minimal fuss.

My intent is to have a small working project ready to demonstrate to one of my core personal reviewers, Tegos or Rios.

In terms of integrations, I'm going to need to use sandbox Noonlight access and rely on my solitary Mayday Mayday Picovoice file.

My goal is as simple as I can make it.... allow a single user to hit an action button to Complete Consent, and then allow them to trigger a Mayday Mayday that bounces from smartphone to server to Noonlight, with fallback to a direct smartphone to Noonlight connection, with fallback to coached safe separation / flight reaction and referral to 911. 

As far as the design goes, I plan to make the smartphone design as simple as possible with bottom nav and contain Healthy Consent and Complete Consent containers, but only make Complete Consent active.

Order of development:
[x] Bottom Navigation Bar (commit!)
[] Add / verify reliable sources for contraception failure rates
[] Noonlight Dispatch API Sandbox integration
[] Testing background app processing of DaVoice wakewords on Android
[] Clean prep for demo to Kleanthis on Thursday night
[] DMC finishing Flutter training videos on testing, etc.
[] Simple rectangular buttons for Complete Consent and Healthy Consent (commit!)
[] Find simple way to store secrets in Flutter (commit!) -- needed for Picovoice and Noonlight API Key usage
[x] Test Flutter implementation, integration, detection of Mayday Mayday (commit! commit! commit!)
[] Integrate simple Create Alarm CURL with Noonlight direct from smartphone to Noonlight (commit!)
[] Take location from user, or accept recognized user location within 10 meter radius
[] Remind user of wakewords with speech cues
[] Have user set timeout, with default timeout of 30 seconds for testing
[] Build simple throwaway server-side infrastructure for Noonlight CURL from server (major project! commit!)
[] Make Mayday Mayday trigger server to trigger Noonlight then return confirmatory callback to Flutter app, for observability, tracking, and local support integrations
[] Make Mayday Mayday fallback on server-side Noonlight failure to direct smartphone to Noonlight connection
[] Develop persistance layer with super-simple alarm model
[] Develop / design / test very simple cryptography requirements for a very simple alarm transaction record
[] Make further development requirements