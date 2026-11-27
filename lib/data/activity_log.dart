import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Plain-text log file (activity_log.txt) with one line per action in the app.
class ActivityLog {
  static const String _fileName = 'activity_log.txt';

  Future<File> _file() async {
    final documents = await getApplicationDocumentsDirectory();
    return File('${documents.path}/$_fileName');
  }

  /// Appends one line with the current date and time. Never throws.
  Future<void> write(String message) async {
    try {
      final file = await _file();
      final now = DateTime.now().toIso8601String().substring(0, 19).replaceFirst('T', ' ');
      await file.writeAsString('$now | $message\n', mode: FileMode.append, flush: true);
    } catch (e) {
      // The log is only informative; a failure must not stop the app.
    }
  }

  /// Returns every line of the file, newest first. Empty if the file does not exist yet.
  Future<List<String>> readAll() async {
    final file = await _file();
    if (!await file.exists()) return [];
    final lines = await file.readAsLines();
    return lines.where((line) => line.trim().isNotEmpty).toList().reversed.toList();
  }
}
