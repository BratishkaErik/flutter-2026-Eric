import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/cart.dart';

class CartBadge extends StatelessWidget {
  const CartBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    final count = cart.count;
    final total = cart.total;
    return IconButton(
      icon: Badge(
        label: Text('$count ($total ₸)'),
        child: const Icon(Icons.shopping_cart),
      ),
      onPressed: () {
        Navigator.of(context).pushNamed("/cart");
      },
    );
  }
}
