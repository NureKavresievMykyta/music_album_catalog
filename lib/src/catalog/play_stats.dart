import 'dart:isolate';
import 'dart:math';

/// Підсумки змодельованих повних прослуховувань альбомів.
typedef PlayStats = ({int seconds, int tracks});

/// Підраховує час і кількість треків без зберігання всього журналу.
PlayStats simulatePlays(List<PlayStats> catalog, int count, {int seed = 42}) {
  RangeError.checkNotNegative(count, 'count');
  if (catalog.isEmpty && count > 0) {
    throw ArgumentError('Для моделювання потрібен хоча б один альбом');
  }
  final random = Random(seed);
  var seconds = 0;
  var tracks = 0;
  for (var i = 0; i < count; i++) {
    final album = catalog[random.nextInt(catalog.length)];
    seconds += album.seconds;
    tracks += album.tracks;
  }
  return (seconds: seconds, tracks: tracks);
}

/// Виконує те саме моделювання в окремому ізоляті.
Future<PlayStats> simulateInIsolate(List<PlayStats> catalog, int count) =>
    Isolate.run(() => simulatePlays(catalog, count));

int _counter = 0;

/// Перевіряє незалежність глобальних змінних у двох ізолятах.
Future<({int before, int inside, int after})> checkIsolation() async {
  final before = _counter;
  final inside = await Isolate.run(() => ++_counter);
  return (before: before, inside: inside, after: _counter);
}
