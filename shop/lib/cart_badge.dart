import 'package:flutter/material.dart';

class CartBadge extends StatelessWidget {
  final int count;

  const CartBadge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Badge(label: Text("$count"), child: Icon(Icons.shopping_cart)),
      onPressed: () {
        Navigator.of(context).pushNamed("/cart");
      },
    );
  }
}
