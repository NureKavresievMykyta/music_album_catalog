import '../models/album.dart';

/// Повертає всі порушення у записі [album] станом на [today].
List<String> validateAlbum(Album album, {required DateTime today}) => [
  if (album.artist.trim().isEmpty) 'Не вказано виконавця.',
  if (album.title.trim().isEmpty) 'Не вказано назву альбому.',
  if (album.label.trim().isEmpty) 'Не вказано лейбл.',
  if (album.year < 1 || album.year > today.year)
    'Рік випуску поза допустимим діапазоном.',
  if (album.year != album.releaseDate.year)
    'Рік не збігається з датою випуску.',
  if (album.releaseDate.isAfter(today)) 'Дата випуску в майбутньому.',
  if (album.trackCount <= 0) 'Кількість треків має бути додатною.',
  if (album.duration <= Duration.zero) 'Тривалість має бути додатною.',
];
