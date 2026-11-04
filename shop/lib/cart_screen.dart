import 'package:flutter/material.dart';
import 'package:shop/main.dart';

class CartScreen extends StatelessWidget {
  final List<Book> items;
  final void Function(Book) onRemove;

  const CartScreen({super.key, required this.items, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Cart")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, i) {
                final book = items[i];
                return ListTile(
                  title: Text(book.title),
                  subtitle: Text('${book.price} ₸'),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => onRemove(book),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text("Total: ${items.fold(0, (sum, b) => sum + b.price)} ₸"),
          ),
        ],
      ),
    );
  }
}
