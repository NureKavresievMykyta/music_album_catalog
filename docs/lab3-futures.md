# ЛР №3. Досліди з Future

## Очікування збереження

Для кожного запуску створено порожнє сховище Repository<Album> storage
і передано його в AsyncRepository<Album>(storage: storage). В обох випадках
використано перший альбом каталогу. Після виклику перевірено storage.length.

| Виклик | Наступний рядок | Після затримки |
| --- | ---: | ---: |
| repo.save(album); | 0 | 1 |
| await repo.save(album); | 1 | 1 |

В async-функції пропущене очікування виявив unawaited_futures.
У синхронній функції повторного збереження спрацював discarded_futures.

## Помилка повторного збереження

У контрольній копії після першого збереження виконано такий фрагмент.

```dart
try {
  repo.save(album);
} on StateError {
  print('Помилку перехоплено');
}
print('Вихід із try/catch');
```

Без await блок завершився до появи помилки у Future. Вивід окремого запуску:

```text
Вихід із try/catch
Unhandled exception:
Bad state: Повторний ключ: The%20Beatles/Please%20Please%20Me/1963-03-22T00%3A00%3A00.000
#0      AsyncRepository.save (package:music_album_catalog/async_repository.dart:26:7)
<asynchronous suspension>
```

Після заміни виклику на await repo.save(album) в async-функції спочатку
з’явилося «Помилку перехоплено», потім «Вихід із try/catch».

## Три завантаження та обробка групової помилки

Вивід dart run для одного вимірювання Stopwatch:

```text
3 завантаження по 500 мс
Послідовно: 1517 мс
Одночасно: 516 мс
Завантажено: Please Please Me, With the Beatles, Beatles for Sale
Future.wait: Повторний ключ: The%20Beatles/With%20the%20Beatles/1963-11-22T00%3A00%3A00.000
Список.wait:
1. Please Please Me
2. Bad state: Повторний ключ: The%20Beatles/With%20the%20Beatles/1963-11-22T00%3A00%3A00.000
3. Beatles for Sale
```

За одночасного запуску періоди очікування перекриваються. Точний час
залежить від планування подій. Для порівняння помилок створено дві однакові
групи збережень. Future.wait повідомив про повторний ключ. Розширення
.wait повернуло через ParallelWaitError також результати першої й третьої
операцій зі збереженням позицій у списку.
