import 'dart:io';

import 'package:music_album_catalog/music_album_catalog.dart';

/// Запускає каталог з аргументами командного рядка.
Future<void> main(List<String> args) async {
  exitCode = await runCatalog(args, output: stdout, errors: stderr);
}
