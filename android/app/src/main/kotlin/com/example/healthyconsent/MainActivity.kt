package com.saferyes.healthyconsent

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.util.Log
import android.bluetooth.*
import android.bluetooth.le.*
import android.content.Context
import android.os.Build
import android.os.ParcelUuid
import java.util.*

class MainActivity : FlutterFragmentActivity() {
    private val SECRETS_CHANNEL = "com.saferyes.healthyconsent/secrets"

    private val BLE_CHANNEL = "ble_advertiser"
    private var gattServer: BluetoothGattServer? = null
    private var advertiser: BluetoothLeAdvertiser? = null

    private val SERVICE_UUID: UUID = UUID.fromString("0000feed-0000-1000-8000-00805f9b34fb")
    private val CHARACTERISTIC_UUID: UUID = UUID.fromString("0000beef-0000-1000-8000-00805f9b34fb")


    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECRETS_CHANNEL).setMethodCallHandler {
            call, result ->

            when (call.method) {
                "getSecret" -> {
                    val key = call.argument<String>("key")
                    val value = when (key) {
                        "NOONLIGHT_SECRET" -> BuildConfig.NOONLIGHT_SECRET
                        "ANALYTICS_TOKEN" -> BuildConfig.ANALYTICS_TOKEN
                        "GOOGLE_MAPS_API_KEY" -> {
                            val apiKey = BuildConfig.GOOGLE_MAPS_API_KEY
                            Log.d("Secrets", "GOOGLE_MAPS_API_KEY is a secret: $apiKey")
                            apiKey
                        }
                        else -> null
                    }
                    if (value != null) {
                        result.success(value)
                    } else {
                        result.error("UNKNOWN_KEY", "No secret found for key: $key", null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BLE_CHANNEL).setMethodCallHandler {
            call, result ->

            when (call.method) {
                "startAdvertising" -> {
                    val token = call.argument<String>("token") ?: ""
                    val deviceName = call.argument<String>("deviceName") ?: "SaferYes"

                    startFullAdvertising(token, deviceName)
                    result.success(null)
                }
                "stopAdvertising" -> {
                    stopGattServer()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun startGattServer(token: String) {
        val manager = getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
        gattServer = manager.openGattServer(this, object : BluetoothGattServerCallback() {})
        val service = BluetoothGattService(SERVICE_UUID, BluetoothGattService.SERVICE_TYPE_PRIMARY)

        val characteristic = BluetoothGattCharacteristic(
            CHARACTERISTIC_UUID,
            BluetoothGattCharacteristic.PROPERTY_READ,
            BluetoothGattCharacteristic.PERMISSION_READ
        )
        characteristic.value = token.toByteArray()
        service.addCharacteristic(characteristic)

        gattServer?.addService(service)
        Log.d("BLE", "GATT server started with token: $token")
    }

    private fun stopGattServer() {
        advertiser?.stopAdvertising(advertiseCallback)
        gattServer?.close()
        Log.d("BLE", "Stopped advertising and GATT server")
    }

    private fun startAdvertising() {
        val settings = AdvertiseSettings.Builder()
            .setAdvertiseMode(AdvertiseSettings.ADVERTISE_MODE_LOW_LATENCY)
            .setTxPowerLevel(AdvertiseSettings.ADVERTISE_TX_POWER_HIGH)
            .setConnectable(true)
            .build()
    
        val data = AdvertiseData.Builder()
            .setIncludeDeviceName(true)
            .addServiceUuid(ParcelUuid(SERVICE_UUID))
            .build()
    
        advertiser = BluetoothAdapter.getDefaultAdapter().bluetoothLeAdvertiser
        advertiser?.startAdvertising(settings, data, advertiseCallback)
    }

    private fun startFullAdvertising(token: String, deviceName: String) {
        BluetoothAdapter.getDefaultAdapter().name = deviceName
        startGattServer(token)
        startAdvertising()
    }

    private val advertiseCallback = object : AdvertiseCallback() {
        override fun onStartSuccess(settingsInEffect: AdvertiseSettings) {
            super.onStartSuccess(settingsInEffect)
            Log.d("BLE", "Advertising started successfully")
        }

        override fun onStartFailure(errorCode: Int) {
            super.onStartFailure(errorCode)
            Log.e("BLE", "Advertising failed: $errorCode")
        }
    }
}
