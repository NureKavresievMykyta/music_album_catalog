import '../models/album.dart';
import '../catalog/play_stats.dart';

const _plays = 5000000;

/// Порівнює час моделювання однакового журналу прослуховувань.
Future<void> demonstrateIsolates(Iterable<Album> albums) async {
  final catalog = [
    for (final a in albums)
      (seconds: a.duration.inSeconds, tracks: a.trackCount),
  ];
  if (catalog.isEmpty) return;
  final watch = Stopwatch()..start();
  final direct = simulatePlays(catalog, _plays);
  watch.stop();
  final directTime = watch.elapsedMicroseconds;
  watch
    ..reset()
    ..start();
  final isolated = await simulateInIsolate(catalog, _plays);
  watch.stop();
  if (direct != isolated) {
    throw StateError('Результати моделювання не збігаються');
  }
  print('\nМоделювання прослуховувань: $_plays');
  print('Головний ізолят: $directTime мкс');
  print('Isolate.run: ${watch.elapsedMicroseconds} мкс');
  print('Однакові підсумки: ${direct.tracks} треків, ${direct.seconds} с');
  final (:before, :inside, :after) = await checkIsolation();
  print('Лічильник до запуску: $before, в ізоляті: $inside, після: $after');
}
