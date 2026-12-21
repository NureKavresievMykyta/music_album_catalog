import 'album.dart';
import 'data.dart';

const _fieldCount = 7;
final _durationPattern = RegExp(r'^(?<minutes>\d{2,9}):(?<seconds>[0-5]\d)$');

/// Результат розбору одного рядка до перевірки значень.
typedef ParseResult = ({Album? album, String? error});

/// Розбирає [line] або повідомляє про першу помилку формату.
ParseResult parseLine(String line) {
  final fields = line
      .split(fieldSeparator)
      .map((field) => field.trim())
      .toList();
  if (fields.length != _fieldCount) {
    return (
      album: null,
      error: 'Очікується $_fieldCount полів, отримано ${fields.length}.',
    );
  }
  final [artist, title, yearText, label, countText, time, date] = fields;
  final year = int.tryParse(yearText, radix: 10);
  if (year == null) {
    return (album: null, error: 'Рік має бути цілим числом.');
  }
  final trackCount = int.tryParse(countText, radix: 10);
  if (trackCount == null) {
    return (album: null, error: 'Кількість треків має бути цілим числом.');
  }
  final match = _durationPattern.firstMatch(time);
  final minutes = int.tryParse(match?.namedGroup('minutes') ?? '');
  final seconds = int.tryParse(match?.namedGroup('seconds') ?? '');
  if (minutes == null || seconds == null) {
    return (
      album: null,
      error: 'Некоректна тривалість «$time». Очікується ММ:СС.',
    );
  }
  final releaseDate = DateTime.tryParse(date);
  // DateTime може перенести зайві дні на наступний місяць.
  if (releaseDate == null ||
      releaseDate.toIso8601String().split('T').first != date) {
    return (
      album: null,
      error: 'Некоректна дата «$date». Очікується РРРР-ММ-ДД.',
    );
  }
  final duration = Duration(minutes: minutes, seconds: seconds);
  return (
    album: (
      artist: artist,
      title: title,
      year: year,
      label: label,
      trackCount: trackCount,
      duration: duration,
      releaseDate: releaseDate,
    ),
    error: null,
  );
}
