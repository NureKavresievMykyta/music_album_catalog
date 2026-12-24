/// Календарні обчислення для дат випуску.
extension ReleaseDate on DateTime {
  /// Обчислює різницю календарних дат незалежно від переходу на літній час.
  int ageInDays(DateTime today) {
    final start = DateTime.utc(year, month, day);
    final end = DateTime.utc(today.year, today.month, today.day);
    return end.difference(start).inDays;
  }
}

/// Подання тривалості альбому в каталозі.
extension AlbumTime on Duration {
  /// Форматує сумарні хвилини та секунди без обнулення після години.
  String formatTime() {
    final seconds = inSeconds.remainder(Duration.secondsPerMinute);
    return '$inMinutes:${seconds.toString().padLeft(2, '0')}';
  }
}
