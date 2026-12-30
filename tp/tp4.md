# 🧱 TP4 – Liste de films avec API (Watchmode) et Dio

## 🎯 Objectifs
- Reprendre le projet du TP3 et le faire évoluer vers une API réelle
- Utiliser **Dio** pour effectuer des requêtes HTTP
- Intégrer l'API **Watchmode** pour récupérer des films
- Gérer les états de chargement et les erreurs réseau
- Afficher des données dynamiques provenant d'une source externe
- Combiner plusieurs appels API (liste + détails)

🕐 **Durée estimée : 2 h 30**

<p align="center">
  <img src="../img/tp4_1.png" width="300" alt="Exemple final">
</p>

---

## 🪜 Étape 1 — Préparer le projet

### Option A : Partir du TP3 (recommandé)

Si tu as déjà fait le TP3, tu vas migrer ton projet vers une API réelle.

1. **Copie ton projet TP3** dans un nouveau dossier :
   ```bash
   cp -r tp3_nom_prenom tp4_nom_prenom
   cd tp4_nom_prenom
   ```

2. **Réorganise la structure** (on va créer des dossiers plus propres) :
   ```bash
   mkdir -p lib/models lib/services lib/pages
   ```

3. **Renomme le package** : dans `pubspec.yaml`, remplace `name: tp3_nom_prenom` par `name: tp4_nom_prenom`. Sans ça, les imports `package:tp4_nom_prenom/...` des tests (étape 7) ne marcheront pas.

