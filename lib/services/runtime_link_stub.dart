import 'runtime_link_base.dart';

class StubRuntimeLink implements RuntimeLink {
  @override
  bool get isConnected => false;

  @override
  Future<bool> connect(
      String host, int port, LineHandler onLine, void Function() onGone) async {
    return false;
  }

  @override
  Future<void> send(String line) async {}

  @override
  void close() {}

  @override
  Future<String> writeProgramCsv(String name, List<String> rows) async {
    return 'programs/$name.csv';
  }

  @override
  Future<List<String>?> readCsvLines(String path) async => null;

  @override
  String basename(String path) {
    final parts = path.split(RegExp(r'[\\/]'));
    return parts.isEmpty ? path : parts.last;
  }
}

RuntimeLink createRuntimeLinkImpl() => StubRuntimeLink();
