import 'package:music_album_catalog/music_album_catalog.dart';

const _startYear = 2000;
const _topCount = 3;

/// Перевіряє записи та виводить статистику коректних альбомів.
void main() {
  final today = DateTime.now();
  final albums = <Album>[];
  print(catalogTitle);
  print('Кількість вхідних рядків: ${albumLines.length}');
  for (final (index, line) in albumLines.indexed) {
    final (:album, :error) = parseLine(line);
    final issues = album == null ? [error] : validateAlbum(album, today: today);
    if (album != null && issues.isEmpty) {
      albums.add(album);
    } else {
      print('Рядок ${index + 1}: ${issues.join(' ')}');
    }
  }
  print('Коректних записів: ${albums.length}');
  print('Відхилено записів: ${albumLines.length - albums.length}');
  if (albums.isEmpty) return;

  final selected = releasedSince(albums, _startYear);
  print('\nАльбоми з $_startYear року включно:');
  for (final title in albumTitles(selected)) {
    print(title);
  }
  print('Треків у вибірці: ${totalTracks(selected)}');

  print('\nЗа роком випуску (від найдавніших):');
  for (final album in sortAlbums(albums, compareByYear)) {
    print('${album.year} — ${album.artist} — ${album.title}');
  }

  print('\nНайдовші альбоми (до $_topCount):');
  final longest = sortAlbums(albums, compareByDuration, ascending: false);
  for (final album in longest.take(_topCount)) {
    print('${album.title} — ${_formatTime(album.duration)}');
  }

  print('\nВиконавець | Альбомів | Треків | Тривалість (хв:с)');
  for (final entry in groupByArtist(albums).entries) {
    final group = entry.value;
    print(
      '${entry.key} | ${group.length} | ${totalTracks(group)} | '
      '${_formatTime(totalDuration(group))}',
    );
  }
  print(
    'Разом | ${albums.length} | ${totalTracks(albums)} | '
    '${_formatTime(totalDuration(albums))}',
  );
}

String _formatTime(Duration value) {
  final seconds = value.inSeconds.remainder(Duration.secondsPerMinute);
  return '${value.inMinutes}:${seconds.toString().padLeft(2, '0')}';
}