4. **Migration des fichiers** :
   - **Supprime** `lib/service/movie_service.dart` (on va le réécrire pour l'API)
   - **Supprime** `assets/data/movies.json` (on n'utilise plus le JSON local)
   - **Déplace** `lib/movie_list_page.dart` vers `lib/pages/movie_list_page.dart`
   - **Supprime** les références à `assets/data/movies.json` dans `pubspec.yaml`

5. **Ajoute Dio et url_launcher** (la commande choisit la dernière version compatible et met à jour `pubspec.yaml`) :
   ```bash
   flutter pub add dio url_launcher
   ```

### Option B : Créer un nouveau projet

```bash
flutter create tp4_nom_prenom
cd tp4_nom_prenom
flutter pub add dio url_launcher
```

### Obtenir la clé API Watchmode (ou regarde d'autres services si tu préfères)

<p align="center">
  <img src="../img/watchmode_api.png" width="400" alt="Watchmode">
</p>

- Va sur https://api.watchmode.com/
- Crée un compte gratuit
- Récupère ta clé API depuis ton dashboard
- Le plan gratuit te permet 1000 requêtes par mois, largement suffisant pour ce TP

> **💡 Packages utilisés :**
> - **Dio** : Package pour faire des requêtes HTTP (appeler des APIs). Il est plus complet que le package de base `http` : gestion automatique des erreurs, timeouts, intercepteurs, etc. C'est l'équivalent d'Axios en JavaScript.
> - **url_launcher** : Permet d'ouvrir des URLs externes (sites web, YouTube, etc.) depuis l'application. Très utile pour ouvrir les bandes-annonces des films.

---

## 🪜 Étape 2 — Créer les modèles pour l'API Watchmode

L'API Watchmode fonctionne en deux étapes :
1. **Liste des films** : retourne uniquement `id`, `title`, `year` (pas de poster ni description)
2. **Détails d'un film** : retourne toutes les informations complètes

Crée un fichier `lib/models/movie.dart` :

```dart
// Modèle simplifié pour la liste des films
class MovieListItem {
  final int id;
  final String title;
  final int year;

  MovieListItem({
    required this.id,
    required this.title,
    required this.year,
  });

  factory MovieListItem.fromJson(Map<String, dynamic> json) {
    return MovieListItem(
      id: json['id'],
      title: json['title'] ?? 'Sans titre',
      year: json['year'] ?? 0,
    );
  }
}

// Modèle complet pour les détails d'un film
class Movie {
  final int id;
  final String title;
  final String plotOverview;
  final int year;
  final String? poster;
  final String? backdrop;
  final double userRating;
  final List<String> genreNames;
  final String? trailer;

  Movie({
    required this.id,
    required this.title,
    required this.plotOverview,
    required this.year,
    this.poster,
    this.backdrop,
    required this.userRating,
    required this.genreNames,
    this.trailer,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'],
      title: json['title'] ?? 'Sans titre',
      plotOverview: json['plot_overview'] ?? 'Aucune description disponible',
      year: json['year'] ?? 0,
      poster: json['poster'],
      backdrop: json['backdrop'],
      userRating: (json['user_rating'] ?? 0).toDouble(),
      genreNames: (json['genre_names'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      trailer: json['trailer'],
    );
  }

  String get posterUrl =>
      poster ?? 'https://placehold.co/600x400/png';

  String get backdropUrl =>
      backdrop ?? 'https://placehold.co/600x400/png';
}
```

> **💡 Notions clés expliquées :**
> - **Deux modèles séparés** : `MovieListItem` pour la liste (léger), `Movie` pour les détails (complet). C'est une bonne pratique pour optimiser les performances.
> - **`String?`** : Le `?` signifie "nullable" (peut être null). Certains films n'ont pas de poster, donc `poster` peut être null.
> - **`as List<dynamic>?`** : Cast (conversion de type) avec possibilité de null. On dit "traite ça comme une liste, ou null si c'est pas une liste".
> - **`?.map()`** : L'opérateur `?.` (null-aware) exécute `map()` uniquement si la liste n'est pas null. Sinon il retourne null.
> - **`?? []`** : L'opérateur `??` (null-coalescing) retourne la valeur de gauche si elle n'est pas null, sinon la valeur de droite (ici une liste vide).
> - **`/png` dans l'URL placehold.co** : sans lui, le site renvoie un SVG, un format que `Image.network` ne sait pas afficher.
> - **getter** : `get posterUrl` est une propriété calculée. Elle se comporte comme une variable mais calcule une valeur à chaque accès.

---

## 🪜 Étape 3 — Créer le service API Watchmode avec Dio

Crée un fichier `lib/services/movie_service.dart` :

```dart
import 'package:dio/dio.dart';
import '../models/movie.dart';

class MovieService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.watchmode.com/v1',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  // Récupère la clé API fournie au lancement de l'app
  static const String _apiKey = String.fromEnvironment('WATCHMODE_API_KEY');

  Future<List<MovieListItem>> getMovies({int limit = 20}) async {
    final data = await _get(
      '/list-titles/',
      parameters: {'types': 'movie', 'limit': limit},
    );
    final List<dynamic> titles = data['titles'];
    return titles.map((json) => MovieListItem.fromJson(json)).toList();
  }

  Future<Movie> getMovieDetails(int movieId) async {
    final data = await _get('/title/$movieId/details/');
    return Movie.fromJson(data);
  }

  // Point de passage unique de tous les appels : la clé API et la gestion
  // des erreurs ne sont écrites qu'une seule fois.
  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, dynamic> parameters = const {},
  }) async {
    if (_apiKey.isEmpty) {
      throw Exception(
        'Clé API manquante ! Lance l\'app avec --dart-define-from-file=env.json',
      );
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: {'apiKey': _apiKey, ...parameters},
      );
      return response.data!;
    } on DioException catch (e) {
      throw Exception(_messageFor(e));
    }
  }

  String _messageFor(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout => 'Le serveur met trop de temps à répondre',
      DioExceptionType.connectionError => 'Pas de connexion internet',
      DioExceptionType.badResponse => switch (e.response?.statusCode) {
        401 => 'Clé API invalide',
        429 => 'Quota de requêtes dépassé',
        final code => 'Erreur du serveur ($code)',
      },
      _ => 'Erreur réseau inattendue',
    };
  }
}
```

**Exemple de réponse de l'API :**

Liste des films (`/list-titles/`) :
```json
{
  "titles": [
    {
      "id": 1634288,
      "title": "Wake Up Dead Man: A Knives Out Mystery",
      "year": 2025,
      "imdb_id": "tt14364480",
      "tmdb_id": 812583,
      "type": "movie"
    },
    {
      "id": 1886541,
      "title": "The Great Flood",
      "year": 2025,
      "imdb_id": "tt29927663",
      "tmdb_id": 982843,
      "type": "movie"
    }
  ]
}
```

Détails d'un film (`/title/1874486/details/`) :
```json
{
  "id": 1874486,
  "title": "Predator: Killer of Killers",
  "plot_overview": "While three of the fiercest warriors in human history...",
  "year": 2025,
  "user_rating": 7.6,
  "genre_names": ["Animation", "Action", "Science Fiction"],
  "poster": "https://cdn.watchmode.com/posters/01874486_poster_w342.jpg",
  "backdrop": null,
  "trailer": "https://www.youtube.com/watch?v=s2XXEbtT1fo"
}
```

### Comment lancer l'application avec ta clé API

Crée un fichier `env.json` à la racine du projet :

```json
{
  "WATCHMODE_API_KEY": "ta_clé_api_ici"
}
```

Et **tout de suite**, avant le moindre commit, ajoute-le à ton `.gitignore` :

```
env.json
```

**En ligne de commande :**
```bash
flutter run --dart-define-from-file=env.json
```

**Dans VS Code**, crée `.vscode/launch.json` (il ne contient aucun secret, tu peux le commiter) :

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Flutter (Development)",
      "request": "launch",
      "type": "dart",
      "toolArgs": ["--dart-define-from-file=env.json"]
    }
  ]
}
```

**Dans Android Studio :**

1. Va dans **Run** → **Edit Configurations**
2. Dans **Additional run args**, ajoute : `--dart-define-from-file=env.json`

> **💡 Notions clés expliquées :**
> - **String.fromEnvironment()** : Récupère une variable fournie à la compilation. C'est comme demander "est-ce qu'on m'a donné une valeur pour cette clé ?". Sans valeur, on obtient une chaîne vide.
> - **--dart-define-from-file** : Passe toutes les variables d'un fichier au moment de la compilation. Contrairement aux variables d'environnement classiques, elles sont intégrées dans le code compilé
> - **Validation `if (_apiKey.isEmpty)`** : Vérifie qu'une clé a bien été fournie avant de faire l'appel API
> - **try / on DioException catch** : Le code dans `try` est exécuté ; si Dio échoue (pas de réseau, timeout, erreur 401...), on saute dans `catch`. Dio lève déjà une exception pour toute réponse d'erreur : inutile de vérifier `statusCode == 200` à la main.
> - **`switch` qui renvoie une valeur** : Associe chaque type d'erreur à un message compréhensible par l'utilisateur. `||` regroupe deux cas, `_` veut dire « tout le reste ».

> **Pourquoi ne PAS hardcoder la clé API ?**
> - **Sécurité** : Si tu push ton code sur GitHub, tout le monde voit ta clé
> - **Révocation** : Si ta clé fuit, elle peut être utilisée par n'importe qui
> - **Bonnes pratiques** : En entreprise, JAMAIS de secrets dans le code
> - **Flexibilité** : Tu peux utiliser différentes clés (dev, prod) sans changer le code
>
> **⚠️ La limite à connaître** : la clé n'est plus sur GitHub, mais elle est bien **dans l'app compilée**. Quelqu'un de motivé peut l'extraire de ton APK. En production, c'est ton serveur qui garde la clé et appelle l'API.

---

## 🪜 Étape 4 — Créer la page de liste avec gestion des états

Crée un fichier `lib/pages/movie_list_page.dart` :

```dart
import 'package:material_ui/material_ui.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';
import 'movie_detail_page.dart';

