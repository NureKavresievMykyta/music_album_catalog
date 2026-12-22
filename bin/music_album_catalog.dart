import 'package:music_album_catalog/music_album_catalog.dart';

/// Перевіряє вхідні рядки та виводить звіт за поточну дату.
void main() {
  final today = DateTime.now();
  final albums = <Album>[];
  final errors = <int, String>{};
  for (final (index, line) in albumLines.indexed) {
    final (:album, :error) = parseLine(line);
    if (album == null) {
      errors[index + 1] = error ?? 'Помилка розбору.';
      continue;
    }
    final issues = validateAlbum(album, today: today);
    if (issues.isEmpty) {
      albums.add(album);
    } else {
      errors[index + 1] = issues.join(' ');
    }
  }
  print(buildReport(albums, today: today, errors: errors));
}
