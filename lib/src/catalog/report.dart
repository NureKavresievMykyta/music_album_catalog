import '../models/album.dart';
import '../models/album_length.dart';
import 'analytics.dart';
import 'extensions.dart';

/// Назва каталогу для виведення в консолі.
const catalogTitle = 'Каталог музичних альбомів';

final _labelWord = RegExp(r'(?<first>\S)(?<rest>\S*)', unicode: true);

/// Залишає видимою першу літеру кожного слова в назві лейблу.
String maskLabel(String label) => label.replaceAllMapped(_labelWord, (match) {
  final word = match as RegExpMatch;
  final first = word.namedGroup('first') ?? '';
  final rest = word.namedGroup('rest') ?? '';
  return first + '*' * rest.runes.length;
});

/// Формує звіт за перевіреними альбомами та помилками вхідних рядків.
///
/// [ascending] визначає порядок за роком, [topCount] обмежує перелік
/// найдовших альбомів. Нуль вимикає цей розділ.
String buildReport(
  List<Album> albums, {
  required DateTime today,
  Map<int, String> errors = const {},
  int startYear = 2000,
  int topCount = 3,
  bool ascending = true,
  String separator = ' | ',
  bool maskLabels = true,
}) {
  RangeError.checkNotNegative(topCount, 'topCount');
  final out = StringBuffer();
  void row(List<Object> cells) => out.writeln(cells.join(separator));
  final date = today.toIso8601String().split('T').first;
  out.writeln('$catalogTitle станом на $date');
  out.writeln('Вхідних рядків: ${albums.length + errors.length}');
  out.writeln('Коректних записів: ${albums.length}');
  out.writeln('Відхилено записів: ${errors.length}');
  for (final entry in errors.entries) {
    out.writeln('Рядок ${entry.key}: ${entry.value}');
  }
  if (albums.isEmpty) return out.toString().trimRight();

  final order = ascending ? 'від найдавніших' : 'від найновіших';
  out.writeln('\nАльбоми за роком випуску ($order)');
  row([
    'Дата випуску',
    'Виконавець',
    'Альбом',
    'Лейбл',
    'Треків',
    'Хв:с',
    'Вік у днях',
  ]);
  for (final album in sortAlbums(albums, compareByYear, ascending: ascending)) {
    row([
      album.releaseDate.toIso8601String().split('T').first,
      album.artist,
      album.title,
      maskLabels ? maskLabel(album.label) : album.label,
      album.trackCount,
      album.duration.formatTime(),
      album.releaseDate.ageInDays(today),
    ]);
  }

  final selected = releasedSince(albums, startYear);
  out.writeln('\nАльбоми з $startYear року включно');
  for (final title in albumTitles(selected)) {
    out.writeln(title);
  }
  out.writeln('Треків у вибірці: ${totalTracks(selected)}');

  if (topCount > 0) {
    out.writeln('\nНайдовші альбоми (до $topCount)');
    final longest = sortAlbums(albums, compareByDuration, ascending: false);
    for (final album in longest.take(topCount)) {
      row([album.artist, album.title, album.duration.formatTime()]);
    }
  }

  out.writeln('\nСтатистика за виконавцями');
  row([
    'Виконавець',
    'Альбомів',
    'Треків',
    'Тривалість (хв:с)',
    'Середня (хв:с)',
  ]);
  void summary(String name, List<Album> group) {
    final (:count, :tracks, :total, :average) = albumStats(group);
    row([
      name,
      count,
      tracks,
      total.formatTime(),
      average?.formatTime() ?? '-',
    ]);
  }

  groupByArtist(albums).forEach(summary);
  summary('Разом', albums);

  out.writeln('\nРозподіл альбомів за тривалістю');
  for (final category in AlbumLength.values) {
    final count = albums.where((a) => category.contains(a.duration)).length;
    final range = switch (category.maxMinutes) {
      null => 'від ${category.minMinutes} хв',
      final max => 'від ${category.minMinutes} до $max хв виключно',
    };
    out.writeln('${category.label} ($range): $count');
  }

  const minTracks = 12;
  const threshold = Duration(minutes: 50);
  out.writeln(
    '\nВідбір альбомів: щонайменше $minTracks треків, понад ${threshold.inMinutes} хв',
  );
  final matches = selectAlbums(
    albums,
    minTracks: minTracks,
    longerThan: threshold,
  ).toList();
  out.writeln('Знайдено: ${matches.length}');
  for (final album in matches) {
    row([album.fullTitle, album.trackCount, album.duration.formatTime()]);
  }
  return out.toString().trimRight();
}
