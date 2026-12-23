import 'package:music_album_catalog/music_album_catalog.dart';

/// Перевіряє вхідні рядки та виводить звіт за поточну дату.
void main() {
  final today = DateTime.now();
  String? exampleLine;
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
      exampleLine ??= line;
      albums.add(album);
    } else {
      errors[index + 1] = issues.join(' ');
    }
  }
  print(buildReport(albums, today: today, errors: errors));
  if (exampleLine == null) return;
  final first = Album.fromCsv(exampleLine);
  final second = Album.fromCsv(exampleLine);
  print('\nПорівняння двох копій: $first');
  print('Один екземпляр: ${identical(first, second)}');
  print('Рівні за значенням: ${first == second}');
  print('Елементів у Set: ${<Album>{first, second}.length}');

  const formats = <ReleaseFormat>[
    VinylFormat(45),
    CdFormat(1),
    DigitalFormat('FLAC'),
    CassetteFormat(90),
  ];
  print('\nПриклади форматів видання та пристроїв відтворення');
  for (final format in formats) {
    print('${format.getDescription()} - ${playbackDevice(format)}');
  }
}
