import 'dart:convert';

import 'package:http/http.dart' as http;

/// Метадані видання з iTunes без обов’язкових для локального каталогу полів.
typedef AlbumMatch = ({String artist, String title, int year, int tracks});

/// Сервер відповів кодом поза діапазоном 2xx.
final class SearchHttpException implements Exception {
  /// Зберігає код відповіді сервера.
  const SearchHttpException(this.status);

  /// Код відповіді HTTP.
  final int status;
}

AlbumMatch _decode(Object? item) {
  if (item case {
    'artistName': String artist,
    'collectionName': String title,
    'releaseDate': String date,
    'trackCount': int tracks,
  }) {
    final released = DateTime.tryParse(date);
    if (released != null &&
        artist.trim().isNotEmpty &&
        title.trim().isNotEmpty &&
        tracks >= 0) {
      return (
        artist: artist,
        title: title,
        year: released.year,
        tracks: tracks,
      );
    }
  }
  throw const FormatException('Некоректні поля альбому.');
}

/// Шукає видання за виконавцем. Клієнт закриває код, який його створив.
Future<List<AlbumMatch>> searchAlbums(
  http.Client client,
  String artist, {
  required int limit,
  Duration timeout = const Duration(seconds: 15),
}) async {
  final uri = Uri.https('itunes.apple.com', '/search', {
    'term': artist,
    'entity': 'album',
    'attribute': 'artistTerm',
    'limit': '$limit',
  });
  final response = await client.get(uri).timeout(timeout);
  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw SearchHttpException(response.statusCode);
  }
  final Object? body = jsonDecode(utf8.decode(response.bodyBytes));
  if (body case {'results': List<Object?> items}) {
    return items.map(_decode).take(limit).toList();
  }
  throw const FormatException('Очікується масив results.');
}
