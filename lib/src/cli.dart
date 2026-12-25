import 'dart:async';
import 'dart:io';

import 'package:args/args.dart';
import 'package:http/http.dart' as http;

import 'catalog/analytics.dart';
import 'catalog/extensions.dart';
import 'demo/demo.dart';
import 'models/album.dart';
import 'repositories/file_repository.dart';
import 'services/album_api.dart';

const _search = 'search';
const _defaultLimit = 5;
const _maxLimit = 200;
const _file = 'file';
const _add = 'add';
const _import = 'import';
const _record = 'record';
const _source = 'source';
const _dataError = 65;
const _ioError = 74;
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

ArgParser _files() => _options()
  ..addOption(
    _file,
    abbr: 'f',
    help: 'Шлях до каталогу JSON (типово data/albums.json).',
  );

ArgParser _filters() => _files()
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
  ..addCommand(
    _add,
    _files()..addOption(
      _record,
      help: 'Виконавець;назва;рік;лейбл;треки;ММ:СС;РРРР-ММ-ДД',
    ),
  )
  ..addCommand(
    _import,
    _files()..addOption(_source, help: 'Шлях до CSV без заголовка.'),
  )
  ..addCommand(
    _search,
    _options()
      ..addOption(
        _artist,
        abbr: 'a',
        help: 'Ім’я виконавця для пошуку в iTunes.',
      )
      ..addOption(
        _limit,
        abbr: 'l',
        help: 'Від 1 до $_maxLimit результатів (типово $_defaultLimit).',
      ),
  )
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
  http.Client Function()? createClient,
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
        'add    Додати альбом через --record\n'
        'import Імпортувати CSV через --source\n'
        'search Знайти альбоми в iTunes за виконавцем\n'
        'demo   Запустити демонстрації ЛР №3',
      );
      for (final entry in _parser.commands.entries) {
        if (cmd == null || cmd.name == entry.key) {
          output.writeln('\n${entry.key}:\n${entry.value.usage}');
        }
      }
      return 0;
    }
    if (cmd.name == _search) {
      final artist = cmd.option(_artist)?.trim();
      if (artist == null || artist.isEmpty) {
        throw const FormatException('Вкажіть --artist.');
      }
      final limit = _number(cmd, _limit) ?? _defaultLimit;
      if (limit > _maxLimit) {
        throw const FormatException(
          'Максимальне значення --limit: $_maxLimit.',
        );
      }
      final client = createClient?.call() ?? http.Client();
      try {
        final albums = await searchAlbums(client, artist, limit: limit);
        if (albums.isEmpty) output.writeln('Альбомів не знайдено.');
        for (final album in albums) {
          output.writeln(
            '${album.artist} - ${album.title} (${album.year}) | Треків: ${album.tracks}',
          );
        }
        return 0;
      } on SearchHttpException catch (error) {
        errors.writeln('iTunes: HTTP ${error.status}.');
      } on FormatException catch (error) {
        errors.writeln('Некоректна відповідь iTunes: ${error.message}');
        return _dataError;
      } on TimeoutException {
        errors.writeln('Перевищено час очікування iTunes.');
      } on SocketException catch (error) {
        errors.writeln('Помилка з’єднання: ${error.message}');
      } on http.ClientException catch (error) {
        errors.writeln('Помилка HTTP-клієнта: ${error.message}');
      } finally {
        client.close();
      }
      return _ioError;
    }
    if (cmd.name == _demo) {
      await runDemo();
      return 0;
    }
    final path = cmd.option(_file);
    if (path != null && path.trim().isEmpty) {
      throw const FormatException('Вкажіть шлях до JSON.');
    }
    final repo = FileRepository(path);
    if (cmd.name == _add || cmd.name == _import) {
      final key = cmd.name == _add ? _record : _source;
      final value = cmd.option(key);
      if (value == null || value.trim().isEmpty) {
        throw FormatException('Потрібна опція --$key.');
      }
      try {
        if (cmd.name == _add) {
          final album = Album.fromCsv(value);
          await repo.add(album);
          output.writeln('Додано: ${album.fullTitle}');
        } else {
          final count = await repo.importCsv(File(value));
          output.writeln('Імпортовано альбомів: $count');
        }
        return 0;
      } on FormatException catch (error) {
        errors.writeln('Помилка даних: ${error.message}');
        return _dataError;
      }
    }
    final artist = cmd.option(_artist)?.trim().toLowerCase();
    if (artist == '') throw const FormatException('Вкажіть виконавця.');
    final year = _number(cmd, _year);
    final limit = cmd.name == _list ? _number(cmd, _limit) : null;
    final List<Album> catalog;
    try {
      catalog = await repo.loadAll();
    } on FormatException catch (error) {
      errors.writeln('Помилка JSON: ${error.message}');
      return _dataError;
    }
    final matches = catalog.where(
      (a) =>
          (artist == null || a.artist.toLowerCase() == artist) &&
          (year == null || a.year == year),
    );
    if (cmd.name == _list) {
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
  } on FileSystemException catch (error) {
    errors.writeln('Помилка файлу: $error');
    return _ioError;
  }
}
