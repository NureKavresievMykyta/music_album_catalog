import 'dart:io';

import 'package:music_album_catalog/music_album_catalog.dart';
import 'package:path/path.dart' as p;

const _size = 100000;

/// Створює тимчасову вибірку та перевіряє повноту імпорту.
Future<void> main() async {
  final dir = await Directory.systemTemp.createTemp('catalog-benchmark-');
  try {
    final source = File(p.join(dir.path, 'large.csv'));
    final sink = source.openWrite();
    try {
      for (var i = 1; i <= _size; i++) {
        sink.writeln('Гурт;Альбом $i;2020;Лейбл;10;40:00;2020-01-01');
        if (i % 1000 == 0) await sink.flush();
      }
    } finally {
      await sink.close();
    }
    final repo = FileRepository(p.join(dir.path, 'albums.json'));
    final watch = Stopwatch()..start();
    final imported = await repo.importCsv(source);
    watch.stop();
    print('CSV: ${await source.length()} байтів');
    print('Імпортовано: $imported за ${watch.elapsedMilliseconds} мс');
    final saved = await repo.loadAll();
    if (imported != _size ||
        saved.length != _size ||
        saved.first.title != 'Альбом 1' ||
        saved.last.title != 'Альбом $_size') {
      throw StateError('Не збігаються результати імпорту');
    }
    print('Прочитано з JSON: ${saved.length}');
  } finally {
    await dir.delete(recursive: true);
  }
}
