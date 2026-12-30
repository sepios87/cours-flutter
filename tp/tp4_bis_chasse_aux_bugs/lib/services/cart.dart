import '../models/movie.dart';

class CartLine {
  final Movie movie;
  int seats;

  CartLine({required this.movie, this.seats = 1});
}

class Cart {
  static const maxSeatsPerMovie = 10;

  final List<CartLine> lines = [];

  void add(Movie movie) {
    for (final line in lines) {
      if (line.movie.id == movie.id) {
        line.seats++;
        return;
      }
    }
    lines.add(CartLine(movie: movie));
  }

  void remove(CartLine line) => lines.remove(line);

  int get totalSeats => lines.fold(0, (sum, line) => sum + line.seats);

  int get totalInCents {
    final total = lines.fold(
      0,
      (sum, line) => sum + line.movie.priceInCents * line.seats,
    );
    // Tarif de groupe : 10 % de réduction à partir de 5 places
    if (totalSeats > 5) return total * 90 ~/ 100;
    return total;
  }
}

String formatPrice(int cents) =>
    '${(cents / 100).toStringAsFixed(2).replaceAll('.', ',')} €';
