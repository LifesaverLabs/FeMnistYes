// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

package com.saferyes.mobile

import android.content.Context
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.feature.ExperimentalPersonalHealthRecordApi
import androidx.health.connect.client.records.MedicalResource
import androidx.health.connect.client.request.ReadMedicalResourcesInitialRequest
import androidx.health.connect.client.request.ReadMedicalResourcesPageRequest
import androidx.health.connect.client.request.ReadMedicalResourcesRequest
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch

/**
 * Reads the user's clinical **laboratory-result** records from Health Connect's
 * Personal Health Record (medical records) store as raw FHIR JSON. The Dart
 * FhirStiParser does the STD identification + result classification; this only
 * retrieves. Everything stays on-device.
 *
 * The medical-records API is a Health Connect beta
 * ([ExperimentalPersonalHealthRecordApi]); the permission request UI is launched
 * from [MainActivity] (it needs an Activity result contract).
 */
@OptIn(ExperimentalPersonalHealthRecordApi::class)
class HealthConnectMedicalReader(private val context: Context) {
    companion object {
        const val LAB_PERMISSION =
            "android.permission.health.READ_MEDICAL_DATA_LABORATORY_RESULTS"
        private const val PAGE_SIZE = 100
    }

    private val scope = CoroutineScope(Dispatchers.Main + SupervisorJob())

    /** Whether Health Connect (with medical records) is installed and available. */
    fun isAvailable(): Boolean =
        HealthConnectClient.getSdkStatus(context) == HealthConnectClient.SDK_AVAILABLE

    private fun clientOrNull(): HealthConnectClient? =
        if (isAvailable()) HealthConnectClient.getOrCreate(context) else null

    /** Reports whether the lab-results read permission is already granted. */
    fun hasLabPermission(callback: (Boolean) -> Unit) {
        val client = clientOrNull() ?: return callback(false)
        scope.launch {
            callback(
                try {
                    client.permissionController.getGrantedPermissions()
                        .contains(LAB_PERMISSION)
                } catch (e: Exception) {
                    false
                }
            )
        }
    }

    /** Reads every lab-result record's FHIR JSON (paged), or empty on any error. */
    fun readLabFhir(callback: (List<String>) -> Unit) {
        val client = clientOrNull() ?: return callback(emptyList())
        scope.launch {
            callback(
                try {
                    val out = mutableListOf<String>()
                    var pageToken: String? = null
                    do {
                        val request: ReadMedicalResourcesRequest =
                            if (pageToken == null) {
                                ReadMedicalResourcesInitialRequest(
                                    MedicalResource.MEDICAL_RESOURCE_TYPE_LABORATORY_RESULTS,
                                    medicalDataSourceIds = emptySet(),
                                    pageSize = PAGE_SIZE,
                                )
                            } else {
                                ReadMedicalResourcesPageRequest(pageToken, pageSize = PAGE_SIZE)
                            }
                        val response = client.readMedicalResources(request)
                        for (resource in response.medicalResources) {
                            out.add(resource.fhirResource.data)
                        }
                        pageToken = response.nextPageToken
                    } while (pageToken != null)
                    out
                } catch (e: Exception) {
                    emptyList()
                }
            )
        }
    }
}
