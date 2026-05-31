import 'dart:io';

import 'package:flutter/material.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class WifiPage extends StatefulWidget {
  const WifiPage({super.key});

  @override
  State<WifiPage> createState() => _WifiPageState();
}

class _WifiPageState extends State<WifiPage> {
  String ssid = "Нажми кнопку";

  final MethodChannel _wifiChannel = const MethodChannel("wifi_channel");
  final MethodChannel _geoChannel = const MethodChannel("geo_channel");
  final MethodChannel _batteryChannel = const MethodChannel("battery_channel");

  final TextEditingController latController =
  TextEditingController(text: "53.893009");
  final TextEditingController lonController =
  TextEditingController(text: "27.567444");

  int batteryLevel = 0;
  File? _image;

  // === Wi-Fi ===
  Future<void> requestSsid() async {
    setState(() => ssid = "Загрузка...");

    try {
      final String result =
          await _wifiChannel.invokeMethod("getWifiName") ?? "Unknown";
      setState(() => ssid = result);
    } catch (e) {
      setState(() => ssid = "Ошибка");
    }
  }


  // === Карта ===
  Future<void> openMap() async {
    final lat = latController.text.trim();
    final lon = lonController.text.trim();

    if (lat.isEmpty || lon.isEmpty) return;

    try {
      await _geoChannel.invokeMethod("openMap", {"lat": lat, "lon": lon});
    } catch (e) {
      print("Error opening map: $e");
    }
  }

  // === Батарея ===
  Future<void> getBatteryLevel() async {
    try {
      final int level =
          await _batteryChannel.invokeMethod<int>("getBatteryLevel") ?? 0;
      setState(() {
        batteryLevel = level;
      });
    } catch (e) {
      print("Failed to get battery level: $e");
    }
  }

  // === Камера ===
  Future<void> pickImage() async {
    final picker = ImagePicker();
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      setState(() {
        _image = File(photo.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Wi-Fi, Map, Battery, Camera")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // === Wi-Fi ===
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(ssid, style: const TextStyle(fontSize: 26)),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: requestSsid,
                      child: const Text("Получить название Wi-Fi"),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // === Карта ===
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: latController,
                      decoration: const InputDecoration(labelText: "Широта"),
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: lonController,
                      decoration: const InputDecoration(labelText: "Долгота"),
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: openMap,
                      child: const Text("Открыть карту"),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // === Батарея ===
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text("Battery: $batteryLevel%"),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: getBatteryLevel,
                      child: const Text("Узнать уровень батареи"),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // === Камера ===
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ElevatedButton(
                      onPressed: pickImage,
                      child: const Text("Сделать фото"),
                    ),
                    const SizedBox(height: 12),
                    _image != null
                        ? Image.file(_image!, height: 200)
                        : const Text("Фото не выбрано"),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
