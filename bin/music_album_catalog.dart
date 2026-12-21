import 'package:music_album_catalog/music_album_catalog.dart';

/// Виводить помилки вхідних рядків і підсумок перевірки каталогу.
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
}
