import '../catalog/data.dart';
import '../repositories/repository.dart';

/// Незмінний запис музичного альбому.
final class const Album({
  /// Виконавець.
  required final String artist,

  /// Назва альбому.
  required final String title,

  /// Рік випуску.
  required final int year,

  /// Лейбл.
  required final String label,

  /// Кількість треків.
  required final int trackCount,

  /// Загальна тривалість.
  required final Duration duration,

  /// Дата випуску.
  required final DateTime releaseDate,
}) implements Identifiable {
  /// Створює альбом із заданих полів.
  this;

  /// Створює альбом із рядка або повідомляє про помилку формату.
  factory Album.fromCsv(String line) {
    final fields = line.split(fieldSeparator).map((s) => s.trim()).toList();
    if (fields.length != _fieldCount) {
      throw FormatException(
        'Очікується $_fieldCount полів, отримано ${fields.length}.',
      );
    }
    final [artist, title, yearText, label, countText, time, date] = fields;
    final year = int.tryParse(yearText, radix: 10);
    if (year == null) throw const FormatException('Рік має бути цілим числом.');
    final count = int.tryParse(countText, radix: 10);
    if (count == null) {
      throw const FormatException('Кількість треків має бути цілим числом.');
    }
    final match = _durationPattern.firstMatch(time);
    final minutes = int.tryParse(match?.namedGroup('minutes') ?? '');
    final seconds = int.tryParse(match?.namedGroup('seconds') ?? '');
    if (minutes == null || seconds == null) {
      throw FormatException('Некоректна тривалість «$time». Очікується ММ:СС.');
    }
    final dateValue = DateTime.tryParse(date);
    if (dateValue == null ||
        dateValue.toIso8601String().split('T').first != date) {
      throw FormatException('Некоректна дата «$date». Очікується РРРР-ММ-ДД.');
    }
    return Album(
      artist: artist,
      title: title,
      year: year,
      label: label,
      trackCount: count,
      duration: Duration(minutes: minutes, seconds: seconds),
      releaseDate: dateValue,
    );
  }

  /// Відновлює альбом із типізованих полів JSON.
  factory Album.fromJson(Map<String, Object?> json) {
    T field<T>(String key) {
      final value = json[key];
      if (value is T) return value;
      throw FormatException('Поле $key має бути типу $T.');
    }

    final seconds = field<int>('durationSeconds');
    final duration = Duration(seconds: seconds);
    if (seconds <= 0 || duration.inSeconds != seconds) {
      throw const FormatException('Некоректна кількість секунд.');
    }
    final date = field<String>('releaseDate');
    final parsed = DateTime.tryParse(date);
    if (parsed == null || parsed.toIso8601String().split('T').first != date) {
      throw FormatException('Некоректна дата «$date».');
    }
    return Album(
      artist: field<String>('artist'),
      title: field<String>('title'),
      year: field<int>('year'),
      label: field<String>('label'),
      trackCount: field<int>('trackCount'),
      duration: duration,
      releaseDate: parsed,
    );
  }

  /// Зберігає дату без часу, а тривалість у секундах.
  Map<String, Object> toJson() => {
    'artist': artist,
    'title': title,
    'year': year,
    'label': label,
    'trackCount': trackCount,
    'durationSeconds': duration.inSeconds,
    'releaseDate': releaseDate.toIso8601String().split('T').first,
  };

  /// Повторно використовує альбом для ідентичного вхідного рядка.
  factory Album.cached(String line) =>
      _cache.putIfAbsent(line, () => Album.fromCsv(line));

  static final _cache = <String, Album>{};
  static const _fieldCount = 7;
  static final _durationPattern = RegExp(
    r'^(?<minutes>\d{2,9}):(?<seconds>[0-5]\d)$',
  );

  /// Ідентифікатор видання в каталозі.
  @override
  String get id => [
    artist,
    title,
    releaseDate.toIso8601String(),
  ].map(Uri.encodeComponent).join('/');

  /// Назва з виконавцем.
  String get fullTitle => '$artist — $title';

  /// Кількість повних хвилин звучання.
  int get durationInMinutes => duration.inMinutes;

  /// Середня тривалість треку за наявності треків.
  Duration? get averageTrackDuration =>
      trackCount > 0 ? duration ~/ trackCount : null;

  @override
  bool operator ==(Object other) =>
      other is Album &&
      artist == other.artist &&
      title == other.title &&
      year == other.year &&
      label == other.label &&
      trackCount == other.trackCount &&
      duration == other.duration &&
      releaseDate == other.releaseDate;

  @override
  int get hashCode => Object.hash(
    artist,
    title,
    year,
    label,
    trackCount,
    duration,
    releaseDate,
  );

  @override
  String toString() => '$fullTitle ($year)';
}
