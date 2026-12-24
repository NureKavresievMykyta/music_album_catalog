import 'repository.dart';

/// Імітує затримку доступу до сховища в пам’яті.
class AsyncRepository<T extends Identifiable> {
  /// Використовує наявне сховище або створює порожнє.
  AsyncRepository({
    Repository<T>? storage,
    this.delay = const Duration(milliseconds: 500),
  }) : _storage = storage ?? Repository<T>();

  final Repository<T> _storage;

  /// Час очікування однієї операції.
  final Duration delay;

  /// Повертає запис за ключем або null.
  Future<T?> load(String id) async {
    await Future<void>.delayed(delay);
    return _storage.findById(id);
  }

  /// Додає запис або повідомляє про повторний ключ через StateError.
  Future<void> save(T item) async {
    await Future<void>.delayed(delay);
    if (!_storage.add(item)) {
      throw StateError('Повторний ключ: ${item.id}');
    }
  }

  /// Видаляє запис і повертає його або null.
  Future<T?> delete(String id) async {
    await Future<void>.delayed(delay);
    return _storage.remove(id);
  }

  /// Видає знімок сховища на момент підписки в порядку додавання.
  Stream<T> watchAll({
    Duration interval = const Duration(milliseconds: 100),
    void Function()? onStart,
  }) async* {
    onStart?.call();
    final snapshot = _storage.items.toList();
    for (final item in snapshot) {
      await Future<void>.delayed(interval);
      yield item;
    }
  }
}
