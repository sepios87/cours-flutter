import 'package:material_ui/material_ui.dart';

import '../models/movie.dart';
import '../services/cart.dart';
import '../services/movie_service.dart';
import '../widgets/movie_card.dart';
import 'cart_page.dart';
import 'search_page.dart';

class HomePage extends StatefulWidget {
  final MovieService service;

  const HomePage({super.key, required this.service});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Cart cart = Cart();
  final Set<int> favorites = {};
  List<Movie> movies = [];
  bool isLoading = true;
  bool hasError = false;
  bool sortByRating = false;

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    try {
      final loaded = await widget.service.getMovies();
      if (!mounted) return;
      setState(() {
        movies = loaded;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  /// Ordre du programme, ou du mieux noté au moins bien noté.
  List<Movie> get visibleMovies {
    if (!sortByRating) return movies;
    return [...movies]..sort((a, b) => a.rating.compareTo(b.rating));
  }

  void _toggleFavorite(Movie movie) {
    if (favorites.contains(movie.id)) {
      favorites.remove(movie.id);
    } else {
      favorites.add(movie.id);
    }
  }

  void _reserve(Movie movie) {
    cart.add(movie);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${movie.title} ajouté au panier')));
  }

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ciné-club'),
        actions: [
          IconButton(
            tooltip: 'Trier par note',
            icon: Icon(sortByRating ? Icons.star : Icons.star_border),
            onPressed: () => setState(() => sortByRating = !sortByRating),
          ),
          IconButton(
            tooltip: 'Rechercher',
            icon: const Icon(Icons.search),
            onPressed: () => _open(SearchPage(search: widget.service.searchTitles)),
          ),
          IconButton(
            tooltip: 'Panier',
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => _open(CartPage(cart: cart)),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (hasError) {
      return const Center(child: Text('Impossible de charger les films'));
    }

    final visible = visibleMovies;
    return ListView.builder(
      itemCount: visible.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text("${visible.length} films à l'affiche"),
          );
        }
        final movie = visible[index - 1];
        return MovieCard(
          movie: movie,
          isFavorite: favorites.contains(movie.id),
          onFavoriteTap: () => _toggleFavorite(movie),
          onReserveTap: () => _reserve(movie),
        );
      },
    );
  }
}
