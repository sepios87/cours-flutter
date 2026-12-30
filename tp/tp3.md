# 🧱 TP3 – Liste de films avec favoris (JSON local)

## 🎯 Objectifs
- Charger et afficher des données dynamiques depuis un JSON local
- Utiliser des widgets de liste (`ListView`, `ListTile`, `GridView`)
- Gérer des favoris localement
- Structurer son code en plusieurs fichiers
- Découvrir les tests unitaires en Flutter  

🕐 **Durée estimée : 2 h à 2 h 30**

<img src="../img/tp3_1.png" width="300" alt="Exemple final">

---

## 🪜 Étape 1 — Préparer les données

Crée le projet (`flutter create tp3_nom_prenom`), puis un dossier `assets/data/` avec un fichier `movies.json` :
```json
[
  {
    "title": "Inception",
    "year": 2010,
    "poster": "https://image.tmdb.org/t/p/w500/aej3LRUga5rhgkmRP6XMFw3ejbl.jpg",
    "description": "Un voleur qui s'infiltre dans les rêves des gens pour voler leurs secrets se voit confier une mission impossible : implanter une idée dans l'esprit d'un PDG."
  },
  {
    "title": "Interstellar",
    "year": 2014,
    "poster": "https://image.tmdb.org/t/p/w500/1pnigkWWy8W032o9TKDneBa3eVK.jpg",
    "description": "Une équipe d'explorateurs voyage à travers un trou de ver dans l'espace pour assurer la survie de l'humanité face à la fin de la Terre."
  },
  {
    "title": "The Dark Knight",
    "year": 2008,
    "poster": "https://image.tmdb.org/t/p/w500/pyNXnq8QBWoK3b37RS6C3axwUOy.jpg",
    "description": "Batman affronte le Joker, un criminel chaotique qui plonge Gotham dans l'anarchie et force le chevalier noir à affronter ses propres limites morales."
  }
]
```

Déclare ensuite le fichier dans `pubspec.yaml`, sinon Flutter ne le trouvera pas :
```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/data/movies.json
```

---

## 🪜 Étape 2 — Charger les données du JSON

Crée un fichier `lib/service/movie_service.dart` :

```dart
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class Movie {
  // TODO: Déclare les 4 propriétés finales :
  // - title (String)
  // - year (int)
  // - poster (String)
  // - description (String)

  // TODO: Crée le constructeur avec des paramètres nommés required

  // TODO: Crée un factory constructor Movie.fromJson(Map<String, dynamic> json)
  // qui retourne une instance de Movie en lisant les valeurs du json
}

class MovieService {
  Future<List<Movie>> loadLocalMovies() async {
    final data = await rootBundle.loadString('assets/data/movies.json');
    final List<dynamic> jsonList = json.decode(data);
    return jsonList.map((json) => Movie.fromJson(json)).toList();
  }
}
```

> **💡 Rappel TP2** : Tu as déjà créé des modèles similaires (`Answer`, `Question`). Le pattern est le même ici !

> **💡 Notions clés expliquées :**
> - **Future** : Représente une valeur qui sera disponible "dans le futur". Comme commander une pizza : tu n'as pas encore la pizza (Future), mais tu l'auras bientôt si le livreur arrive (on espère).
> - **async/await** : `async` dit "cette fonction va prendre du temps", `await` dit "attends ici que ça se termine". C'est comme attendre que ton café soit prêt avant de le boire (sinon, c'est chaud !).
> - **factory constructor** : Une méthode spéciale pour créer des objets. Ici, `Movie.fromJson()` transforme des données brutes JSON en objet Movie structuré. Exemple :
> ```dart
> factory Movie.fromJson(Map<String, dynamic> json) {
>   return Movie(
>     title: json['title'],
>     // ... autres propriétés
>   );
> }
> ```
> - **rootBundle.loadString()** : Charge un fichier texte depuis les assets (comme lire un fichier sur le disque).

---

## 🪜 Étape 3 — Afficher la liste des films

Commençons par créer une liste simple sans favoris pour bien comprendre les bases.

Crée un fichier `lib/movie_list_page.dart` :

