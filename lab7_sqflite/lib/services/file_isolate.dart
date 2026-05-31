import 'dart:io';

// Функция, которая будет выполняться в изоляте
Future<void> heavyWrite(Map<String, dynamic> args) async {
  final String path = args['path'];
  final String content = args['content'];

  final file = File(path);
  await file.writeAsString(content);
}
