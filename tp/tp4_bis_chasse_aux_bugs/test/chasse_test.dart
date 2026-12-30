// Tests fournis : ne les modifie pas.
// Écris les tiens dans test/mes_tests_test.dart.
import 'package:chasse_aux_bugs/models/movie.dart';
import 'package:chasse_aux_bugs/pages/cart_page.dart';
import 'package:chasse_aux_bugs/pages/home_page.dart';
import 'package:chasse_aux_bugs/pages/search_page.dart';
import 'package:chasse_aux_bugs/services/cart.dart';
import 'package:chasse_aux_bugs/services/movie_service.dart';
import 'package:chasse_aux_bugs/widgets/movie_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const alien = Movie(id: 1, title: 'Alien', year: 1979, rating: 8.1, priceInCents: 650);
const batman = Movie(id: 2, title: 'Batman', year: 2005, rating: 7.7, priceInCents: 750);

class FakeMovieService implements MovieService {
  @override
  Future<List<Movie>> getMovies() async => [alien, batman];

  @override
  Future<List<String>> searchTitles(String query) async => [];
}

void main() {
  test('A. les films se chargent', () async {
    final movies = await MovieService().getMovies();
    expect(movies, hasLength(5));
  });

  testWidgets('B. un titre long tient sur un petit téléphone', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MovieCard(
            movie: const Movie(
              id: 3,
              title: "Le Fabuleux Destin d'Amélie Poulain",
              year: 2001,
              rating: 7.9,
              priceInCents: 650,
            ),
            isFavorite: false,
            onFavoriteTap: () {},
            onReserveTap: () {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('C. le cœur se remplit quand on le touche', (tester) async {
    await tester.pumpWidget(MaterialApp(home: HomePage(service: FakeMovieService())));
    await tester.pump();
    await tester.tap(find.byTooltip('Favori').first);
    await tester.pump();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('D. le bouton moins enlève une place', (tester) async {
    final cart = Cart()
      ..add(alien)
      ..add(alien)
      ..add(alien);
    await tester.pumpWidget(MaterialApp(home: CartPage(cart: cart)));
    await tester.tap(find.byTooltip('Enlever une place'));
    await tester.pump();
    expect(find.text('Places : 2'), findsOneWidget);
  });

  testWidgets('E. une frappe rapide ne lance qu\'une recherche', (tester) async {
    final queries = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: SearchPage(
          search: (query) async {
            queries.add(query);
            return [];
          },
        ),
      ),
    );
    for (final text in ['b', 'ba', 'bat']) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 300));
    expect(queries, ['bat']);
  });

  testWidgets('F. une recherche qui échoue prévient l\'utilisateur', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: SearchPage(search: (_) async => throw Exception('réseau'))),
    );
    await tester.enterText(find.byType(TextField), 'bat');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.textContaining('Erreur'), findsOneWidget);
  });
}
