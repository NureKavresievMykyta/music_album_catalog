import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:music_album_catalog/music_album_catalog.dart';
import 'package:test/test.dart';

/// Перевіряє команди без запуску окремого процесу.
void main() {
  group('Командний рядок', () {
    final dir = Directory.systemTemp.createTempSync('cli-fixture-');
    final file = p.join(dir.path, 'albums.json');
    setUpAll(() async {
      await FileRepository(file).importCsv(File(p.join('data', 'albums.csv')));
    });
    tearDownAll(() async {
      await dir.delete(recursive: true);
    });
    Future<({int code, String text, String errors})> run(
      List<String> args,
    ) async {
      final out = StringBuffer();
      final err = StringBuffer();
      final command = args.isNotEmpty && ['list', 'stats'].contains(args.first)
          ? [...args, '--file', file]
          : args;
      final code = await runCatalog(command, output: out, errors: err);
      return (code: code, text: out.toString(), errors: err.toString());
    }

    test('Довідка без аргументів і через --help', () async {
      for (final args in [
        <String>[],
        ['--help'],
        ['list', '-h'],
      ]) {
        final result = await run(args);
        expect(result.code, 0);
        expect(result.text, contains('--limit'));
      }
    });
    test('Фільтри працюють разом і не залежать від регістру', () async {
      final result = await run([
        'list',
        '--artist',
        'daft punk',
        '--year',
        '2001',
      ]);
      expect(result.text, contains('Discovery'));
      expect(result.text, isNot(contains('Homework')));
    });
    test('Ліміт застосовано після фільтрації', () async {
      final result = await run(['list', '-a', 'Radiohead', '-l', '1']);
      expect(result.text.trim().split('\n'), hasLength(1));
      expect(result.text, contains('Radiohead'));
    });
    test('Статистика за всіма коректними записами', () async {
      final result = await run(['stats']);
      expect(result.text, contains('Альбомів: 15'));
      expect(result.text, contains('Треків: 190'));
      expect(result.text, contains('731:36'));
    });
    test('Статистика за виконавцем', () async {
      expect(
        (await run(['stats', '--artist', 'Coldplay'])).text,
        contains('Треків: 34'),
      );
    });
    test('Порожня вибірка', () async {
      expect(
        (await run(['list', '--year', '1900'])).text,
        contains('не знайдено'),
      );
    });
    test('Хибні аргументи повертають помилку', () async {
      for (final args in [
        ['other'],
        ['list', '--limit', '0'],
        ['stats', '--year', 'abc'],
        ['list', '--artist', ' '],
        ['list', '--bad'],
        ['stats', '--limit', '1'],
      ]) {
        final result = await run(args);
        expect(result.code, isNonZero, reason: args.toString());
        expect(result.errors, isNotEmpty);
        expect(result.text, isEmpty);
      }
    });
  });
}
