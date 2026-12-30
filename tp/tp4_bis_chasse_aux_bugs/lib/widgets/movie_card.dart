import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../services/cart.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onReserveTap;

  const MovieCard({
    super.key,
    required this.movie,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onReserveTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.movie, size: 40),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(movie.title, style: Theme.of(context).textTheme.titleMedium),
                Text(
                  '${movie.year} • ${movie.rating}/10 • ${formatPrice(movie.priceInCents)}',
                ),
              ],
            ),
            IconButton(
              tooltip: 'Favori',
              icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
              onPressed: onFavoriteTap,
            ),
            IconButton(
              tooltip: 'Réserver',
              icon: const Icon(Icons.add_shopping_cart),
              onPressed: onReserveTap,
            ),
          ],
        ),
      ),
    );
  }
}
