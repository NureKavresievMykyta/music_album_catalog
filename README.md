# Каталог музичних альбомів

Лабораторна робота № 1 з дисципліни «Програмування мовою Dart».

Програма перевіряє записи каталогу й виводить причини відхилення рядків.

## Запуск і перевірка

Потрібен Dart SDK версії 3.13 або новішої в межах 3.x.

```sh
dart pub get
dart run
dart analyze
dart format --output=none --set-exit-if-changed .
```

## Структура та дані

У `bin/` розміщено точку входу та консольне виведення. Файл
`lib/music_album_catalog.dart` об’єднує експорти типу альбому й даних.
У `lib/album.dart` тип `Album` оголошено через `typedef` як запис з іменованими
полями. Це дозволяє звертатися до полів за назвою та перевіряти їхні типи
під час аналізу коду.

У `lib/data.dart` константний список `List<String>` зберігає початковий порядок
рядків і дозволяє відтворити помилки введення. Роздільник полів — крапка з комою.

| Поле | Тип після розбору | Призначення |
| --- | --- | --- |
| artist | String | Ім’я виконавця або назва гурту |
| title | String | Назва альбому |
| year | int | Рік випуску для фільтрації та сортування |
| label | String | Назва лейблу |
| trackCount | int | Ціла кількість треків |
| duration | Duration | Тривалість для підсумовування та порівняння |
| releaseDate | DateTime | Повна дата для обчислення віку альбому в днях |

Тривалість задано у хвилинах і секундах. Наприклад, 60:50 означає
60 хвилин 50 секунд. Рік у даті РРРР-ММ-ДД має збігатися з полем year.

Перші 15 рядків описують реальні альбоми п’яти гуртів. Рядки 16–20 —
навмисно пошкоджені копії записів 1, 4, 7, 10 і 14. Відповідно пропущено
лейбл, записано abc замість кількості треків, вказано 31 лютого,
від’ємну кількість треків та 85 секунд.

## Розбір та перевірка

Функція `parseLine` у `lib/parser.dart` розділяє рядок на сім полів,
прибирає крайні пробіли й повертає альбом або опис першої помилки формату.
Іменовані групи регулярного виразу виділяють хвилини й секунди.
Зворотне порівняння дати з вхідним текстом відсіює неіснуючі дні,
які DateTime автоматично переносить на наступний місяць.

Функція `validateAlbum` у `lib/validator.dart` повертає всі порушення
для розібраного запису. Текстові поля мають бути заповнені, кількість
треків і тривалість — додатні. Рік має належати діапазону від 1 до
поточного року та збігатися з датою випуску. Майбутні релізи відхиляються.
Програма показує номер кожного проблемного рядка та продовжує перевірку.

## Джерела даних

Для британських гуртів обрано британські дати релізів, зокрема 16 червня
1997 року для OK Computer. Для Homework використано європейський реліз.
Тривалість узято з поля Length у картці альбому, кількість треків — зі
списку композицій. Для Bleach використано оригінальне видання, для Nevermind
версію без Endless, Nameless, для X&Y враховано окремий трек Til Kingdom Come.
Для Random Access Memories у картці вказано 74:39, а в таблиці композицій
74:28. У каталозі використано значення з картки.

- The Beatles — [Please Please Me](https://en.wikipedia.org/wiki/Please_Please_Me), [With the Beatles](https://en.wikipedia.org/wiki/With_the_Beatles), [Beatles for Sale](https://en.wikipedia.org/wiki/Beatles_for_Sale)
- Coldplay — [Parachutes](https://en.wikipedia.org/wiki/Parachutes_%28Coldplay_album%29), [A Rush of Blood to the Head](https://en.wikipedia.org/wiki/A_Rush_of_Blood_to_the_Head), [X&Y](https://en.wikipedia.org/wiki/X%26Y)
- Radiohead — [Pablo Honey](https://en.wikipedia.org/wiki/Pablo_Honey), [The Bends](https://en.wikipedia.org/wiki/The_Bends_%28album%29), [OK Computer](https://en.wikipedia.org/wiki/OK_Computer)
- Nirvana — [Bleach](https://en.wikipedia.org/wiki/Bleach_%28Nirvana_album%29), [Nevermind](https://en.wikipedia.org/wiki/Nevermind), [In Utero](https://en.wikipedia.org/wiki/In_Utero)
- Daft Punk — [Homework](https://en.wikipedia.org/wiki/Homework_%28Daft_Punk_album%29), [Discovery](https://en.wikipedia.org/wiki/Discovery_%28Daft_Punk_album%29), [Random Access Memories](https://en.wikipedia.org/wiki/Random_Access_Memories)

## Залежності

Для запуску достатньо стандартних бібліотек Dart. Для розробки обрано
пакет lints з набором recommended, який охоплює більше перевірок стилю,
ніж базовий набір core. Додаткове правило public_member_api_docs допомагає
виявляти пропущені коментарі до публічних оголошень.

Оператор `!`, ключове слово `late` і тип `dynamic` не використовуються.
