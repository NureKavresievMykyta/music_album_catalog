import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../catalog/validator.dart';
import '../models/album.dart';
import '../repositories/file_repository.dart';

const _jsonType = 'application/json; charset=utf-8';
const _maxBody = 64 * 1024;

Response _json(int status, Object body, {String? location}) => Response(
  status,
  body: jsonEncode(body),
  headers: {'content-type': _jsonType, 'location': ?location},
);

Response _error(int status, String message) =>
    _json(status, {'error': message});

// Ключ Album містить косі риски. У URL він має займати один сегмент.
String _id(Album album) =>
    base64Url.encode(utf8.encode(album.id)).replaceAll('=', '');
Map<String, Object> _item(Album album) => {'id': _id(album), ...album.toJson()};

/// Створює обробник HTTP-запитів для спільного файлового каталогу.
Handler buildHandler(FileRepository repo, {void Function(String) log = print}) {
  Future<void> pending = Future.value();

  Future<Response> list(Request request) async {
    final params = request.url.queryParameters;
    final artist = params['artist']?.trim().toLowerCase();
    final raw = params['year'];
    final year = raw == null ? null : int.tryParse(raw, radix: 10);
    if (artist == '' || (raw != null && (year == null || year < 1))) {
      return _error(400, 'Перевірте параметри artist і year.');
    }
    final albums = await repo.loadAll();
    return _json(
      200,
      albums
          .where(
            (a) =>
                (artist == null || a.artist.toLowerCase() == artist) &&
                (year == null || a.year == year),
          )
          .map(_item)
          .toList(),
    );
  }

  Future<Response> find(Request request, String id) async {
    for (final album in await repo.loadAll()) {
      if (_id(album) == id) return _json(200, _item(album));
    }
    return _error(404, 'Альбом не знайдено.');
  }

  Future<Response> save(Album album) async {
    if (await repo.file.exists() &&
        (await repo.loadAll()).any((a) => a.id == album.id)) {
      return _error(409, 'Альбом уже існує.');
    }
    await repo.add(album);
    return _json(201, _item(album), location: '/items/${_id(album)}');
  }

  Future<Response> create(Request request) async {
    final bytes = <int>[];
    await for (final chunk in request.read()) {
      if (bytes.length + chunk.length > _maxBody) {
        return _error(413, 'Завеликий запит.');
      }
      bytes.addAll(chunk);
    }
    final Album album;
    try {
      final Object? body = jsonDecode(utf8.decode(bytes));
      if (body is! Map<String, Object?>) {
        return _error(400, 'Очікується об’єкт JSON.');
      }
      album = Album.fromJson(body);
    } on FormatException catch (error) {
      return _error(400, error.message);
    }
    final issues = validateAlbum(album, today: DateTime.now());
    if (issues.isNotEmpty) return _error(400, issues.join(' '));
    // Одночасні POST не повинні перезаписувати зміни один одного.
    final result = pending.then((_) => save(album));
    pending = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  final router =
      Router(notFoundHandler: (_) => _error(404, 'Маршрут не знайдено.'))
        ..get('/items', list)
        ..get('/items/<id>', find)
        ..post('/items', create);
  return const Pipeline()
      .addMiddleware(logRequests(logger: (message, isError) => log(message)))
      .addMiddleware(
        (inner) => (request) async {
          try {
            return await inner(request);
          } on FileSystemException {
            return _error(500, 'Помилка доступу до каталогу.');
          } on FormatException {
            return _error(500, 'Пошкоджений файл каталогу.');
          }
        },
      )
      .addHandler(router.call);
}
