import 'package:music_album_catalog/music_album_catalog.dart';
import 'package:test/test.dart';

/// Перевіряє асинхронні операції без штучного очікування в тестах.
void main() {
  group('AsyncRepository', () {
    final album = Album.fromCsv(albumLines.first);
    late AsyncRepository<Album> repo;
    setUp(() {
      repo = AsyncRepository<Album>(delay: Duration.zero);
    });
    test('Відсутній запис', () async {
      await expectLater(repo.load(album.id), completion(isNull));
    });
    test('Збереження та читання', () async {
      await repo.save(album);
      await expectLater(repo.load(album.id), completion(same(album)));
    });
    test('Повторний ключ не замінює запис', () async {
      await repo.save(album);
      await expectLater(
        repo.save(Album.fromCsv(albumLines.first)),
        throwsStateError,
      );
      expect(await repo.load(album.id), same(album));
    });
    test('Видалення та повторний пошук', () async {
      await repo.save(album);
      expect(await repo.delete(album.id), same(album));
      expect(await repo.load(album.id), isNull);
      expect(await repo.delete(album.id), isNull);
    });
  });
}
