/// Вимога до носія, опис якого можна надрукувати на етикетці.
abstract interface class DescribableMedia {
  /// Повертає опис носія або типу файлу.
  String getDescription();
}

/// Формат, у якому можна випустити музичний альбом.
sealed class ReleaseFormat implements DescribableMedia {
  const ReleaseFormat();
}

/// Спільна поведінка носіїв, які потрібно перевертати.
mixin TwoSidedMedia on DescribableMedia {
  /// Повертає підписи обох сторін конкретного носія.
  List<String> sideLabels() => [
    for (final side in const ['A', 'B']) '${getDescription()} - сторона $side',
  ];
}

/// Видання на вініловій платівці.
final class VinylFormat extends ReleaseFormat with TwoSidedMedia {
  /// Задає швидкість обертання платівки.
  const VinylFormat(this.rpm);

  /// Кількість обертів за хвилину.
  final int rpm;

  @override
  String getDescription() => 'Вінілова платівка ($rpm об/хв)';
}

/// Видання на компакт-дисках.
final class CdFormat extends ReleaseFormat {
  /// Задає кількість дисків у виданні.
  const CdFormat(this.discs);

  /// Кількість компакт-дисків.
  final int discs;

  @override
  String getDescription() => 'Компакт-диск (CD × $discs)';
}

/// Цифрове видання.
final class DigitalFormat extends ReleaseFormat {
  /// Задає формат аудіофайлів.
  const DigitalFormat(this.codec);

  /// Назва аудіокодека.
  final String codec;

  @override
  String getDescription() => 'Цифрове видання ($codec)';
}

/// Видання на аудіокасеті.
final class CassetteFormat extends ReleaseFormat with TwoSidedMedia {
  /// Задає загальну місткість касети у хвилинах.
  const CassetteFormat(this.minutes);

  /// Сумарна тривалість обох сторін у хвилинах.
  final int minutes;

  @override
  String getDescription() => 'Аудіокасета ($minutes хв)';
}

/// Визначає пристрій для відтворення видання.
String playbackDevice(ReleaseFormat format) => switch (format) {
  VinylFormat() => 'програвач платівок',
  CdFormat() => 'CD-програвач',
  DigitalFormat() => 'цифровий плеєр',
  CassetteFormat() => 'касетний магнітофон',
};
