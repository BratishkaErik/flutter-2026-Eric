import 'package:flutter/material.dart';

import 'cart_badge.dart';
import 'main.dart';

class BooksScreen extends StatelessWidget {
  final List<Book> cart;
  final void Function(Book) onAdd;

  const BooksScreen({super.key, required this.cart, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Books"),
        actions: [CartBadge(count: cart.length)],
      ),
      body: ListView.builder(
        itemCount: books.length,
        itemBuilder: (context, i) {
          final book = books[i];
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
