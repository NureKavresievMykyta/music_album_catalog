import 'package:args/args.dart';

import 'catalog/analytics.dart';
import 'catalog/extensions.dart';
import 'catalog/sample.dart';
import 'demo/demo.dart';

const _list = 'list';
const _stats = 'stats';
const _demo = 'demo';
const _artist = 'artist';
const _year = 'year';
const _limit = 'limit';
const _help = 'help';
const _invalidUsage = 64;

ArgParser _options() =>
    ArgParser()
      ..addFlag(_help, abbr: 'h', negatable: false, help: 'Показати довідку.');

ArgParser _filters() => _options()
  ..addOption(
    _artist,
    abbr: 'a',
    help: 'Повна назва виконавця без урахування регістру.',
  )
  ..addOption(_year, abbr: 'y', help: 'Точний рік випуску.');

final _parser = _options()
  ..addCommand(
    _list,
    _filters()
      ..addOption(_limit, abbr: 'l', help: 'Максимальна кількість альбомів.'),
  )
  ..addCommand(_stats, _filters())
  ..addCommand(_demo, _options());

int? _number(ArgResults options, String name) {
  final value = options.option(name);
  if (value == null) return null;
  final number = int.tryParse(value, radix: 10);
  if (number == null || number <= 0) {
    throw FormatException('--$name потребує додатного цілого числа.');
  }
  return number;
}

/// Виконує команду каталогу й повертає код завершення.
Future<int> runCatalog(
  List<String> args, {
  required StringSink output,
  required StringSink errors,
}) async {
  try {
    final parsed = _parser.parse(args);
    final cmd = parsed.command;
    if (parsed.rest.isNotEmpty || (cmd?.rest.isNotEmpty ?? false)) {
      throw const FormatException('Невідома команда або зайві аргументи.');
    }
    if (cmd == null || parsed.flag(_help) || cmd.flag(_help)) {
      output.writeln(
        'Каталог музичних альбомів\n'
        'dart run bin/music_album_catalog.dart <команда> [опції]\n'
        'list   Переглянути альбоми\n'
        'stats  Показати статистику\n'
        'demo   Запустити демонстрації ЛР №3',
      );
      for (final entry in _parser.commands.entries) {
        if (cmd == null || cmd.name == entry.key) {
          output.writeln('\n${entry.key}:\n${entry.value.usage}');
        }
      }
      return 0;
    }
    if (cmd.name == _demo) {
      await runDemo();
      return 0;
    }
    final artist = cmd.option(_artist)?.trim().toLowerCase();
    if (artist == '') throw const FormatException('Вкажіть виконавця.');
    final year = _number(cmd, _year);
    final matches = loadSample().albums.where(
      (a) =>
          (artist == null || a.artist.toLowerCase() == artist) &&
          (year == null || a.year == year),
    );
    if (cmd.name == _list) {
      final limit = _number(cmd, _limit);
      final albums = (limit == null ? matches : matches.take(limit)).toList();
      if (albums.isEmpty) output.writeln('Альбомів не знайдено.');
      for (final album in albums) {
        output.writeln(
          '${album.fullTitle} (${album.year}) | ${album.duration.formatTime()}',
        );
      }
    } else {
      final stats = albumStats(matches.toList());
      output.writeln(
        'Альбомів: ${stats.count}\nТреків: ${stats.tracks}\nТривалість (хв:с): ${stats.total.formatTime()}',
      );
    }
    return 0;
  } on FormatException catch (error) {
    errors.writeln('Помилка: ${error.message} Скористайтеся --help.');
    return _invalidUsage;
  }
}
