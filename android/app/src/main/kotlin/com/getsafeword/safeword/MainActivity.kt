package app.safeword.mobile

import android.bluetooth.*
import android.bluetooth.BluetoothDevice
import android.bluetooth.le.*
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.wifi.WifiManager
import android.os.ParcelUuid
import android.util.Log
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel
import java.util.*

class MainActivity : FlutterFragmentActivity() {

    private val SECRETS_CHANNEL = "app.safeword.mobile/secrets"
    private val BLE_CHANNEL = "ble_cxn_and_advertiser"
    private val BLE_PAIRING_CHANNEL = "bluetooth_pairing"
    private val BACKGROUND_AUDIO_CHANNEL = "com.healthyconsent.safeword/background_audio"

    private var gattServer: BluetoothGattServer? = null
    private var advertiser: BluetoothLeAdvertiser? = null
    private var notifyCharacteristic: BluetoothGattCharacteristic? = null

    private val SERVICE_UUID: UUID = UUID.fromString("0000FEED-0000-1000-8000-00805F9B34FB")

    private val connectedDevices = mutableListOf<BluetoothDevice>()

    private var multicastLock: WifiManager.MulticastLock? = null
    private var isPairingReceiverRegistered = false

    private val pairingRequestReceiver =
            object : BroadcastReceiver() {
                override fun onReceive(context: Context?, intent: Intent?) {
                    if (intent?.action == BluetoothDevice.ACTION_PAIRING_REQUEST) {
                        val device: BluetoothDevice? =
                                intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)

                        val pin = intent.getIntExtra(BluetoothDevice.EXTRA_PAIRING_KEY, 0)

                        Log.d("BluetoothPairing", "Pairing request from ${device?.name}, PIN: $pin")

                        device?.setPairingConfirmation(true)
                        abortBroadcast()
                    }
                }
            }

    override fun onPostResume() {
        super.onPostResume()

        // Delay BLE setup by 200ms to avoid early lifecycle issues
        android.os.Handler(mainLooper)
                .postDelayed(
                        {
                            Log.d("BLE", "🔧 onPostResume: Ready to initialize BLE advertiser")

                            // Optionally, check if this is the right time to start
                            // e.g., if a token was passed from Dart
                            // startFullAdvertising(pendingToken)
                        },
                        200
                )
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "multicast_lock")
                .setMethodCallHandler { call, result ->
                    if (call.method == "acquire") {
                        val wifi =
                                applicationContext.getSystemService(Context.WIFI_SERVICE) as
                                        WifiManager
                        multicastLock = wifi.createMulticastLock("wiz_light_lock")
                        multicastLock?.setReferenceCounted(true)
                        multicastLock?.acquire()
                        result.success(true)
                    } else if (call.method == "release") {
                        multicastLock?.release()
                        result.success(true)
                    } else {
                        result.notImplemented()
                    }
                }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECRETS_CHANNEL)
                .setMethodCallHandler { call, result ->
                    when (call.method) {
                        "getSecret" -> {
                            val key = call.argument<String>("key")
                            val value =
                                    when (key) {
                                        "NOONLIGHT_SECRET" -> BuildConfig.NOONLIGHT_SECRET
                                        "ANALYTICS_TOKEN" -> BuildConfig.ANALYTICS_TOKEN
                                        "GOOGLE_MAPS_API_KEY" -> BuildConfig.GOOGLE_MAPS_API_KEY
                                        "DAVOICE_API_KEY" -> BuildConfig.DAVOICE_API_KEY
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

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BLE_PAIRING_CHANNEL)
                .setMethodCallHandler { call, result ->
                    if (call.method == "setupPairingReceiver") {
                        val filter = IntentFilter(BluetoothDevice.ACTION_PAIRING_REQUEST)
                        filter.priority = IntentFilter.SYSTEM_HIGH_PRIORITY
                        registerReceiver(pairingRequestReceiver, filter)
                        isPairingReceiverRegistered = true
                        result.success(null)
                    }
                }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BLE_CHANNEL)
                .setMethodCallHandler { call, result ->
                    when (call.method) {
                        "startAdvertising" -> {
                            val token = call.argument<String>("pairingToken") ?: ""

                            startFullAdvertising(token)
                            result.success(null)
                        }
                        "stopAdvertising" -> {
                            stopGattServer()
                            result.success(null)
                        }
                        "sendData" -> {
                            val data = call.argument<String>("data") ?: ""
                            sendNotifyToAll(data)
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BACKGROUND_AUDIO_CHANNEL)
                .setMethodCallHandler { call, result ->
                    when (call.method) {
                        "setupAndroidForegroundService" -> {
                            // Setup is implicit - service will be started when needed
                            Log.d("BackgroundAudio", "Android foreground service setup acknowledged")
                            result.success(null)
                        }
                        "startForegroundService" -> {
                            val title = call.argument<String>("title") ?: "Safeword Listening"
                            val message = call.argument<String>("message") ?: "Monitoring for safewords in background"

                            val intent = Intent(this, BackgroundAudioService::class.java).apply {
                                action = BackgroundAudioService.ACTION_START
                                putExtra(BackgroundAudioService.EXTRA_TITLE, title)
                                putExtra(BackgroundAudioService.EXTRA_MESSAGE, message)
                            }

                            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
                                startForegroundService(intent)
                            } else {
                                startService(intent)
                            }

                            Log.d("BackgroundAudio", "Foreground service started: $title")
                            result.success(null)
                        }
                        "stopForegroundService" -> {
                            val intent = Intent(this, BackgroundAudioService::class.java).apply {
                                action = BackgroundAudioService.ACTION_STOP
                            }
                            startService(intent)

                            Log.d("BackgroundAudio", "Foreground service stop requested")
                            result.success(null)
                        }
                        "updateNotification" -> {
                            val title = call.argument<String>("title") ?: "Safeword Active"
                            val message = call.argument<String>("message") ?: "Listening for safewords"

                            val intent = Intent(this, BackgroundAudioService::class.java).apply {
                                action = BackgroundAudioService.ACTION_UPDATE_NOTIFICATION
                                putExtra(BackgroundAudioService.EXTRA_TITLE, title)
                                putExtra(BackgroundAudioService.EXTRA_MESSAGE, message)
                            }
                            startService(intent)

                            Log.d("BackgroundAudio", "Notification updated: $title")
                            result.success(null)
                        }
                        "bringToForeground" -> {
                            // On Android, we can bring the app to foreground programmatically
                            val intent = packageManager.getLaunchIntentForPackage(packageName)?.apply {
                                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                            }

                            if (intent != null) {
                                startActivity(intent)
                                Log.d("BackgroundAudio", "Bringing app to foreground")
                                result.success(true)
                            } else {
                                Log.e("BackgroundAudio", "Failed to create launch intent")
                                result.success(false)
                            }
                        }
                        else -> result.notImplemented()
                    }
                }

        // Cache the engine for broadcast receiver access
        FlutterEngineCache.getInstance().put("safeword_engine", flutterEngine)
    }

    private fun startGattServer(token: String) {
        val manager = getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
        gattServer =
                manager.openGattServer(
                        this,
                        object : BluetoothGattServerCallback() {
                            override fun onConnectionStateChange(
                                    device: BluetoothDevice,
                                    status: Int,
                                    newState: Int
                            ) {
                                super.onConnectionStateChange(device, status, newState)
                                if (newState == BluetoothProfile.STATE_CONNECTED) {
                                    connectedDevices.add(device)
                                    Log.d("BLE", "Connected to device: ${device.address}")
                                } else if (newState == BluetoothProfile.STATE_DISCONNECTED) {
                                    connectedDevices.remove(device)
                                    Log.d("BLE", "Disconnected from device: ${device.address}")
                                }
                            }

                            override fun onCharacteristicWriteRequest(
                                    device: BluetoothDevice?,
                                    requestId: Int,
                                    characteristic: BluetoothGattCharacteristic?,
                                    preparedWrite: Boolean,
                                    responseNeeded: Boolean,
                                    offset: Int,
                                    value: ByteArray?
                            ) {
                                val incoming = value?.toString(Charsets.UTF_8)
                                Log.d("BLE", "📩 Received write from ${device?.address}: $incoming")

                                if (responseNeeded) {
                                    gattServer?.sendResponse(
                                            device,
                                            requestId,
                                            BluetoothGatt.GATT_SUCCESS,
                                            offset,
                                            value
                                    )
                                }
                            }
                        }
                )

        val service = BluetoothGattService(SERVICE_UUID, BluetoothGattService.SERVICE_TYPE_PRIMARY)

        notifyCharacteristic =
                BluetoothGattCharacteristic(
                        SERVICE_UUID,
                        BluetoothGattCharacteristic.PROPERTY_NOTIFY or
                                BluetoothGattCharacteristic.PROPERTY_WRITE or
                                BluetoothGattCharacteristic.PROPERTY_READ,
                        BluetoothGattCharacteristic.PERMISSION_WRITE or
                                BluetoothGattCharacteristic.PERMISSION_READ
                )

        val cccd =
                BluetoothGattDescriptor(
                        UUID.fromString("00002902-0000-1000-8000-00805f9b34fb"),
                        BluetoothGattDescriptor.PERMISSION_READ or
                                BluetoothGattDescriptor.PERMISSION_WRITE
                )
        notifyCharacteristic?.addDescriptor(cccd)

        service.addCharacteristic(notifyCharacteristic)
        gattServer?.addService(service)

        Log.d("BLE", "GATT server started")
    }

    private fun stopGattServer() {
        advertiser?.stopAdvertising(advertiseCallback)
        gattServer?.close()
        Log.d("BLE", "Stopped advertising and GATT server")
    }

    private fun startFullAdvertising(token: String) {
        startGattServer(token)
        val tokenBytes = token.toByteArray(Charsets.UTF_8)

        val settings =
                AdvertiseSettings.Builder()
                        .setAdvertiseMode(AdvertiseSettings.ADVERTISE_MODE_LOW_LATENCY)
                        .setTxPowerLevel(AdvertiseSettings.ADVERTISE_TX_POWER_HIGH)
                        .setConnectable(true)
                        .build()

        val serviceUuid = ParcelUuid(SERVICE_UUID)
        val data =
                AdvertiseData.Builder()
                        .addServiceUuid(serviceUuid)
                        .addServiceData(serviceUuid, tokenBytes)
                        .setIncludeDeviceName(false)
                        .build()

        val adapter = BluetoothAdapter.getDefaultAdapter()
        if (adapter == null) {
            Log.e("BLE", "Bluetooth adapter is null. Device might not support BLE.")
            return
        }
        advertiser = adapter.bluetoothLeAdvertiser
        if (advertiser == null) {
            Log.e("BLE", "BluetoothLeAdvertiser is not available.")
            return
        }
        advertiser?.startAdvertising(settings, data, advertiseCallback)
        Log.d("BLE", "🔁 Advertising with service data only (token: $token)")
    }

    private val advertiseCallback =
            object : AdvertiseCallback() {
                override fun onStartSuccess(settingsInEffect: AdvertiseSettings) {
                    super.onStartSuccess(settingsInEffect)
                    Log.d("BLE", "Advertising started successfully")
                }

                override fun onStartFailure(errorCode: Int) {
                    super.onStartFailure(errorCode)
                    Log.e("BLE", "Advertising failed: $errorCode")
                }
            }

    private fun sendNotifyToAll(data: String) {
        val value = data.toByteArray(Charsets.UTF_8)
        notifyCharacteristic?.value = value
        if (gattServer == null || notifyCharacteristic == null) {
            Log.e("BLE", "GATT server or characteristic not initialized, can't run sendNotifyToAll")
            return
        }
        for (device in connectedDevices) {
            gattServer?.notifyCharacteristicChanged(device, notifyCharacteristic, false)
            Log.d("BLE", "📤 Notified ${device.address} with: $data")
        }
    }

    override fun onDestroy() {
        if (isPairingReceiverRegistered) {
            unregisterReceiver(pairingRequestReceiver)
            isPairingReceiverRegistered = false
        }
        super.onDestroy()
    }
}
