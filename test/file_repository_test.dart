import 'dart:convert';
import 'dart:io';

import 'package:music_album_catalog/music_album_catalog.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Перевіряє обмін даними на тимчасових файлах.
void main() {
  const line = 'Гурт;Назва;2020;Лейбл;12;60:50;2020-02-29';
  final album = Album.fromCsv(line);

  group('JSON', () {
    test('Зворотне перетворення та Unicode', () {
      final json = album.toJson();
      expect(json['durationSeconds'], 3650);
      expect(json['releaseDate'], '2020-02-29');
      expect(Album.fromJson(json), album);
    });
    test('Відсутнє поле', () {
      expect(
        () => Album.fromJson(album.toJson()..remove('artist')),
        throwsFormatException,
      );
    });
    test('Число в рядку', () {
      expect(
        () => Album.fromJson({...album.toJson(), 'year': '2020'}),
        throwsFormatException,
      );
    });
    test('Неможлива календарна дата', () {
      expect(
        () => Album.fromJson({...album.toJson(), 'releaseDate': '2020-02-31'}),
        throwsFormatException,
      );
    });
  });

  group('Файлове сховище', () {
    late Directory dir;
    late FileRepository repo;
    late File csv;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('album-test-');
      repo = FileRepository(p.join(dir.path, 'data', 'albums.json'));
      csv = File(p.join(dir.path, 'input.csv'));
    });
    tearDown(() async {
      await dir.delete(recursive: true);
    });
    test('Відсутній файл', () async {
      await expectLater(repo.loadAll(), throwsA(isA<FileSystemException>()));
    });
    test('Додавання і повторне відкриття', () async {
      await repo.add(album);
      await repo.add(Album.fromCsv(albumLines.first));
      expect(await FileRepository(repo.file.path).loadAll(), [
        album,
        Album.fromCsv(albumLines.first),
      ]);
    });
    test('Дублікат не змінює файл', () async {
      await repo.add(album);
      await expectLater(repo.add(album), throwsFormatException);
      expect(await repo.loadAll(), [album]);
    });
    test('Пошкоджений JSON не перезаписується', () async {
      await repo.file.create(recursive: true);
      for (final raw in [
        '[',
        '{}',
        '[null]',
        jsonEncode([
          {...album.toJson(), 'trackCount': 0},
        ]),
      ]) {
        await repo.file.writeAsString(raw);
        await expectLater(repo.add(album), throwsFormatException);
        expect(await repo.file.readAsString(), raw);
      }
    });
    test('Імпорт CRLF та останнього рядка без переносу', () async {
      await csv.writeAsString('$line\r\n${albumLines.first}');
      expect(await repo.importCsv(csv), 2);
      expect(await repo.loadAll(), [album, Album.fromCsv(albumLines.first)]);
    });
    test('Відхилення всього імпорту після помилки другого рядка', () async {
      await repo.add(album);
      await csv.writeAsString('${albumLines.first}\nпомилка');
      await expectLater(
        repo.importCsv(csv),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'номер',
            contains('2'),
          ),
        ),
      );
      expect(await repo.loadAll(), [album]);
    });
    test('CLI зберігає зміни між викликами', () async {
      final out = StringBuffer();
      final err = StringBuffer();
      Future<int> run(List<String> args) => runCatalog(
        [...args, '--file', repo.file.path],
        output: out,
        errors: err,
      );
      expect(await run(['list']), 74);
      expect(await run(['add', '--record', line]), 0);
      expect(await run(['add', '--record', line]), 65);
      await csv.writeAsString(albumLines.first);
      expect(await run(['import', '--source', csv.path]), 0);
      expect(await run(['stats']), 0);
      expect(out.toString(), contains('Альбомів: 2'));
      expect(err.toString(), contains('Повторний'));
    });
  });
}
