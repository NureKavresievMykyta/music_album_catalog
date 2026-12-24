import '../models/album.dart';

/// Результат розбору одного рядка до перевірки значень.
typedef ParseResult = ({Album? album, String? error});

/// Перетворює помилку конструктора на повідомлення для звіту.
ParseResult parseLine(String line) {
  try {
    return (album: Album.cached(line), error: null);
  } on FormatException catch (error) {
    return (album: null, error: error.message);
  }
}
