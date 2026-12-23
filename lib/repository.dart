/// Сутність зі сталим ключем для пошуку в сховищі.
abstract interface class Identifiable {
  /// Унікальний ключ запису.
  String get id;
}

/// Зберігає сутності за ідентифікатором у порядку додавання.
class Repository<T extends Identifiable> {
  final _items = <String, T>{};

  /// Додає запис і повертає false, якщо ключ уже зайнятий.
  bool add(T item) {
    if (_items.containsKey(item.id)) return false;
    _items[item.id] = item;
    return true;
  }

  /// Знаходить запис або повертає null.
  T? findById(String id) => _items[id];

  /// Видаляє запис і повертає його, якщо він існував.
  T? remove(String id) => _items.remove(id);

  /// Відбирає записи, що задовольняють умову.
  Iterable<T> where(bool Function(T) test) => items.where(test);

  /// Усі записи без доступу до зміни словника.
  Iterable<T> get items => _items.values;

  /// Кількість унікальних записів.
  int get length => _items.length;

  /// Чи порожнє сховище.
  bool get isEmpty => _items.isEmpty;
}
