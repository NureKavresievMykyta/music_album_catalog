import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../catalog/validator.dart';
import '../models/album.dart';

/// Файловий каталог із перевіркою записів перед заміною JSON.
class FileRepository {
  /// Відкриває каталог за вказаним шляхом.
  FileRepository([String? path])
    : file = File(path ?? p.join('data', 'albums.json'));

  /// Файл із масивом альбомів.
  final File file;

  void _check(Album album, Set<String> ids) {
    final issues = validateAlbum(album, today: DateTime.now());
    if (issues.isNotEmpty) throw FormatException(issues.join(' '));
    if (!ids.add(album.id)) {
      throw FormatException('Повторний альбом: ${album.fullTitle}');
    }
  }

  /// Читає JSON і перевіряє типи, допустимість значень та унікальність.
  Future<List<Album>> loadAll() async {
    final Object? data = jsonDecode(await file.readAsString());
    if (data is! List<Object?>) {
      throw const FormatException('Очікується масив альбомів.');
    }
    final ids = <String>{};
    final albums = <Album>[];
    for (final entry in data) {
      if (entry is! Map<String, Object?>) {
        throw const FormatException('Очікується об’єкт альбому.');
      }
      final album = Album.fromJson(entry);
      _check(album, ids);
      albums.add(album);
    }
    return albums;
  }

  /// Додає альбом, створюючи файл за потреби.
  Future<void> add(Album album) async {
    await _append(Stream.value(album));
  }

  /// Імпортує рядки CSV з роздільником «;» без заголовка.
  Future<int> importCsv(File source) {
    final lines = source
        .openRead()
        .transform(utf8.decoder)
        .transform(const LineSplitter());
    return _append(lines.map(Album.fromCsv));
  }

  Future<int> _append(Stream<Album> incoming) async {
    final existing = await file.exists() ? await loadAll() : <Album>[];
    final ids = existing.map((a) => a.id).toSet();
    await file.parent.create(recursive: true);
    final temp = await file.parent.createTemp('.catalog-');
    final staged = File(p.join(temp.path, 'albums.json'));
    var count = 0;
    Stream<String> encode() async* {
      yield '[';
      var first = true;
      for (final album in existing) {
        if (!first) yield ',';
        yield '\n${jsonEncode(album.toJson())}';
        first = false;
      }
      try {
        await for (final album in incoming) {
          _check(album, ids);
          if (!first) yield ',';
          yield '\n${jsonEncode(album.toJson())}';
          first = false;
          count++;
        }
      } on FormatException catch (error) {
        throw FormatException('Запис ${count + 1}: ${error.message}');
      }
      yield '\n]\n';
    }

    try {
      await encode().transform(utf8.encoder).pipe(staged.openWrite());
      if (count > 0) await staged.rename(file.path);
      return count;
    } finally {
      await temp.delete(recursive: true);
    }
  }
}
