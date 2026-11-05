import 'package:flutter/foundation.dart';

import 'book.dart';

class Cart extends ChangeNotifier {
  final Map<Book, int> _qty = {};

  List<Book> get items => _qty.keys.toList();

  int get count => _qty.length;

  int qtyOf(Book b) => _qty[b] ?? 0;

  void increment(Book b) {
    _qty[b] = (_qty[b] ?? 0) + 1;
    notifyListeners();
  }

  int get total => _qty.entries.fold(
    0,
    (sum, entry) => sum + (entry.key.price * entry.value),
  );

  bool add(Book b) {
    if (_qty.containsKey(b)) {
      return false;
    } else {
      _qty[b] = 1;
      notifyListeners();
      return true;
    }
  }

  void remove(Book b) {
    _qty.remove(b);
    notifyListeners();
  }

  void clear() {
    _qty.clear();
    notifyListeners();
  }
}