```dart
import 'package:material_ui/material_ui.dart';
import 'service/movie_service.dart';

class MovieListPage extends StatefulWidget {
  final MovieService movieService;

  const MovieListPage({super.key, required this.movieService});

  @override
  State<MovieListPage> createState() => _MovieListPageState();
}

class _MovieListPageState extends State<MovieListPage> {
  List<Movie> movies = [];

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    final loadedMovies = await widget.movieService.loadLocalMovies();
    if (!mounted) return;
    setState(() => movies = loadedMovies);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎬 Liste de films'),
      ),
      body: movies.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: movies.length,
              itemBuilder: (context, index) {
                final movie = movies[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(
                        movie.poster,
                        width: 50,
                        height: 75,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 50,
                          height: 75,
                          color: Colors.grey[300],
                          child: const Icon(Icons.movie),
                        ),
                      ),
                    ),
                    title: Text(movie.title),
                    subtitle: Text('${movie.year}'),
                  ),
                );
              },
            ),
    );
  }
}
```

> **💡 Notions clés expliquées :**
> - **widget.movieService** : Dans une classe `State`, on accède aux propriétés du `StatefulWidget` parent via `widget.`.
> - **initState()** : Appelé UNE SEULE FOIS quand le widget est créé. Parfait pour charger des données initiales.
> - **ListView.builder()** : Crée une liste optimisée qui ne construit que les éléments visibles à l'écran (performant pour de longues listes).
> - **ClipRRect** : Découpe un widget avec des coins arrondis. Ici, on arrondit les angles des images de films.
> - **if (!mounted) return** : Après un `await`, l'utilisateur a pu quitter la page. Appeler `setState()` sur une page détruite provoque une erreur : on vérifie donc avant.
> - **errorBuilder** : Fonction appelée quand une image ne charge pas. Permet d'afficher un widget de remplacement (icône, placeholder, etc.). Le `_` veut dire « je reçois ce paramètre mais je ne m'en sers pas ».

✅ Lance ton app avec `flutter run` : tu devrais voir une liste de films !

---

## 🪜 Étape 4 — Ajouter la gestion des favoris

Maintenant, ajoutons la possibilité de mettre des films en favoris. On va :
1. Extraire le code de la carte dans un widget `MovieCard` réutilisable
2. Ajouter la gestion des favoris
3. Créer une page dédiée aux favoris

### 4.1 — Créer le widget MovieCard réutilisable

Ajoute ce widget **à la fin** du fichier `lib/movie_list_page.dart` :

```dart
class MovieCard extends StatelessWidget {
  final Movie movie;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final IconData? favoriteIcon;

  const MovieCard({
    super.key,
    required this.movie,
    required this.isFavorite,
    required this.onFavoriteTap,
    this.favoriteIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.network(
            movie.poster,
            width: 50,
            height: 75,
            fit: BoxFit.cover,
            // TODO: Ajoute errorBuilder pour gérer les erreurs de chargement
            // (réutilise le même pattern que dans l'étape 3)
          ),
        ),
        title: Text(movie.title),
        subtitle: Text('${movie.year}'),
        trailing: IconButton(
          icon: Icon(
            favoriteIcon ?? (isFavorite ? Icons.favorite : Icons.favorite_border),
            color: isFavorite && favoriteIcon == null ? Colors.red : null,
          ),
          onPressed: onFavoriteTap,
        ),
      ),
    );
  }
}
```

> **💡 Notions clés expliquées :**
> - **VoidCallback** : Type pour une fonction qui ne prend aucun paramètre et ne retourne rien. Équivalent à `void Function()`.

### 4.2 — Modifier MovieListPage pour utiliser MovieCard et gérer les favoris

Remplace la classe `_MovieListPageState` dans `lib/movie_list_page.dart` par :

```dart
class _MovieListPageState extends State<MovieListPage> {
  List<Movie> movies = [];
  final Set<String> favorites = {};

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    final loadedMovies = await widget.movieService.loadLocalMovies();
    if (!mounted) return;
    setState(() => movies = loadedMovies);
  }

  void toggleFavorite(String title) {
    // TODO: Implémente cette méthode
    // - Si le titre est déjà dans favorites, retire-le
    // - Sinon, ajoute-le
    // - N'oublie pas d'appeler setState() pour rafraîchir l'UI !
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎬 Liste de films'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FavoritesPage(
                  favorites: favorites,
                  movies: movies,
                  toggleFavorite: toggleFavorite,
                ),
              ),
            ),
          ),
        ],
      ),
      body: movies.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: movies.length,
              itemBuilder: (context, index) => MovieCard(
                movie: movies[index],
                isFavorite: favorites.contains(movies[index].title),
                onFavoriteTap: () => toggleFavorite(movies[index].title),
              ),
            ),
    );
  }
}
```

