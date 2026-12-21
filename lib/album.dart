/// Музичний альбом із датою випуску та загальною тривалістю всіх треків.
typedef Album = ({
  String artist,
  String title,
  int year,
  String label,
  int trackCount,
  Duration duration,
  DateTime releaseDate,
});
