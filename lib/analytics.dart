import 'album.dart';

/// Відбирає альбоми, випущені з [year] включно.
Iterable<Album> releasedSince(Iterable<Album> albums, int year) =>
    albums.where(releasedFrom(year));

/// Формує підписи для переліку альбомів.
Iterable<String> albumTitles(Iterable<Album> albums) =>
    albums.map((album) => '${album.artist} — ${album.title}');

/// Обчислює загальну кількість треків.
int totalTracks(Iterable<Album> albums) => albums
    .map((album) => album.trackCount)
    .fold<int>(0, (sum, count) => sum + count);

/// Додає тривалості альбомів без округлення секунд.
Duration totalDuration(Iterable<Album> albums) => albums
    .map((album) => album.duration)
    .fold(Duration.zero, (sum, duration) => sum + duration);

/// Групує альбоми за виконавцем у порядку першої появи.
Map<String, List<Album>> groupByArtist(Iterable<Album> albums) {
  final groups = <String, List<Album>>{};
  for (final album in albums) {
    groups.putIfAbsent(album.artist, () => <Album>[]).add(album);
  }
  return groups;
}

/// Порівнює альбоми за роком випуску.
int compareByYear(Album a, Album b) => a.year.compareTo(b.year);

/// Порівнює альбоми за тривалістю.
int compareByDuration(Album a, Album b) => a.duration.compareTo(b.duration);

/// Сортує копію колекції за [compare], а за рівності — за назвою.
List<Album> sortAlbums(
  Iterable<Album> albums,
  Comparator<Album> compare, {
  bool ascending = true,
}) {
  return albums.toList()..sort((a, b) {
    final result = ascending ? compare(a, b) : compare(b, a);
    return result == 0 ? a.title.compareTo(b.title) : result;
  });
}

/// Створює предикат, який запам’ятовує нижню межу року випуску.
bool Function(Album) releasedFrom(int year) =>
    (album) => album.year >= year;

/// Обчислює кількість календарних днів від випуску до [today].
int ageInDays(DateTime releaseDate, DateTime today) {
  DateTime midnight(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  final Duration elapsed = midnight(today).difference(midnight(releaseDate));
  return elapsed.inDays;
}