class MovieListPage extends StatefulWidget {
  final MovieService movieService;

  const MovieListPage({super.key, required this.movieService});

  @override
  State<MovieListPage> createState() => _MovieListPageState();
}

class _MovieListPageState extends State<MovieListPage> {
  List<MovieListItem> movies = [];
  bool isLoading = true;
  String? errorMessage;
  final Set<int> favorites = {};

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final loadedMovies = await widget.movieService.getMovies(limit: 30);
      if (!mounted) return;
      setState(() {
        movies = loadedMovies;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  void toggleFavorite(int movieId) {
    setState(() {
      favorites.contains(movieId) ? favorites.remove(movieId) : favorites.add(movieId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎬 Films récents'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMovies,
          ),
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FavoritesPage(
                  movieService: widget.movieService,
                  favorites: favorites,
                  movies: movies,
                  toggleFavorite: toggleFavorite,
                ),
              ),
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 60, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(errorMessage!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadMovies,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: movies.length,
                  itemBuilder: (context, index) => MovieListCard(
                    movieService: widget.movieService,
                    movie: movies[index],
                    isFavorite: favorites.contains(movies[index].id),
                    onFavoriteTap: () => toggleFavorite(movies[index].id),
                  ),
                ),
    );
  }
}

// TODO: Créer la classe FavoritesPage ici (voir TP3 pour référence)

class MovieListCard extends StatelessWidget {
  final MovieService movieService;
  final MovieListItem movie;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final IconData? favoriteIcon;

  const MovieListCard({
    super.key,
    required this.movieService,
    required this.movie,
    required this.isFavorite,
    required this.onFavoriteTap,
    this.favoriteIcon,
  });

  // Génère une couleur basée sur la première lettre du titre
  Color _getColorFromLetter(String title) {
    if (title.isEmpty) return Colors.grey;

    final letter = title[0].toUpperCase();
    final colorIndex = letter.codeUnitAt(0) % 10;

    const colors = [
      Colors.red,
      Colors.pink,
      Colors.purple,
      Colors.deepPurple,
      Colors.indigo,
      Colors.blue,
      Colors.teal,
      Colors.green,
      Colors.orange,
      Colors.brown,
    ];

    return colors[colorIndex];
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MovieDetailPage(
              movieService: movieService,
              movieId: movie.id,
            ),
          ),
        ),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: _getColorFromLetter(movie.title),
            child: Text(
              movie.title.isNotEmpty ? movie.title[0].toUpperCase() : '?',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
          title: Text(movie.title),
          subtitle: Text('Année : ${movie.year}'),
          trailing: IconButton(
            icon: Icon(
              favoriteIcon ?? (isFavorite ? Icons.favorite : Icons.favorite_border),
              color: isFavorite && favoriteIcon == null ? Colors.red : null,
            ),
            onPressed: onFavoriteTap,
          ),
        ),
      ),
    );
  }
}
```

> **💡 Notions clés expliquées :**
> - **3 états** : `isLoading`, `errorMessage`, et les données. C'est le pattern classique pour gérer les appels API : chargement → succès OU erreur.
> - **Extraction de widget** : `MovieListCard` est un widget séparé réutilisable, comme dans le TP3. Améliore la lisibilité et la maintenabilité.
> - **Passage du service** : Le service est passé en paramètre à travers tous les widgets (MovieListPage → MovieListCard → MovieDetailPage). C'est le pattern de "prop drilling". Pour des apps plus complexes, on utiliserait Provider ou Riverpod.
> - **InkWell** : Rend le widget cliquable avec un effet de ripple (vague) Material Design au toucher.
> - **Navigation vers les détails** : On passe l'ID du film, pas l'objet complet. La page de détails fera un appel API pour récupérer toutes les informations (poster, synopsis, genres, etc.).

---

## 🪜 Étape 5 — Créer la page de détails avec chargement dynamique

Crée un fichier `lib/pages/movie_detail_page.dart` :

```dart
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';

