import 'dart:convert';
import 'dart:io';

import 'package:music_album_catalog/music_album_catalog.dart';
import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

/// Перевіряє маршрути без мережі на окремому каталозі для кожного тесту.
void main() {
  late Directory dir;
  late FileRepository repo;
  late Handler handler;
  final logs = <String>[];
  final album = Album.fromCsv('Гурт;А/Б;2020;Музика;12;45:00;2020-01-02');
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('shelf-test-');
    repo = FileRepository(p.join(dir.path, 'albums.json'));
    await repo.add(Album.fromCsv(albumLines.first));
    logs.clear();
    handler = buildHandler(repo, log: logs.add);
  });
  tearDown(() async {
    await dir.delete(recursive: true);
  });
  Future<Response> request(String path, {String? body}) async {
    final response = await handler(
      Request(
        body == null ? 'GET' : 'POST',
        Uri.parse('http://localhost$path'),
        body: body,
        headers: {'content-type': 'application/json; charset=utf-8'},
      ),
    );
    expect(response.headers['content-type'], 'application/json; charset=utf-8');
    return response;
  }

  Future<Response> post(Album a) =>
      request('/items', body: jsonEncode(a.toJson()));

  test('Список і журнал запитів', () async {
    final r = await request('/items');
    expect(r.statusCode, 200);
    expect(jsonDecode(await r.readAsString()), hasLength(1));
    expect(logs.join(), contains('GET'));
  });
  test('Фільтри за виконавцем і роком', () async {
    await post(album);
    final r = await request('/items?artist=гурт&year=2020');
    final list = jsonDecode(await r.readAsString()) as List<Object?>;
    expect(list.single, containsPair('title', 'А/Б'));
    expect(
      await (await request('/items?artist=гурт&year=1963')).readAsString(),
      '[]',
    );
  });
  test('Некоректний рік', () async {
    expect((await request('/items?year=abc')).statusCode, 400);
  });
  test('Створення, Location, UTF-8 і повторне відкриття файлу', () async {
    final r = await post(album);
    expect(r.statusCode, 201);
    final path = r.headers['location'] as String;
    expect(path, matches(r'^/items/[A-Za-z0-9_-]+$'));
    final found = await request(path);
    expect(found.statusCode, 200);
    expect(await found.readAsString(), await r.readAsString());
    expect((await FileRepository(repo.file.path).loadAll()).last, album);
  });
  test('Відсутній альбом', () async {
    expect((await request('/items/unknown')).statusCode, 404);
  });
  test('Некоректне тіло не змінює каталог', () async {
    for (final body in [
      '{',
      '[]',
      '{}',
      jsonEncode({...album.toJson(), 'trackCount': 0}),
    ]) {
      expect((await request('/items', body: body)).statusCode, 400);
    }
    expect(await repo.loadAll(), hasLength(1));
  });
  test('Дублікат', () async {
    final results = await Future.wait([post(album), post(album)]);
    expect(results.map((r) => r.statusCode), unorderedEquals([201, 409]));
    expect(await repo.loadAll(), hasLength(2));
  });
  test('Паралельне створення різних альбомів', () async {
    final results = await Future.wait([
      post(album),
      post(Album.fromCsv(albumLines[1])),
    ]);
    expect(results.map((r) => r.statusCode), everyElement(201));
    expect(await repo.loadAll(), hasLength(3));
  });
  test('Завелике тіло', () async {
    expect((await request('/items', body: 'x' * 65537)).statusCode, 413);
  });
  test('Пошкоджений файл не перезаписується', () async {
    await repo.file.writeAsString('{');
    expect((await post(album)).statusCode, 500);
    expect(await repo.file.readAsString(), '{');
  });
}
