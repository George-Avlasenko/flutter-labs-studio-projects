import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';

class RemoteConfigService {
  static final RemoteConfigService _instance = RemoteConfigService._internal();
  factory RemoteConfigService() => _instance;
  RemoteConfigService._internal();

  static FirebaseRemoteConfig? _remoteConfig;
  
  // Преобразование hex строки в Color
  static Color hexToColor(String hexString) {
    try {
      // Удаляем # если есть
      String hex = hexString.replaceAll('#', '');
      
      // Если строка неполная, добавляем FF в начало (opacity)
      if (hex.length == 6) {
        hex = 'FF$hex';
      }
      
      // Конвертируем hex в int и создаем Color
      final int colorValue = int.parse(hex, radix: 16);
      return Color(colorValue);
    } catch (e) {
      debugPrint('❌ Ошибка преобразования hex "$hexString" в Color: $e');
      // Возвращаем белый цвет по умолчанию
      return Colors.white;
    }
  }

  Future<void> init() async {
    try {
      debugPrint('═══════════════════════════════════════');
      debugPrint('🔄 Remote Config: Инициализация');
      debugPrint('═══════════════════════════════════════');
      
      _remoteConfig = FirebaseRemoteConfig.instance;
      await _remoteConfig!.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: Duration.zero, // Отключаем кеширование (0 для разработки)
      ));

      await _remoteConfig!.setDefaults({
        'like_button_enabled': true,
        'primary_color': '#FFFFFF', // Белый по умолчанию
      });
      
      debugPrint('📋 Значения по умолчанию:');
      debugPrint('  - like_button_enabled: true');
      debugPrint('  - primary_color: #FFFFFF (hex формат)');

      try {
        debugPrint('🔍 Запрос к Remote Config...');
        final activated = await _remoteConfig!.fetchAndActivate();
        debugPrint('✅ Remote Config загружен (activated: $activated)');
        
        _logCurrentValues();
      } catch (e) {
        // Используем значения по умолчанию
        debugPrint('❌ RemoteConfig fetchAndActivate error: $e');
        debugPrint('📋 Используются значения по умолчанию');
      }
    } catch (e) {
      debugPrint('❌ RemoteConfig init error: $e');
      // Оставляем _remoteConfig как null, методы будут использовать значения по умолчанию
    }
  }
  
  void _logCurrentValues() {
    if (_remoteConfig == null) return;
    
    final likeButtonEnabled = _remoteConfig!.getBool('like_button_enabled');
    final primaryColor = _remoteConfig!.getString('primary_color');
    
    debugPrint('═══════════════════════════════════════');
    debugPrint('📊 Текущие значения Remote Config:');
    debugPrint('═══════════════════════════════════════');
    debugPrint('  like_button_enabled: $likeButtonEnabled (${likeButtonEnabled.runtimeType})');
    debugPrint('  primary_color: "$primaryColor" (${primaryColor.runtimeType})');
    debugPrint('═══════════════════════════════════════');
  }

  bool get isLikeButtonEnabled {
    final value = _remoteConfig?.getBool('like_button_enabled') ?? true;
    debugPrint('🔍 Remote Config: get isLikeButtonEnabled → $value');
    return value;
  }

  String get primaryColor {
    final value = _remoteConfig?.getString('primary_color') ?? '#FFFFFF';
    debugPrint('🔍 Remote Config: get primaryColor → "$value" (hex)');
    return value;
  }
  
  // Получить Color из hex строки
  Color get primaryColorAsColor {
    final hexValue = primaryColor;
    final color = hexToColor(hexValue);
    debugPrint('🎨 Remote Config: hex "$hexValue" → Color($color)');
    return color;
  }

  Future<void> fetchAndActivate() async {
    if (_remoteConfig != null) {
      try {
        debugPrint('═══════════════════════════════════════');
        debugPrint('🔄 Remote Config: Запрос fetchAndActivate()');
        debugPrint('═══════════════════════════════════════');
        
        final activated = await _remoteConfig!.fetchAndActivate();
        debugPrint('✅ Remote Config обновлен (activated: $activated)');
        
        _logCurrentValues();
      } catch (e) {
        debugPrint('❌ RemoteConfig fetchAndActivate error: $e');
      }
    } else {
      debugPrint('⚠️ RemoteConfig не инициализирован');
    }
  }
}

