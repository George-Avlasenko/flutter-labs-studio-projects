import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/pizza_entity.dart';

class FileService {
  int counter = 1;

  // Получаем все директории с info
  Future<Map<String, String>> getDirectoriesWithInfo() async {
    final Map<String, String> res = {};

    Future<void> tryAdd(String key, Future<String?> Function() func) async {
      try {
        final path = await func();
        res[key] = path ?? 'не доступна';
      } catch (e) {
        res[key] = 'не доступна';
      }
    }

    await tryAdd('temporary', () async => (await getTemporaryDirectory()).path);
    await tryAdd('appSupport', () async => (await getApplicationSupportDirectory()).path);
    await tryAdd('appLibrary', () async => (await getLibraryDirectory())?.path);
    await tryAdd('appDocuments', () async => (await getApplicationDocumentsDirectory()).path);

    await tryAdd('appCache', () async => (await getApplicationCacheDirectory()).path);

    await tryAdd('externalStorage', () async => (await getExternalStorageDirectory())?.path);
    await tryAdd('externalCacheDirs', () async => (await getExternalCacheDirectories())?.first.path);
    await tryAdd('externalStorageDirs', () async => (await getExternalStorageDirectories())?.first.path);
    await tryAdd('downloads', () async => (await getDownloadsDirectory())?.path);

    return res;
  }

  // Только доступные директории
  Future<Map<String, String>> getAvailableDirectories() async {
    final dirs = await getDirectoriesWithInfo();
    final available = <String, String>{};
    dirs.forEach((key, value) {
      if (!value.startsWith('не доступна')) available[key] = value;
    });
    return available;
  }

  // Сохраняем PizzaEntity в указанную директорию через изолят
  Future<void> writePizzaToDirectoryIsolate(PizzaEntity pizza, String path) async {
    final filePath = '$path/pizza_${pizza.name}-${counter}_${pizza.flavor}-${counter}.json';
    final jsonData = jsonEncode(pizza.toMap());
    counter++;
    await writeUsingIsolate(filePath, jsonData);
  }

  // Сохраняем PizzaEntity во все доступные директории через изолят
  Future<void> writePizzaInAllDirs(PizzaEntity pizza) async {
    final dirs = await getAvailableDirectories();
    for (final entry in dirs.entries) {
      await writePizzaToDirectoryIsolate(pizza, entry.value);
    }
  }

  // Читаем PizzaEntity из файла
  Future<PizzaEntity> readPizzaFromFile(File file) async {
    final txt = await file.readAsString();
    final Map<String, dynamic> m = jsonDecode(txt);
    return PizzaEntity.fromMap(m);
  }

  // Демонстрация использования изолята
  static Future<void> heavyWrite(Map<String, dynamic> args) async {
    final String path = args['path'];
    final String content = args['content'];
    final file = File(path);
    await file.writeAsString(content);
  }

  Future<void> writeUsingIsolate(String path, String content) async {
    await compute(heavyWrite, {'path': path, 'content': content});
  }
}
