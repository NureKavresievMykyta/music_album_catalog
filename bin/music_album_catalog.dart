import 'package:music_album_catalog/music_album_catalog.dart';

import 'futures.dart';
import 'isolates.dart';
import 'streams.dart';

/// Перевіряє вхідні рядки та виводить звіт за поточну дату.
Future<void> main() async {
  final today = DateTime.now();
  String? exampleLine;
  final albums = Repository<Album>();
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
      if (albums.add(album) == false) {
        errors[index + 1] = 'Повторний ідентифікатор альбому.';
      }
    } else {
      errors[index + 1] = issues.join(' ');
    }
  }
  print(buildReport(albums.items.toList(), today: today, errors: errors));
  if (exampleLine == null) return;
  final first = Album.fromCsv(exampleLine);
  print('\nЗнайдено у сховищі: ${albums.findById(first.id)}');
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
    if (format case TwoSidedMedia media) {
      print(media.sideLabels().join(' | '));
    }
  }
  await demonstrateFutures(albums);
  await demonstrateStreams(albums);
  await demonstrateIsolates(albums.items);
}