> **💡 Notions clés expliquées :**
> - **Set** : Une collection qui ne peut pas contenir de doublons. Ici, `Set<String>` stocke les titres favoris (impossible d'ajouter deux fois le même film).
> - **Opérateur ternaire** : `condition ? siVrai : siFaux`. Ici, on l'utilise pour ajouter ou retirer un favori en une ligne.
> - **Navigator.push()** : Change de page en "empilant" une nouvelle page par-dessus l'actuelle (comme ajouter une carte sur un tas).

### 4.3 — Créer la page des favoris

À toi de jouer ! Crée un `StatefulWidget` nommé `FavoritesPage` **à la fin** du fichier `lib/movie_list_page.dart` (avant `MovieCard`).

Cette page doit recevoir 3 paramètres dans son constructeur :
- `favorites` : le Set contenant les titres favoris
- `movies` : la liste complète des films
- `toggleFavorite` : la fonction pour ajouter/retirer des favoris

Dans le `build()`, filtre la liste des films pour ne garder que ceux qui sont dans les favoris (utilise `.where()` puis `.toList()`). Affiche-les ensuite dans une `ListView.builder` en utilisant le widget `MovieCard` avec `favoriteIcon: Icons.delete` pour retirer un favori. Si la liste est vide, affiche un message au centre.

> **💡 Notions clés à utiliser :**
> - **where()** : Filtre une liste selon une condition (garde seulement certains éléments)
> - **toList()** : Convertit un `Iterable` en `List`
> - **Réutilisation de widget** : Le même `MovieCard` peut être utilisé dans plusieurs contextes différents

✅ Teste ton app : tu devrais pouvoir ajouter des favoris et voir la page dédiée !

### 4.4 — Pouvoir annuler une suppression

Un appui trop rapide sur 🗑️ et le favori est perdu. Dans la page des favoris, supprimer un film doit afficher un message « *Inception* retiré des favoris » avec un bouton **Annuler**, pendant **4 secondes**.

```dart
ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar() // remplace le message précédent au lieu de le mettre en file d'attente
  ..showSnackBar(
    SnackBar(
      content: Text('${movie.title} retiré des favoris'),
      duration: const Duration(seconds: 4),
      persist: false,
      action: SnackBarAction(
        label: 'Annuler',
        onPressed: () {
          // TODO: Remets le film dans les favoris
        },
      ),
    ),
  );
```

✅ Vérifie ces 4 cas :
1. Je supprime et j'attends : le message part au bout de 4 secondes et le film reste supprimé.
2. Je supprime et j'appuie sur **Annuler** : le film revient dans la liste.
3. Je supprime deux films à la suite : seul le message du deuxième est affiché.
4. Je supprime, je reviens **tout de suite** à la liste principale, puis j'appuie sur **Annuler** : pas d'erreur dans la console, et le film est de nouveau en favori.

> **💡 Indice pour le cas 4** : le message survit au changement de page, mais ta `FavoritesPage` n'existe plus. Relis l'explication de `mounted` à l'étape 3.

---

## 🪜 Étape 5 — Ajouter la page de détails

Dernière étape : créer une page de détails pour chaque film.

### 5.1 — Rendre MovieCard cliquable

Modifie le widget `MovieCard` dans `lib/movie_list_page.dart`. Entoure le `ListTile` avec un `InkWell` :

```dart
class MovieCard extends StatelessWidget {
  final Movie movie;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final IconData? favoriteIcon;

  const MovieCard({
    super.key,
    required this.movie,
    required this.isFavorite,
    required this.onFavoriteTap,
    this.favoriteIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MovieDetailPage(
              movie: movie,
              isFavorite: isFavorite,
              onFavoriteTap: onFavoriteTap,
            ),
          ),
        ),
        child: ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.network(
              movie.poster,
              width: 50,
              height: 75,
              fit: BoxFit.cover,
              // TODO: Ajoute errorBuilder (même pattern qu'avant)
            ),
          ),
          title: Text(movie.title),
          subtitle: Text('${movie.year}'),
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

> **💡 Notion clé :**
> - **InkWell** : Rend un widget cliquable avec un effet de "vague" visuel au toucher (Ripple effect du Material Design).

### 5.2 — Créer la page de détails

Ajoute cette classe **à la fin** du fichier `lib/movie_list_page.dart` :

```dart
class MovieDetailPage extends StatefulWidget {
  final Movie movie;
  final bool initialIsFavorite;
  final VoidCallback onFavoriteTap;

  const MovieDetailPage({
    super.key,
    required this.movie,
    required bool isFavorite,
    required this.onFavoriteTap,
  }) : initialIsFavorite = isFavorite;

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  late bool isFavorite;

  @override
  void initState() {
    super.initState();
    isFavorite = widget.initialIsFavorite;
  }

  void _toggleFavorite() {
    setState(() => isFavorite = !isFavorite);
    widget.onFavoriteTap();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.movie.title),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : null,
            ),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              widget.movie.poster,
              width: double.infinity,
              height: 400,
              fit: BoxFit.cover,
              // TODO: Ajoute errorBuilder ici aussi (hauteur 400, grande icône)
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16),
                      const SizedBox(width: 8),
                      Text('${widget.movie.year}', style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Synopsis',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.movie.description,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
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

<img src="../img/tp3_2.png" width="300" alt="Exemple final">

> **💡 Notions clés expliquées :**
> - **late** : Indique qu'une variable sera initialisée plus tard, mais avant d'être utilisée. Ici, `late bool isFavorite` est initialisée dans `initState()`.

✅ Teste ton app : clique sur un film pour voir sa page de détails avec le synopsis !

---

## 🪜 Étape 6 — Finaliser l'application avec le main.dart

Crée ou modifie le fichier `lib/main.dart` :

```dart
import 'package:material_ui/material_ui.dart';
import 'movie_list_page.dart';
import 'service/movie_service.dart';

final movieService = MovieService();

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TP3 - Liste de films',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: MovieListPage(movieService: movieService),
    );
  }
}
```

✅ Lance ton app avec `flutter run` : tu devrais maintenant avoir une application complète avec liste, favoris et détails !

---

## 🪜 Étape 7 — Améliorer l'interface et rajouter un player vidéo

- Rajouter un player video pour les bandes annonces (soit via un lecteur youtube soit video un lecteur d'asset interne)
- Transformer la liste en **grille** (`GridView.builder`) avec un bouton pour basculer entre les modes
- Ajouter une **barre de recherche** (`TextField` + `setState`) pour filtrer les films par titre
- Mettre une **animation** sur les favoris (`AnimatedIcon` ou `Hero` pour les transitions)
- Ajouter un **tri** des films par année ou titre (avec un menu déroulant)
- Améliorer la **page de détails** : ajouter une note, un genre, des acteurs, etc.

---

## ✅ Objectif final

À la fin du TP, ton application doit :
- Charger des films depuis un **JSON local**
- Les afficher dans une **liste claire et responsive**
- Permettre de **mettre ou retirer des favoris**, et d'**annuler** une suppression
- Afficher une **page séparée** listant uniquement les favoris
- Afficher une **page de détails** pour chaque film avec son synopsis
- Gérer les **erreurs de chargement d'images** avec un placeholder  

---

## 💾 Rendu attendu

- Projet complet nommé : **`tp3_nom_prenom`**
- Trois captures d'écran :
  - La liste principale des films
  - La page des favoris
  - La page de détails d'un film
- Lien GitHub du projet

---

## 🧮 Barème de notation

| Critère | Détails | Points |
|----------|----------|--------|
| **Structure du projet** | Fichiers bien organisés (`main`, `service`, `pages`) | 2 |
| **Chargement des données** | JSON bien lu et affiché sans erreur | 2 |
| **Affichage de la liste** | Liste lisible et responsive avec `MovieCard` | 2 |
| **Gestion des favoris** | Ajout/suppression fonctionnels sur liste et détails | 3 |
| **Page de détails** | Page complète avec poster, synopsis, année | 3 |
| **Navigation** | Transitions fluides entre les 3 pages | 1 |
| **Page des favoris** | FavoritesPage fonctionnelle, bouton « Annuler » pendant 4 s | 3 |
| **Design et ergonomie** | Couleurs, marges, icônes, lisibilité | 2 |
| **Code et bonnes pratiques** | Extraction de widgets, style Flutter/Dart propre | 2 |
| **Total** |  | **/20** |

---

### 🎁 Bonus (+3 points possibles)

#### Bonus 1 : Tests unitaires pour MovieService (+1 point) - [Documentation tests unitaires](https://docs.flutter.dev/cookbook/testing/unit/introduction)
Créer un fichier `test/movie_service_test.dart` et écrire au moins 3 tests unitaires qui vérifient :
- Le chargement correct des données depuis le JSON
- Le parsing et la conversion en objets `Movie`
- Le nombre de films retournés correspond au JSON
- ou autre chose de pertinent si tu veux !

#### Bonus 2 : GridView avec plusieurs modes d'affichage (+0.5 point)
Ajouter un bouton dans l'AppBar pour basculer entre deux modes d'affichage :
- Mode Liste (`ListView`) : affichage actuel
- Mode Grille (`GridView.builder`) : affichage en grille 2 colonnes avec cartes visuelles

#### Bonus 3 : Ajout de filtres et tri (+0.5 point)
Améliorer l'expérience utilisateur avec des fonctionnalités de filtrage :
- Ajouter un menu déroulant pour trier les films
- Ajouter une barre de recherche pour filtrer par titre

#### Bonus 4 : Nettoyer un JSON sale (+1 point)
Dans la vraie vie, les données sont rarement propres. Charge [`tp3_movies_sale.json`](./tp3_movies_sale.json) à la place de `movies.json` : un seul film mal rempli suffit à faire disparaître tous les autres.

Nettoie les données dans un fichier `lib/service/movie_cleaner.dart`, avec ces règles :

| Donnée | Règle |
|---|---|
| Élément qui n'est pas un film (`null`, texte) | Ignoré |
| Titre | Espaces autour retirés. Parfois rangé dans `name` au lieu de `title`. Vide ou absent : film **ignoré** |
| Année | `2014`, `"2014"`, `1999.0` et `"2008-07-16"` sont acceptés. Illisible, ou hors de 1888-2100 : `null` |
| Affiche | `http://` devient `https://`. Absente : texte vide, l'`errorBuilder` prend le relais |
| Synopsis | Balises HTML retirées, `&amp;` devient `&`. Absent : « Aucun synopsis » |
| Doublon | Même titre (sans tenir compte des majuscules) **et** même année : on garde le premier |

✅ Tu dois garder **11 films sur 17**, et chacun des deux *Dune* (1984 et 2021) doit avoir son propre cœur de favori.

---

## 💡 Conseils
- Teste ton app sur plusieurs tailles d'écran.
- Utilise `FutureBuilder` si tu veux afficher le chargement plus proprement.
- Ajoute plus de films dans ton JSON pour tester le scroll et les performances.
- Garde ton code propre et bien séparé : c'est le début d'une vraie architecture Flutter !
- Pour les bonus tests, lance `flutter test` dans ton terminal pour exécuter tes tests unitaires.

### 🔧 Dépannage
**Problèmes d'affichage des images ?**
Si les images ne s'affichent pas correctement (notamment après un changement de réseau pendant le développement), essaie de redémarrer l'émulateur en **cold boot** :
1. Ferme l'émulateur
2. Dans Android Studio : **Tools > Device Manager**
3. Clique sur le menu ⋮ de ton émulateur
4. Sélectionne **Cold Boot Now**

Cela peut résoudre les problèmes de cache réseau et d'affichage des images.

### ⚠️ Limitations actuelles
- **Favoris non persistants** : Les favoris sont stockés en mémoire (`Set<String>`) et sont perdus à chaque redémarrage de l'application. Pour les conserver, il faudrait utiliser un système de stockage local comme `shared_preferences` ou `hive_ce` !

---

## 📚 Ressources utiles

- **ListView** : https://api.flutter.dev/flutter/widgets/ListView-class.html
- **JSON et sérialisation** : https://docs.flutter.dev/data-and-backend/json
- **FutureBuilder** : https://api.flutter.dev/flutter/widgets/FutureBuilder-class.html
