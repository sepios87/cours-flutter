# 🤖 TP2 bis – Un quiz écrit par une IA, dans ton app

## 🎯 Objectifs
- Faire tourner **Gemma**, un modèle d'IA de Google, directement sur ton appareil : sans serveur, sans clé API, sans internet une fois le modèle téléchargé
- Obtenir d'une IA des données que ton code peut utiliser (JSON), pas juste du texte
- Gérer une attente longue et des erreurs dans l'interface
- Rendre les réponses d'une IA plus fiables

🕐 **Durée estimée : 1 h 30**

Tu repars de ton **TP2**. Les questions ne sont plus écrites dans le code : l'utilisateur choisit un thème, et Gemma invente les questions et les réponses.


## 🪜 Étape 1 — Installer le plugin

Copie ton projet TP2, puis ajoute les deux packages :

```bash
flutter pub add flutter_edge_ai flutter_edge_ai_litertlm
```

- `flutter_edge_ai` : le plugin
- `flutter_edge_ai_litertlm` : le moteur qui fait tourner le modèle

> **⚠️ Tu verras parfois `flutter_gemma`** dans les tutos et les réponses des IA. C'est l'ancien nom du plugin : il est abandonné depuis octobre 2026.

---

## 🪜 Étape 2 — Parler à Gemma

Tout ce qui concerne l'IA va dans un seul fichier. Crée `lib/quiz_generator.dart` :

```dart
import 'dart:convert';
import 'dart:math';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';
import 'models.dart';

class QuizGenerator {
  /// Télécharge Gemma la première fois, puis ne fait plus rien.
  Future<void> install(void Function(int percent) onProgress) async {
    await FlutterEdgeAi.initialize(inferenceEngines: const [LiteRtLmEngine()]);
    await FlutterEdgeAi.installModelFromCatalog(
      LiteRtLmModels.gemma4E2bIt.generic,
    ).withProgress(onProgress).install();
  }

  /// Demande à Gemma un quiz sur [theme].
  Future<List<Question>> generate(String theme) async {
    final model = await FlutterEdgeAi.getActiveModel(maxTokens: 2048);
    final session = await model.openSession(
      responseFormat: ResponseFormat.jsonSchema(_quizSchema),
      randomSeed: Random().nextInt(1 << 31), // sinon, toujours les mêmes questions
    );
    try {
      await session.addQueryChunk(Message(text: _prompt(theme), isUser: true));
      return parseQuiz(await session.getResponse());
    } finally {
      await session.close();
    }
  }

  /// La consigne envoyée à Gemma.
  String _prompt(String theme) {
    // TODO: Écris et retourne ta consigne. Elle doit préciser :
    // - le nombre de questions (le même que dans _quizSchema)
    // - la langue
    // - le thème choisi par l'utilisateur
    // - ce que tu attends des bonnes et des mauvaises réponses
  }
}

/// La forme exacte de la réponse attendue. Gemma ne peut pas en sortir.
const _quizSchema = <String, Object?>{
  'type': 'object',
  'properties': {
    'questions': {
      'type': 'array',
      'minItems': 5,
      'maxItems': 5,
      'items': {
        'type': 'object',
        'properties': {
          'question': {'type': 'string'},
          'correct': {'type': 'string'},
          'wrong': {
            'type': 'array',
            'minItems': 2,
            'maxItems': 2,
            'items': {'type': 'string'},
          },
        },
        'required': ['question', 'correct', 'wrong'],
        'additionalProperties': false,
      },
    },
  },
  'required': ['questions'],
  'additionalProperties': false,
};

/// Transforme le JSON de Gemma en questions pour ton quiz.
List<Question> parseQuiz(String reply) {
  final json = jsonDecode(reply) as Map<String, dynamic>;

  // TODO: Pour chaque élément de json['questions'], crée une Question avec
  // ses 3 Answer : 'correct' (isCorrect: true) et les 2 de 'wrong' (false)
  // TODO: Mélange les réponses, sinon la bonne est toujours en premier !
}
```

> **💡 Notions clés :**
> - **Prompt** : la consigne donnée au modèle, en français, comme à une personne. « Fais un quiz » donne un résultat médiocre : plus tu es précis, meilleur est le quiz.
> - **Schéma JSON** : sans lui, l'IA répond « Bien sûr ! Voici ton quiz : … » et `jsonDecode` plante. Avec lui, la réponse a toujours la bonne forme.
> - **Session** : une conversation avec le modèle. On la ferme dans `finally`, même en cas d'erreur, pour libérer la mémoire.
> - **`shuffle()`** : mélange une liste sur place.

---

## 🪜 Étape 3 — L'écran de préparation

Crée `lib/home_page.dart` :

