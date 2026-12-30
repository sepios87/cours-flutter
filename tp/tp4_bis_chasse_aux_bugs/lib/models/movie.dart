class Movie {
  final int id;
  final String title;
  final int year;
  final double rating;
  final int priceInCents;

  const Movie({
    required this.id,
    required this.title,
    required this.year,
    required this.rating,
    required this.priceInCents,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] as int,
      title: json['title'] as String,
      year: json['year'] as int,
      rating: json['rating'] as double,
      priceInCents: json['price_in_cents'] as int,
    );
  }
}
