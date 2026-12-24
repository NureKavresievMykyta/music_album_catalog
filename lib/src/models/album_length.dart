/// Категорії каталогу за тривалістю альбому.
enum AlbumLength {
  /// Менше сорока хвилин.
  short('Короткі', 0, 40),

  /// Від сорока хвилин до години.
  medium('Середні', 40, 60),

  /// Щонайменше година.
  long('Тривалі', 60, null);

  const AlbumLength(this.label, this.minMinutes, this.maxMinutes);

  /// Назва категорії у звіті.
  final String label;

  /// Включна нижня межа у хвилинах.
  final int minMinutes;

  /// Виключна верхня межа або null для необмеженої тривалості.
  final int? maxMinutes;

  /// Перевіряє належність тривалості до категорії.
  bool contains(Duration duration) {
    final limit = maxMinutes;
    return duration >= Duration(minutes: minMinutes) &&
        (limit == null || duration < Duration(minutes: limit));
  }
}
