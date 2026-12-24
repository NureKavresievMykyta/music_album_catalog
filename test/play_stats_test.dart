import 'package:music_album_catalog/music_album_catalog.dart';
import 'package:test/test.dart';

/// Перевіряє моделювання та незалежність пам’яті ізолятів.
void main() {
  const album = (seconds: 1200, tracks: 6);
  test('Три повні прослуховування одного альбому', () {
    expect(simulatePlays([album], 3), (seconds: 3600, tracks: 18));
  });
  test('Обидва способи дають однаковий результат', () async {
    const albums = [album, (seconds: 1800, tracks: 10)];
    await expectLater(
      simulateInIsolate(albums, 1000),
      completion(simulatePlays(albums, 1000)),
    );
  });
  test('Порожній каталог та помилка в ізоляті', () async {
    expect(simulatePlays([], 0), (seconds: 0, tracks: 0));
    await expectLater(simulateInIsolate([], 1), throwsArgumentError);
  });
  test('Зміна лічильника не передається головному ізоляту', () async {
    expect(await checkIsolation(), (before: 0, inside: 1, after: 0));
  });
}
