package com.example.first_attemp_provider

import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.BatteryManager
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val WIFI_CHANNEL = "wifi_channel"
    private val GEO_CHANNEL = "geo_channel"
    private val BATTERY_CHANNEL = "battery_channel"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            WIFI_CHANNEL
        ).setMethodCallHandler { call, result ->
            if (call.method == "getWifiName") {
                val wifiName = getWifiName()
                result.success(wifiName)
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            GEO_CHANNEL
        ).setMethodCallHandler { call, result ->
            if (call.method == "openMap") {

                val lat = call.argument<String>("lat")?.toDouble() ?: 0.0
                val lon = call.argument<String>("lon")?.toDouble() ?: 0.0

                val gmmIntentUri = Uri.parse("geo:$lat,$lon?q=$lat,$lon")
                val mapIntent = Intent(Intent.ACTION_VIEW, gmmIntentUri)
                mapIntent.setPackage("com.google.android.apps.maps")

                try {
                    startActivity(mapIntent)
                    result.success("Map opened")
                } catch (e: Exception) {
                    result.error("UNAVAILABLE", "Google Maps not installed", null)
                }
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            BATTERY_CHANNEL
        ).setMethodCallHandler { call, result ->
            if (call.method == "getBatteryLevel") {
                val batteryLevel = getBatteryLevel()
                if (batteryLevel != -1) {
                    result.success(batteryLevel)
                } else {
                    result.error("UNAVAILABLE", "Battery level not available", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    @SuppressLint("WifiManagerPotentialLeak")
    private fun getWifiName(): String {
        return try {
            val wifiManager = applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
            val info = wifiManager.connectionInfo
            val ssid = info.ssid ?: "Unknown"
            ssid.removePrefix("\"").removeSuffix("\"")
        } catch (e: Exception) {
            "Unknown"
        }
    }

    private fun getBatteryLevel(): Int {
        val batteryManager = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        return batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
    }
}
