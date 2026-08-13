import 'dart:async';

typedef LineHandler = void Function(String line);

abstract class RuntimeLink {
  bool get isConnected;
  Future<bool> connect(
      String host, int port, LineHandler onLine, void Function() onGone);
  Future<void> send(String line);
  void close();
  Future<String> writeProgramCsv(String name, List<String> rows);
  Future<List<String>?> readCsvLines(String path);
  String basename(String path);
}
