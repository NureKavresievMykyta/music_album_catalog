import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:music_album_catalog/music_album_catalog.dart';
import 'package:test/test.dart';

class _Client extends MockClient {
  _Client(super.handler);
  bool closed = false;
  @override
  void close() {
    closed = true;
    super.close();
  }
}

/// Перевіряє пошук без зовнішнього з’єднання.
void main() {
  const artist = 'Гурт & Friends';
  const args = ['search', '--artist', artist, '--limit', '1'];

  Future<void> check(
    MockClientHandler handler,
    int expected,
    String message,
  ) async {
    final client = _Client(handler);
    final out = StringBuffer();
    final err = StringBuffer();
    final code = await runCatalog(
      args,
      output: out,
      errors: err,
      createClient: () => client,
    );
    expect(client.closed, isTrue);
    expect(code, expected);
    expect((code == 0 ? out : err).toString(), contains(message));
    expect((code == 0 ? err : out).isEmpty, isTrue);
  }

  test('GET, кодування параметрів і декодування UTF-8', () async {
    await check(
      (request) async {
        expect(request.method, 'GET');
        expect(request.url.host, 'itunes.apple.com');
        expect(request.url.queryParameters, {
          'term': artist,
          'entity': 'album',
          'attribute': 'artistTerm',
          'limit': '1',
        });
        final data = {
          'results': [
            {
              'artistName': artist,
              'collectionName': 'Літо',
              'releaseDate': '2020-01-01T00:00:00Z',
              'trackCount': 12,
            },
          ],
        };
        return http.Response.bytes(utf8.encode(jsonEncode(data)), 200);
      },
      0,
      '$artist - Літо (2020) | Треків: 12',
    );
  });
  test(
    'Порожній список',
    () => check(
      (_) async => http.Response('{"results":[]}', 200),
      0,
      'не знайдено',
    ),
  );
  test(
    'HTTP перевіряється до декодування',
    () => check((_) async => http.Response('busy', 503), 74, 'HTTP 503'),
  );
  test(
    'Некоректний JSON',
    () =>
        check((_) async => http.Response('{', 200), 65, 'Некоректна відповідь'),
  );
  test(
    'Бракує полів',
    () => check(
      (_) async => http.Response('{"results":[{}]}', 200),
      65,
      'поля альбому',
    ),
  );
  test(
    'Відсутність мережі',
    () => check(
      (_) async => throw const SocketException('offline'),
      74,
      'offline',
    ),
  );
  test(
    'Помилка клієнта',
    () =>
        check((_) async => throw http.ClientException('failed'), 74, 'failed'),
  );
  test(
    'Тайм-аут',
    () => check(
      (_) async => throw TimeoutException('timeout'),
      74,
      'час очікування',
    ),
  );
  test('Перевірка аргументів перед запитом', () async {
    for (final input in [
      ['search'],
      ['search', '-a', ' '],
      ['search', '-a', 'ABC', '-l', '201'],
    ]) {
      expect(
        await runCatalog(
          input,
          output: StringBuffer(),
          errors: StringBuffer(),
          createClient: () => fail('Зайвий запит'),
        ),
        64,
      );
    }
  });
}
