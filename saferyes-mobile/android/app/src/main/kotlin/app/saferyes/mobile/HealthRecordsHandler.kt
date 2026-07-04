// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

package app.saferyes.mobile

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Android side of the `app.saferyes/health_records` channel — reads the user's
 * clinical lab records so the Dart FhirStiParser can identify their STD tests.
 *
 * On Android, clinical/FHIR lab records live in **CommonHealth**
 * (commonhealth.org), a health-records app + SDK — Android's Health Connect does
 * NOT expose FHIR lab results, so it's not usable for this. The CommonHealth
 * Client SDK requires registering your app with CommonHealth for a client key
 * and adding their Maven dependency, which isn't wired here yet. Until it is,
 * this handler reports "unavailable" so the flow degrades cleanly (iOS reads
 * real records; Android shows nothing rather than crashing).
 *
 * TO IMPLEMENT (see MANDATORY_INTEGRATION_SETUP §7-health):
 *  1. Register at developer.commonhealth.org → get a client id/secret; add their
 *     Maven repo + `org.thecommonsproject.android.phr:client-sdk` to Gradle.
 *  2. Build a `CommonHealthStore`, check `isCommonHealthAvailable()` for
 *     [isAvailable].
 *  3. In [requestAuthorization], request a `ScopeRequest` for the FHIR
 *     DiagnosticReport / Observation resource types (lab category) and launch
 *     the CommonHealth authorization activity.
 *  4. In [readStiResults], query the authorized records
 *     (`store.readSampleQuery(...)` for lab resources) and return each record's
 *     raw FHIR JSON as a `List<String>` — the Dart parser does the LOINC
 *     identification + result classification. Do NOT filter here.
 */
class HealthRecordsHandler : MethodChannel.MethodCallHandler {
    companion object {
        const val CHANNEL = "app.saferyes/health_records"
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            // No CommonHealth SDK wired yet → degrade cleanly (see class note).
            "isAvailable" -> result.success(false)
            "requestAuthorization" -> result.success(false)
            "readStiResults" -> result.success(emptyList<String>())
            else -> result.notImplemented()
        }
    }
}
