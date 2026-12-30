import 'dart:convert';

import '../models/movie.dart';

/// Simule une API : les données sont locales, mais les réponses prennent du temps.
class MovieService {
  static const _response = '''
[
  {"id": 1, "title": "Le Fabuleux Destin d'Amélie Poulain", "year": 2001, "rating": 7.9, "price_in_cents": 650},
  {"id": 2, "title": "Inception", "year": 2010, "rating": 8.4, "price_in_cents": 850},
  {"id": 3, "title": "Alien", "year": 1979, "rating": 8, "price_in_cents": 650},
  {"id": 4, "title": "Interstellar", "year": 2014, "rating": 8.5, "price_in_cents": 850},
  {"id": 5, "title": "Batman Begins", "year": 2005, "rating": 7.7, "price_in_cents": 750}
]
''';

  Future<List<Movie>> getMovies() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final List<dynamic> data = json.decode(_response);
    return data.map((item) => Movie.fromJson(item)).toList();
  }

  Future<List<String>> searchTitles(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final List<dynamic> data = json.decode(_response);
    return [
      for (final item in data)
        if ((item['title'] as String).contains(query))
          item['title'] as String,
    ];
  }
}
