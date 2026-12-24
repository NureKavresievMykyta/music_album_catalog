import 'dart:async';

import '../models/album.dart';

/// Відбирає перші [limit] назв альбомів, виданих з [year] включно.
Stream<String> recentTitles(
  Stream<Album> albums, {
  int year = 2000,
  int limit = 3,
}) => albums.where((a) => a.year >= year).map((a) => a.fullTitle).take(limit);

/// Видає альбоми з помилкою читання після першого запису.
Stream<Album> interruptedCatalog(Iterable<Album> albums) async* {
  for (final (index, album) in albums.indexed) {
    yield album;
    if (index == 0) {
      yield* Stream<Album>.error(const FormatException('Пошкоджений запис'));
    }
  }
}

/// Слухає скінченний потік до завершення, включно з подіями після помилки.
Future<void> listenToAlbums(
  Stream<Album> stream, {
  required void Function(Album) onAlbum,
  required void Function(Object) onFailure,
}) async {
  final done = Completer<void>();
  final StreamSubscription<Album> subscription = stream.listen(
    onAlbum,
    onError: onFailure,
    onDone: done.complete,
    cancelOnError: false,
  );
  try {
    await done.future;
  } finally {
    await subscription.cancel();
  }
}
