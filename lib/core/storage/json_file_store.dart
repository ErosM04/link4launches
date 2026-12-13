import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Reads and writes a JSON file inside the app documents directory.
class JsonFileStore {
  final String fileName;

  const JsonFileStore(this.fileName);

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$fileName');
  }

  Future<bool> exists() async => (await _file()).exists();

  Future<String> read() async => (await _file()).readAsString();

  Future<void> write(String content) async =>
      (await _file()).writeAsString(content);
}
