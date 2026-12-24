import 'dart:async';

import '../models/album.dart';
import '../catalog/album_streams.dart';
import '../repositories/async_repository.dart';
import '../repositories/repository.dart';

const _eventCount = 3;

/// Демонструє генератор, буферизацію, помилки та види підписки.
Future<void> demonstrateStreams(Repository<Album> albums) async {
  if (albums.isEmpty) return;
  print('\nПотоки каталогу');
  final repo = AsyncRepository<Album>(storage: albums);
  final stream = repo.watchAll(onStart: () => print('Початок тіла async*'));
  print('Потік створено. Підписка через await for');
  await for (final title in recentTitles(stream)) {
    print('Відбір з 2000 року: $title');
  }

  final sample = albums.items.take(_eventCount).toList();
  final controller = StreamController<Album>();
  for (final album in sample) {
    controller.add(album);
  }
  print('Додано до підписки: ${sample.length}');
  final single = controller.stream;
  final reading = listenToAlbums(
    single,
    onAlbum: (a) => print('Отримано: ${a.title}'),
    onFailure: print,
  );
  await controller.close();
  await reading;
  try {
    await listenToAlbums(single, onAlbum: print, onFailure: print);
  } on StateError catch (error) {
    print('Друга підписка: $error');
  }

  final broadcast = StreamController<Album>.broadcast();
  final listeners = [
    for (final name in ['A', 'B'])
      listenToAlbums(
        broadcast.stream,
        onAlbum: (a) => print('Слухач $name: ${a.title}'),
        onFailure: print,
      ),
  ];
  broadcast.add(sample.first);
  await broadcast.close();
  await Future.wait(listeners);

  try {
    await for (final album in interruptedCatalog(sample)) {
      print('await for: ${album.title}');
    }
  } on FormatException catch (error) {
    print('await for: $error');
  }
  await listenToAlbums(
    interruptedCatalog(sample),
    onAlbum: (a) => print('listen: ${a.title}'),
    onFailure: (error) => print('listen: $error'),
  );
}
