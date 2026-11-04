import 'package:flutter/material.dart';

import 'cart_badge.dart';
import 'models/book.dart';

class BooksScreen extends StatelessWidget {
  final List<Book> cart;
  final void Function(Book) onAdd;
  final int total;

  const BooksScreen({
    super.key,
    required this.cart,
    required this.onAdd,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    debugPrint("BooksScreen build");
    return Scaffold(
      appBar: AppBar(
        title: const Text("Books"),
        actions: [CartBadge(count: cart.length, total: total)],
      ),
      body: ListView.builder(
        itemCount: books.length,
        itemBuilder: (context, i) {
          final book = books[i];
          debugPrint("row ${book.title}");
          final inCart = cart.contains(book);
          return ListTile(
            leading: const Icon(Icons.book),
            title: Text(book.title),
            subtitle: Text(book.author),
            trailing: inCart
                ? const Text("Added")
                : OutlinedButton(
                    child: Text("Add"),
                    onPressed: () => onAdd(book),
                  ),
          );
        },
      ),
    );
  }
}