```dart
import 'package:material_ui/material_ui.dart';
import 'quiz_generator.dart';
import 'quiz_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final generator = QuizGenerator();
  final themeController = TextEditingController();

  int progress = 0;
  bool isReady = false; // le modèle est installé
  bool isGenerating = false;
  String? error;

  @override
  void initState() {
    super.initState();
    _install();
  }

  @override
  void dispose() {
    themeController.dispose();
    super.dispose();
  }

  Future<void> _install() async {
    try {
      await generator.install((percent) {
        if (mounted) setState(() => progress = percent);
      });
      if (mounted) setState(() => isReady = true);
    } catch (e) {
      debugPrint('$e');
      if (mounted) setState(() => error = "Impossible d'installer le modèle");
    }
  }

  Future<void> _generate() async {
    // TODO: Si le thème est vide, ne fais rien
    // TODO: Passe isGenerating à true et efface l'ancienne erreur
    // TODO: Appelle generator.generate(), puis ouvre QuizPage avec les questions
    // TODO: En cas d'erreur, affiche un message compréhensible
    // TODO: Dans tous les cas, repasse isGenerating à false
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz par IA')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 16,
          children: [
            if (error != null) Text(error!),
            if (!isReady && error == null) ...[
              LinearProgressIndicator(value: progress / 100),
              Text('Préparation de Gemma : $progress %'),
            ],
            if (isReady) ...[
              TextField(
                controller: themeController,
                decoration: const InputDecoration(
                  labelText: 'Thème du quiz',
                  hintText: "Les volcans, le foot, l'espace...",
                ),
              ),
              FilledButton(
                onPressed: isGenerating ? null : _generate,
                child: Text(isGenerating ? 'Gemma réfléchit...' : 'Créer le quiz'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
```

Il reste deux branchements :
- dans `main.dart`, ajoute `WidgetsFlutterBinding.ensureInitialized();` au début de `main()`, et mets `home: const HomePage()`
- dans `quiz_page.dart`, supprime la liste écrite en dur. `QuizPage` reçoit maintenant `questions` dans son constructeur, et tu y accèdes avec `widget.questions`

✅ Tape « les volcans » : après un temps d'attente, ton quiz du TP2 démarre avec 5 questions que personne n'a écrites. Coupe le wifi et recommence : ça marche toujours.

---

## 🪜 Étape 4 — Lui donner un cours

Joue quelques quiz sur un sujet que tu connais bien : Gemma se trompe souvent.

Ajoute un deuxième champ, plus grand (`maxLines: 6`), où l'on peut coller un texte. S'il est rempli, le prompt demande des questions **uniquement à partir de ce texte, sans rien inventer**.

> **💡 Pourquoi ça change tout ?** Un petit modèle écrit bien mais retient peu de faits, et il invente avec assurance quand il ne sait pas. Avec un texte sous les yeux, il n'a plus besoin de savoir : il lui suffit de lire.

✅ Colle un paragraphe de cours et compare : les réponses sont bien plus justes.

---

## 💾 Rendu attendu

- Projet nommé **`tp2bis_nom_prenom`**, lien GitHub (**sans le modèle** : 2,6 Go ne passent pas sur GitHub)
- Une courte vidéo : choix du thème, attente, première question

---

## 🧮 Barème de notation

| Critère | Détails | Points |
|----------|----------|--------|
| **Génération** | Consigne précise, quiz jouable créé à partir du thème choisi | 5 |
| **`parseQuiz`** | JSON bien converti, réponses mélangées | 3 |
| **Attente et erreurs** | Progression, bouton désactivé, message clair | 4 |
| **Quiz à partir d'un cours** | Deuxième champ, prompt adapté, questions tirées du texte | 3 |
| **Code** | L'IA reste dans `quiz_generator.dart`, `flutter analyze` sans avertissement | 2 |
| **Compréhension** | À l'oral, 2 minutes : une question sur ton code et une petite modification en direct | 3 |
| **Total** |  | **/20** |

---

### 🎁 Bonus (+1.5 points possibles)
- **Explication (+0.5 point)** : Gemma ajoute une phrase d'explication, affichée après chaque réponse
- **Difficulté (+0.5 point)** : facile, moyen ou difficile, au choix avant de générer
- **Tests (+0.5 point)** : 3 tests de `parseQuiz` avec du JSON écrit à la main, sans lancer Gemma

---

## 🔧 Dépannage

- **Le tout premier quiz prend plus de 30 secondes** : le plugin prépare le modèle pour ton appareil. Les suivants prennent quelques secondes.
- **Le téléchargement revient à 0 %** : la connexion a coupé, et le plugin recommence du début. Laisse l'app ouverte, il réessaie tout seul. Si ça se répète, change de réseau.
- **L'app se ferme toute seule sur le téléphone** : il manque de mémoire. Ferme les autres apps, ou passe sur ordinateur.
- **`requires minimum platform version 14.0`** (macOS) : la version minimale de l'étape 1 n'est pas changée partout.
- **Le téléchargement échoue tout de suite** : permission internet oubliée à l'étape 1.
- **`IncompleteStructuredOutputException`** : la réponse a été coupée. Demande moins de questions.

## 📚 Ressources utiles
- **Documentation du plugin** : https://flutteredge.ai
- **Package** : https://pub.dev/packages/flutter_edge_ai
