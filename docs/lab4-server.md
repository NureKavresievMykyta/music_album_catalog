# ЛР №4. HTTP-сервіс каталогу

Запуск із кореня проєкту:

~~~powershell
dart run bin/server.dart --port 8080 --file data/albums.json
~~~

За замовчуванням сервер слухає лише 127.0.0.1:8080. Пошук за виконавцем
не враховує регістр. Обидва фільтри застосовуються разом. Для GET за ключем
використовується поле id зі списку або шлях Location після POST. Ключ Album
закодовано у Base64URL без доповнення, щоб він займав один сегмент URL.

## Перевірка через HTTP

Для експерименту скомпільований сервер запущено з --port 0 на копії
data/albums.json. Після додавання навчального запису у копії стало 16 альбомів.
Наведено фактичні відповіді з відступами для читання. Для повного списку
показано тільки перший елемент. POST використовує application/json; charset=utf-8.
Запити на запис у межах одного сервера обробляються по черзі. Одночасна
зміна того самого файлу з різних процесів не синхронізована.

~~~http
GET /items

HTTP 200 OK
Content-Type: application/json; charset=utf-8

Отримано 15 записів. Перший елемент:
{
  "id": "VGhlJTIwQmVhdGxlcy9QbGVhc2UlMjBQbGVhc2UlMjBNZS8xOTYzLTAzLTIyVDAwJTNBMDAlM0EwMC4wMDA",
  "artist": "The Beatles",
  "title": "Please Please Me",
  "year": 1963,
  "label": "Parlophone",
  "trackCount": 14,
  "durationSeconds": 1919,
  "releaseDate": "1963-03-22"
}
~~~

~~~http
GET /items?artist=Radiohead&year=1997

HTTP 200 OK
Content-Type: application/json; charset=utf-8

[
  {
    "id": "UmFkaW9oZWFkL09LJTIwQ29tcHV0ZXIvMTk5Ny0wNi0xNlQwMCUzQTAwJTNBMDAuMDAw",
    "artist": "Radiohead",
    "title": "OK Computer",
    "year": 1997,
    "label": "Parlophone",
    "trackCount": 12,
    "durationSeconds": 3201,
    "releaseDate": "1997-06-16"
  }
]
~~~

~~~http
POST /items
{
  "artist": "Гурт",
  "title": "Весна",
  "year": 2020,
  "label": "Музика",
  "trackCount": 10,
  "durationSeconds": 2400,
  "releaseDate": "2020-03-01"
}

HTTP 201 Created
Content-Type: application/json; charset=utf-8
Location: /items/JUQwJTkzJUQxJTgzJUQxJTgwJUQxJTgyLyVEMCU5MiVEMCVCNSVEMSU4MSVEMCVCRCVEMCVCMC8yMDIwLTAzLTAxVDAwJTNBMDAlM0EwMC4wMDA

{
  "id": "JUQwJTkzJUQxJTgzJUQxJTgwJUQxJTgyLyVEMCU5MiVEMCVCNSVEMSU4MSVEMCVCRCVEMCVCMC8yMDIwLTAzLTAxVDAwJTNBMDAlM0EwMC4wMDA",
  "artist": "Гурт",
  "title": "Весна",
  "year": 2020,
  "label": "Музика",
  "trackCount": 10,
  "durationSeconds": 2400,
  "releaseDate": "2020-03-01"
}
~~~

~~~http
GET /items/JUQwJTkzJUQxJTgzJUQxJTgwJUQxJTgyLyVEMCU5MiVEMCVCNSVEMSU4MSVEMCVCRCVEMCVCMC8yMDIwLTAzLTAxVDAwJTNBMDAlM0EwMC4wMDA

HTTP 200 OK
Content-Type: application/json; charset=utf-8

{
  "id": "JUQwJTkzJUQxJTgzJUQxJTgwJUQxJTgyLyVEMCU5MiVEMCVCNSVEMSU4MSVEMCVCRCVEMCVCMC8yMDIwLTAzLTAxVDAwJTNBMDAlM0EwMC4wMDA",
  "artist": "Гурт",
  "title": "Весна",
  "year": 2020,
  "label": "Музика",
  "trackCount": 10,
  "durationSeconds": 2400,
  "releaseDate": "2020-03-01"
}
~~~

~~~http
GET /items/unknown

HTTP 404 Not Found
Content-Type: application/json; charset=utf-8

{
  "error": "Альбом не знайдено."
}
~~~

~~~http
POST /items
{
  "title": "Весна"
}

HTTP 400 Bad Request
Content-Type: application/json; charset=utf-8

{
  "error": "Поле durationSeconds має бути типу int."
}
~~~

~~~http
POST /items
{
  "artist": "Гурт",
  "title": "Весна",
  "year": 2020,
  "label": "Музика",
  "trackCount": 10,
  "durationSeconds": 2400,
  "releaseDate": "2020-03-01"
}

HTTP 409 Conflict
Content-Type: application/json; charset=utf-8

{
  "error": "Альбом уже існує."
}
~~~

~~~http
GET /items?year=abc

HTTP 400 Bad Request
Content-Type: application/json; charset=utf-8

{
  "error": "Перевірте параметри artist і year."
}
~~~

## Журнал запитів logRequests

~~~text
2026-12-25T19:16:29.614236  0:00:00.001734 GET     [200] /items
2026-12-25T19:16:29.618241  0:00:00.000807 GET     [200] /items?artist=Radiohead&year=1997
2026-12-25T19:16:29.620244  0:00:00.004884 POST    [201] /items
2026-12-25T19:16:29.623990  0:00:00.005373 GET     [200] /items/JUQwJTkzJUQxJTgzJUQxJTgwJUQxJTgyLyVEMCU5MiVEMCVCNSVEMSU4MSVEMCVCRCVEMCVCMC8yMDIwLTAzLTAxVDAwJTNBMDAlM0EwMC4wMDA
2026-12-25T19:16:29.631649  0:00:00.000943 GET     [404] /items/unknown
2026-12-25T19:16:29.633648  0:00:00.000075 POST    [400] /items
2026-12-25T19:16:29.657095  0:00:00.001183 POST    [409] /items
2026-12-25T19:16:29.659098  0:00:00.000020 GET     [400] /items?year=abc
~~~
