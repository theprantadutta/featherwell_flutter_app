/// A binary min-heap; the engine may not import dart:collection.
final class MinHeap<T> {
  MinHeap(this._compare);

  final int Function(T a, T b) _compare;
  final List<T> _items = [];

  int get length => _items.length;
  bool get isEmpty => _items.isEmpty;

  void add(T item) {
    _items.add(item);
    var i = _items.length - 1;
    while (i > 0) {
      final parent = (i - 1) >> 1;
      if (_compare(_items[i], _items[parent]) >= 0) break;
      _swap(i, parent);
      i = parent;
    }
  }

  T removeFirst() {
    final first = _items.first;
    final last = _items.removeLast();
    if (_items.isNotEmpty) {
      _items[0] = last;
      var i = 0;
      while (true) {
        final l = 2 * i + 1;
        final r = l + 1;
        var smallest = i;
        if (l < _items.length && _compare(_items[l], _items[smallest]) < 0) {
          smallest = l;
        }
        if (r < _items.length && _compare(_items[r], _items[smallest]) < 0) {
          smallest = r;
        }
        if (smallest == i) break;
        _swap(i, smallest);
        i = smallest;
      }
    }
    return first;
  }

  void _swap(int a, int b) {
    final t = _items[a];
    _items[a] = _items[b];
    _items[b] = t;
  }
}