class MovieDetailPage extends StatefulWidget {
  final MovieService movieService;
  final int movieId;

  const MovieDetailPage({
    super.key,
    required this.movieService,
    required this.movieId,
  });

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  Movie? movie;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMovieDetails();
  }

  Future<void> _loadMovieDetails() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final loadedMovie = await widget.movieService.getMovieDetails(widget.movieId);
      if (!mounted) return;
      setState(() {
        movie = loadedMovie;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _openTrailer() async {
    if (movie?.trailer == null) return;

    final uri = Uri.parse(movie!.trailer!);

    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d\'ouvrir la bande-annonce'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(movie?.title ?? 'Chargement...'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 60, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(errorMessage!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadMovieDetails,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image du poster
                      Image.network(
                        movie!.posterUrl,
                        width: double.infinity,
                        height: 500,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          height: 500,
                          color: Colors.grey[300],
                          child: const Icon(Icons.movie, size: 100),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Note et année
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 28),
                                const SizedBox(width: 8),
                                Text(
                                  movie!.userRating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '/ 10',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[700],
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${movie!.year}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // Genres
                            if (movie!.genreNames.isNotEmpty) ...[
                              Wrap(
                                spacing: 8,
                                children: movie!.genreNames
                                    .map((genre) => Chip(
                                          label: Text(genre),
                                          backgroundColor: Colors.blue[100],
                                        ))
                                    .toList(),
                              ),
                              const SizedBox(height: 20),
                            ],
                            // Synopsis
                            const Text(
                              'Synopsis',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              movie!.plotOverview,
                              style: const TextStyle(fontSize: 16, height: 1.5),
                            ),
                            // Bouton bande-annonce si disponible
                            if (movie!.trailer != null) ...[
                              const SizedBox(height: 20),
                              ElevatedButton.icon(
                                onPressed: _openTrailer,
                                icon: const Icon(Icons.play_circle_outline),
                                label: const Text('Voir la bande-annonce'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
```

<p align="center">
  <img src="../img/tp4_2.png" width="300" alt="Exemple final">
</p>

> **💡 Notions clés expliquées :**
> - **Chargement dynamique** : La page ne reçoit que l'ID du film et fait elle-même l'appel API pour récupérer les détails. C'est plus flexible et économise de la mémoire.
> - **`Movie?`** : Le `?` indique que `movie` peut être null (pendant le chargement ou en cas d'erreur).
> - **`movie?.title ?? 'Chargement...'`** : Opérateur null-safe. Si `movie` est null, retourne 'Chargement...', sinon retourne le titre.
> - **`movie!.userRating`** : Le `!` (null assertion) dit "je sais que movie n'est pas null ici". À utiliser uniquement quand on est sûr.
> - **Spread operator `...`** : Le `if (...) ...[widget1, widget2]` ajoute plusieurs widgets conditionnellement. C'est plus propre que des conditions imbriquées.
> - **Wrap** : Layout qui dispose les enfants horizontalement et passe à la ligne si besoin. Parfait pour les listes de genres/tags.
> - **Chip** : Widget Material Design pour afficher des étiquettes (tags, filtres, etc.).
> - **url_launcher** : Package pour ouvrir des URLs externes. `launchUrl()` l'ouvre dans le navigateur/app externe et renvoie `false` si ça échoue.
> - **LaunchMode.externalApplication** : Force l'ouverture dans une application externe (navigateur, YouTube app, etc.) au lieu d'un WebView intégré.
> - **mounted** : Vérifie que le widget est encore dans l'arbre avant un `setState()` ou une SnackBar. Indispensable après chaque `await` : l'utilisateur a pu quitter la page entre-temps.

---

## 🪜 Étape 6 — Point d'entrée de l'application

Crée ou modifie le fichier `lib/main.dart` :

```dart
import 'package:material_ui/material_ui.dart';
import 'pages/movie_list_page.dart';
import 'services/movie_service.dart';

// Instance globale du service partagée dans toute l'application
final movieService = MovieService();

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TP4 - Films Watchmode',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: MovieListPage(movieService: movieService),
    );
  }
}
```

✅ Teste ton application : tu devrais voir une liste de films récents chargés depuis l'API Watchmode !

---

## 🪜 Étape 7 — Tests unitaires et tests de widgets

Les tests permettent de vérifier automatiquement que ton code fonctionne correctement. Il existe deux types de tests importants :
- **Tests unitaires** : testent la logique pure (modèles, parsing JSON, etc.)
- **Tests de widgets** : testent l'affichage et l'interface utilisateur

### 7.1 — Tests unitaires des modèles

Crée un fichier `test/models/movie_test.dart` :

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:tp4_nom_prenom/models/movie.dart';

void main() {
  group('MovieListItem Tests', () {
    test('Parse correctement un JSON valide', () {
      // Arrange : Préparer des données JSON
      final json = {
        'id': 123,
        'title': 'Test Movie',
        'year': 2024,
      };

      // Act : Créer un MovieListItem à partir du JSON
      final movie = MovieListItem.fromJson(json);

      // Assert : Vérifier que les valeurs sont correctes
      expect(movie.id, 123);
      expect(movie.title, 'Test Movie');
      expect(movie.year, 2024);
    });

    test('Gère les valeurs nulles avec des valeurs par défaut', () {
      // JSON avec des champs manquants
      final json = {
        'id': 456,
      };

      final movie = MovieListItem.fromJson(json);

      // Vérifie que les valeurs par défaut sont appliquées
      expect(movie.id, 456);
      expect(movie.title, 'Sans titre');
      expect(movie.year, 0);
    });

    // ... et bien plus ! Crée d'autres tests pertinents :
    // - Teste d'autres cas limites
    // - Teste le parsing du modèle Movie complet
    // - Teste le getter posterUrl avec et sans poster
  });
}
```

### 7.2 — Tests de widgets

Crée un fichier `test/widgets/movie_list_card_test.dart` :

```dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tp4_nom_prenom/models/movie.dart';
import 'package:tp4_nom_prenom/pages/movie_list_page.dart';
import 'package:tp4_nom_prenom/services/movie_service.dart';

void main() {
  group('MovieListCard Widget Tests', () {
    testWidgets("Affiche correctement le titre et l'année d'un film",
        (WidgetTester tester) async {
      // Créer un film de test
      final testMovie = MovieListItem(
        id: 1,
        title: 'Test Movie',
        year: 2024,
      );

      // Construire le widget
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MovieListCard(
              movieService: MockMovieService(),
              movie: testMovie,
              isFavorite: false,
              onFavoriteTap: () {},
            ),
          ),
        ),
      );

      // Assert : Vérifier que le titre et l'année sont affichés
      expect(find.text('Test Movie'), findsOneWidget);
      expect(find.text('Année : 2024'), findsOneWidget);
    });

    testWidgets("Affiche l'icône favorite quand le film est favori",
        (WidgetTester tester) async {
      final testMovie = MovieListItem(
        id: 1,
        title: 'Favorite Movie',
        year: 2024,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MovieListCard(
              movieService: MockMovieService(),
              movie: testMovie,
              isFavorite: true,
              onFavoriteTap: () {},
            ),
          ),
        ),
      );

      // Vérifier que l'icône favorite pleine est affichée
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });

    // ... et bien plus ! Crée d'autres tests de widgets :
    // - Teste l'icône favorite_border quand isFavorite est false
    // - Teste l'affichage du CircleAvatar avec la première lettre
    // - Teste la couleur du CircleAvatar selon la première lettre
  });
}

// Mock (simulation) du MovieService pour les tests
// Permet de créer un MovieListCard sans avoir besoin d'une vraie connexion API
// Dans ces tests, on ne teste que l'affichage, donc ces méthodes ne sont jamais appelées
class MockMovieService implements MovieService {
  @override
  Future<List<MovieListItem>> getMovies({int limit = 20}) async {
    return []; // Retourne une liste vide (non utilisée dans ces tests)
  }

  @override
  Future<Movie> getMovieDetails(int movieId) async {
    // Lance une erreur car non implémenté (non utilisé dans ces tests)
    throw UnimplementedError();
  }
}
```

### Lancer les tests

```bash
flutter test
```

Tu devrais voir un résultat comme :
```
✓ Parse correctement un JSON valide
✓ Gère les valeurs nulles avec des valeurs par défaut
✓ Affiche correctement le titre et l'année d'un film
✓ Affiche l'icône favorite quand le film est favori
... et tous tes autres tests !

All tests passed!
```

> **💡 Notions clés expliquées :**
> - **group()** : Regroupe plusieurs tests liés ensemble
> - **testWidgets()** : Crée un test pour un widget Flutter
> - **WidgetTester** : Outil pour construire et interagir avec des widgets dans les tests
> - **pumpWidget()** : "Construit" le widget dans l'environnement de test
> - **find.text()** : Cherche un widget contenant un texte spécifique
> - **find.byIcon()** : Cherche un widget Icon avec une icône spécifique
> - **expect()** : Vérifie qu'une condition est vraie
> - **findsOneWidget** : Vérifie qu'exactement un widget correspond à la recherche
> - **Mock** : Fausse implémentation d'une classe pour isoler les tests. `implements MovieService` oblige le mock à proposer les mêmes méthodes que le vrai service : c'est ce qui permet de le passer à sa place.

---

## ✅ Objectif final

À la fin du TP, ton application doit :
- Charger des films depuis l'**API Watchmode** avec **Dio**
- Afficher une liste de films récents avec première lettre colorée et favoris
- Gérer les **états de chargement et d'erreur** sur toutes les pages avec messages clairs et bouton réessayer
- Faire un **second appel API** pour charger les détails complets (poster, synopsis, note, genres)
- Afficher une page de détails riche avec toutes les informations du film
- Gérer les favoris avec navigation entre liste principale et favoris
- Respecter les **bonnes pratiques** (extraction de widgets, gestion d'erreurs, instance globale du service)
- Faire des **tests unitaires** et des **tests de widgets**

---

## 💾 Rendu attendu

- Projet Flutter complet nommé : **`tp4_nom_prenom`**
- Trois captures d'écran :
  - La liste principale des films
  - La page des favoris
  - La page de détails d'un film avec poster et informations complètes
- Lien GitHub du projet
- **Important** : Ne commite PAS ta clé API ! Vérifie que `env.json` est dans ton `.gitignore` et documente comment lancer l'app dans le README

---

## 🧮 Barème de notation

| Critère | Détails | Points |
|----------|----------|--------|
| **Structure du projet** | Organisation claire en `models`, `services`, `pages` | 2 |
| **Intégration API avec Dio** | Deux appels API fonctionnels (liste + détails), clé API sécurisée | 3 |
| **Gestion des états** | Loading, erreur, et données affichées correctement sur les 2 pages | 3 |
| **Affichage de la liste** | Liste avec première lettre colorée, favoris fonctionnels | 2 |
| **Page de détails complète** | Chargement dynamique, poster, note, genres, synopsis | 3 |
| **Gestion des erreurs réseau** | Messages d'erreur clairs, bouton réessayer, mode avion géré | 2 |
| **Tests unitaires et widgets** | Au moins 3 tests unitaires (modèles) et 3 tests de widgets (MovieListCard) | 2 |
| **Navigation et UX** | Navigation fluide, gestion des favoris, design cohérent | 3 |
| **Total** |  | **/20** |

---

### 🎁 Bonus (+2 points possibles)

#### Bonus 1 : Chargement intelligent avec cache (+0.5 point)

Actuellement, chaque fois qu'un utilisateur clique sur un film déjà consulté, l'application refait un appel API. C'est inutile et ça consomme ton quota d'API ! Implémente un système de cache simple.

**Concept :** Stocker les films déjà chargés en mémoire pour éviter de les recharger.

**Où implémenter :**
- Dans `MovieService`, ajoute une variable privée `final Map<int, Movie> _cache = {};`
- Modifie la méthode `getMovieDetails(int movieId)` pour :
  1. Vérifier si le film est dans le cache avec `_cache.containsKey(movieId)`
  2. Si oui, retourner `_cache[movieId]!` immédiatement
  3. Si non, faire l'appel API comme d'habitude
  4. Après avoir récupéré les données de l'API, les stocker dans le cache : `_cache[movieId] = loadedMovie`
  5. Retourner les données

**Teste ton bonus :**
- Clique sur un film (appel API, puis stocké en cache)
- Retourne à la liste
- Active le mode avion
- Re-clique sur le même film → ça doit afficher les détails sans erreur (chargés depuis le cache) !

**Note :** Ce cache est en mémoire, il est perdu au redémarrage de l'app. Pour persister le cache, il faudrait utiliser `shared_preferences` ou `hive_ce` (hors scope de ce bonus).

#### Bonus 2 : Où regarder le film ? (+0.75 point)
Afficher sur quelles plateformes de streaming le film est disponible (Netflix, Amazon, Disney+, etc.).
Endpoint utile : `/title/{id}/sources/`

#### Bonus 3 : Casting du film (+0.75 point)
Afficher la liste des acteurs principaux du film dans la page de détails.
Endpoint utile : `/title/{id}/cast-crew/`

---

## 💡 Conseils

- **Sécurité** : Ne commite jamais ta clé API. `env.json` doit être dans ton `.gitignore` ; documente comment lancer l'app dans le README.
- **Gestion d'erreurs** : Teste ton app en mode avion pour voir si les erreurs sont bien gérées sur les deux appels API.
- **Images** : Utilise toujours `errorBuilder` pour les widgets `Image.network`.
- **Performance** : Dio ne met **rien** en cache tout seul. Chaque visite d'une page de détails consomme ton quota (voir bonus 1).
- **Debugging** : Si les appels API ne fonctionnent pas, vérifie la console pour voir les erreurs réseau et les réponses de l'API.

### 🔧 Dépannage

**Problème 1 : Tout marche en debug, mais plus rien ne charge dans l'APK**

En debug, Flutter ajoute l'accès à internet pour toi. **Pas en release.** Ajoute cette ligne dans `android/app/src/main/AndroidManifest.xml`, juste avant `<application` :

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Puis arrête et relance complètement ton application.

**Problème 2 : Problèmes d'affichage des images**

Si les images ne s'affichent pas correctement (notamment après un changement de réseau pendant le développement), essaie de redémarrer l'émulateur en **cold boot** :
1. Ferme l'émulateur
2. Dans Android Studio : **Tools > Device Manager**
3. Clique sur le menu ⋮ de ton émulateur
4. Sélectionne **Cold Boot Now**

**Problème 3 : Les posters ne s'affichent pas sur Chrome**

Le serveur d'images de Watchmode n'autorise pas la lecture depuis un autre site (règle CORS du navigateur). Demande à Flutter d'utiliser une vraie balise `<img>` :

```text
Image.network(movie!.posterUrl, webHtmlElementStrategy: WebHtmlElementStrategy.prefer)
```

Ou teste sur un émulateur, où cette règle n'existe pas.

### 🌐 Ressources utiles
- [Watchmode API Documentation](https://api.watchmode.com/)
- [Dio Package](https://pub.dev/packages/dio)
- [url_launcher Package](https://pub.dev/packages/url_launcher)
- [Guide Flutter sur les appels HTTP](https://docs.flutter.dev/cookbook/networking/fetch-data)
