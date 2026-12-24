import '../models/album.dart';
import '../repositories/repository.dart';
import 'data.dart';
import 'parser.dart';
import 'validator.dart';

/// Перевіряє демонстраційні записи перед використанням у командах.
({
  Repository<Album> albums,
  Map<int, String> errors,
  String? exampleLine,
  DateTime today,
})
loadSample() {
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
  return (
    albums: albums,
    errors: errors,
    exampleLine: exampleLine,
    today: today,
  );
}
