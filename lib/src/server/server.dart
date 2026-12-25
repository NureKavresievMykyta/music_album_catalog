import 'dart:io';

import 'package:args/args.dart';
import 'package:shelf/shelf_io.dart' as io;

import '../repositories/file_repository.dart';
import 'handler.dart';

/// Запускає локальний HTTP-сервіс з параметрами --port і --file.
Future<void> runServer(List<String> args) async {
  final parser = ArgParser()
    ..addOption('port', defaultsTo: '8080', help: 'Порт HTTP-сервера')
    ..addOption('file', help: 'Шлях до JSON-каталогу')
    ..addFlag('help', abbr: 'h', negatable: false);
  try {
    final options = parser.parse(args);
    if (options.flag('help')) {
      stdout.writeln(parser.usage);
      return;
    }
    final port = int.tryParse(options.option('port') ?? '');
    if (options.rest.isNotEmpty || port == null || port < 0 || port > 65535) {
      throw const FormatException('Перевірте аргументи та номер порту.');
    }
    final repo = FileRepository(options.option('file'));
    final server = await io.serve(
      buildHandler(repo),
      InternetAddress.loopbackIPv4,
      port,
    );
    stdout.writeln('http://${server.address.address}:${server.port}/items');
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = 64;
  } on SocketException catch (error) {
    stderr.writeln('Не вдалося запустити сервер: ${error.message}');
    exitCode = 74;
  }
}
