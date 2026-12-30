import 'package:material_ui/material_ui.dart';

import '../services/cart.dart';

class CartPage extends StatefulWidget {
  final Cart cart;

  const CartPage({super.key, required this.cart});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;
    return Scaffold(
      appBar: AppBar(title: const Text('Panier')),
      body: cart.lines.isEmpty
          ? const Center(child: Text('Ton panier est vide'))
          : ListView(
              children: [
                for (final line in cart.lines)
                  CartTile(
                    line: line,
                    onChanged: () => setState(() {}),
                    onDelete: () => setState(() => cart.remove(line)),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Total : ${formatPrice(cart.totalInCents)}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
    );
  }
}

class CartTile extends StatelessWidget {
  final CartLine line;
  final VoidCallback onChanged;
  final VoidCallback onDelete;

  const CartTile({
    super.key,
    required this.line,
    required this.onChanged,
    required this.onDelete,
  });

  void _change(int seats) {
    line.seats = seats;
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final seats = line.seats;
    return ListTile(
      title: Text(line.movie.title),
      subtitle: Text('Places : $seats'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Enlever une place',
            icon: const Icon(Icons.remove),
            onPressed: seats > 1 ? () => _change(seats + 1) : null,
          ),
          IconButton(
            tooltip: 'Ajouter une place',
            icon: const Icon(Icons.add),
            onPressed: seats < Cart.maxSeatsPerMovie ? () => _change(seats + 1) : null,
          ),
          IconButton(
            tooltip: 'Supprimer',
            icon: const Icon(Icons.delete),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
