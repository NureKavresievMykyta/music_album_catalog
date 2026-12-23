import 'dart:async';

import 'package:music_album_catalog/music_album_catalog.dart';
import 'package:test/test.dart';

/// Перевіряє порядок подій і життєвий цикл потоків каталогу.
void main() {
  group('Потоки альбомів', () {
    final sample = albumLines.take(3).map(Album.fromCsv).toList();
    late AsyncRepository<Album> repo;
    setUp(() async {
      repo = AsyncRepository<Album>(delay: Duration.zero);
      for (final album in sample) {
        await repo.save(album);
      }
    });

    test('Генератор запускається лише після підписки', () async {
      var started = false;
      final stream = repo.watchAll(
        interval: Duration.zero,
        onStart: () => started = true,
      );
      await Future<void>.delayed(Duration.zero);
      expect(started, isFalse);
      await expectLater(stream, emitsInOrder([...sample, emitsDone]));
      expect(started, isTrue);
    });

    test('Порожнє сховище завершує потік без подій', () async {
      await expectLater(AsyncRepository<Album>().watchAll(), emitsDone);
    });

    test('Фільтр включає межу року та обмежує кількість назв', () async {
      final recent = Album.fromCsv(albumLines[3]);
      await repo.save(recent);
      await repo.save(Album.fromCsv(albumLines[4]));
      final titles = recentTitles(
        repo.watchAll(interval: Duration.zero),
        limit: 1,
      );
      await expectLater(titles, emitsInOrder([recent.fullTitle, emitsDone]));
    });

    test('Буфер зберігає порядок, другу підписку відхилено', () async {
      final events = StreamController<Album>();
      for (final album in sample) {
        events.add(album);
      }
      final result = events.stream.toList();
      await events.close();
      await expectLater(result, completion(orderedEquals(sample)));
      await expectLater(
        listenToAlbums(events.stream, onAlbum: (_) {}, onFailure: (_) {}),
        throwsStateError,
      );
    });

    test('Дві активні широкомовні підписки отримують ті самі події', () async {
      final events = StreamController<Album>.broadcast();
      final first = events.stream.toList();
      final second = events.stream.toList();
      events.add(sample.first);
      await events.close();
      expect(await first, [sample.first]);
      expect(await second, [sample.first]);
    });

    test('Помилка не знищує наступні події джерела', () async {
      await expectLater(
        interruptedCatalog(sample),
        emitsInOrder([
          sample.first,
          emitsError(isA<FormatException>()),
          ...sample.skip(1),
          emitsDone,
        ]),
      );
    });

    test('await for завершується на першій помилці', () async {
      final received = <Album>[];
      Future<void> read() async {
        await for (final album in interruptedCatalog(sample)) {
          received.add(album);
        }
      }

      await expectLater(read(), throwsFormatException);
      expect(received, [sample.first]);
    });

    test('listen продовжує читання після помилки', () async {
      final received = <Object>[];
      await listenToAlbums(
        interruptedCatalog(sample),
        onAlbum: received.add,
        onFailure: received.add,
      );
      expect(received, [
        sample.first,
        isA<FormatException>(),
        ...sample.skip(1),
      ]);
    });

    test('take скасовує підписку після досягнення ліміту', () async {
      var cancelled = false;
      final events = StreamController<Album>(
        onCancel: () {
          cancelled = true;
        },
      );
      final result = recentTitles(
        events.stream,
        year: sample.first.year,
        limit: 1,
      ).toList();
      events.add(sample.first);
      expect(await result, [sample.first.fullTitle]);
      expect(cancelled, isTrue);
      await events.close();
    });
  });
}
