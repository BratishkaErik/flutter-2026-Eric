import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'cart_badge.dart';
import 'models/book.dart';
import 'models/cart.dart';

class BooksScreen extends StatelessWidget {
  const BooksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint("BooksScreen build");
    return Scaffold(
      appBar: AppBar(title: const Text("Books"), actions: [const CartBadge()]),
      body: ListView.builder(
        itemCount: books.length,
        itemBuilder: (context, i) {
          final book = books[i];
          debugPrint("row ${book.title}");
          final inCart = context.watch<Cart>().items.contains(book);
          return ListTile(
            leading: const Icon(Icons.book),
            title: Text(book.title),
            subtitle: Text(book.author),
            trailing: inCart
                ? const Text("Added")
                : OutlinedButton(
                    child: const Text("Add"),
                    onPressed: () {
                      final ok = context.read<Cart>().add(book);
                      if (ok) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Added "${book.title}"'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      }
                    },
                  ),
          );
        },
      ),
    );
  }
}
