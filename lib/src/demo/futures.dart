import 'dart:async';

import '../models/album.dart';
import '../repositories/async_repository.dart';
import '../repositories/repository.dart';

const _sampleSize = 3;

/// Порівнює завантаження тих самих альбомів та обробку помилок групи.
Future<void> demonstrateFutures(Repository<Album> albums) async {
  if (albums.length < _sampleSize) return;
  final sample = albums.items.take(_sampleSize).toList();
  final repo = AsyncRepository<Album>(storage: albums);
  final watch = Stopwatch()..start();
  for (final album in sample) {
    await repo.load(album.id);
  }
  watch.stop();
  print('\n$_sampleSize завантаження по ${repo.delay.inMilliseconds} мс');
  print('Послідовно: ${watch.elapsedMilliseconds} мс');
  watch
    ..reset()
    ..start();
  final loaded = await Future.wait(sample.map((album) => repo.load(album.id)));
  watch.stop();
  print('Одночасно: ${watch.elapsedMilliseconds} мс');
  print('Завантажено: ${loaded.map((a) => a?.title).join(', ')}');

  // Для кожного досліду друга операція додає дублікат у нове сховище.
  List<Future<String>> batch() {
    final storage = Repository<Album>()..add(sample[1]);
    final target = AsyncRepository<Album>(storage: storage);
    Future<String> store(Album album) async {
      await target.save(album);
      return album.title;
    }

    return sample.map(store).toList();
  }

  try {
    await Future.wait(batch());
  } on StateError catch (error) {
    print('Future.wait: ${error.message}');
  }
  try {
    await batch().wait;
  } on ParallelWaitError<List<String?>, List<AsyncError?>> catch (error) {
    print('Список.wait:');
    for (final (i, value) in error.values.indexed) {
      print('${i + 1}. ${value ?? error.errors[i]?.error}');
    }
  }
}
