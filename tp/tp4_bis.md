# 🧱 TP4 bis – Chasse aux bugs

## 🎯 Objectifs
- Lire et comprendre un code que tu n'as **pas** écrit
- Trouver des bugs qu'aucun outil ne signale
- **Prouver** un bug avec un test, puis le corriger sans rien casser
- **Justifier** tes corrections, et aussi ce que tu décides de ne pas toucher

🕐 **Durée estimée : 1 h 30** — étapes 1 à 3 en séance 5 (1 h), étapes 4 et 5 à la maison

---

## 🎬 La situation

Le ciné-club de ta ville a une application, mais le développeur est parti. `flutter analyze` ne signale **aucun problème**, la démo sur Chrome s'est bien passée, tout le monde est content. Puis les vrais utilisateurs sont arrivés.

Tu reprends le projet. Il contient **10 bugs** :
- **6** sont couverts par des tests fournis, qui échouent
- **4** ne sont signalés par **rien du tout** : à toi de les trouver, en utilisant l'app

Et **2 passages** du code ont l'air faux alors qu'ils sont corrects. Si tu les « corriges », tu perds des points.

---

## 📜 Ce que l'application doit faire

C'est ta référence : est un bug tout ce qui ne respecte pas cette liste.

**Accueil**
1. Les 5 films s'affichent, sur Android, iOS et Chrome
2. L'écran est lisible sur un téléphone de 360 px de large
3. Toucher le cœur ajoute ou retire le film des favoris, et ça se voit tout de suite
4. L'étoile trie du mieux noté au moins bien noté. La toucher à nouveau remet l'**ordre du programme**

**Panier**

5. De 1 à 10 places par film
6. Les quantités affichées sont toujours celles du panier
7. 10 % de réduction **à partir de 5 places** au total

**Recherche**

8. La recherche part 300 ms après la **dernière** frappe, pas à chaque lettre
9. Les résultats correspondent au texte saisi, **sans tenir compte des majuscules**
10. Si la recherche échoue, l'utilisateur voit un message contenant le mot « Erreur »
11. On peut quitter la page à tout moment sans provoquer d'erreur ni de recherche inutile

---

## 🪜 Étape 1 — Installer le projet

1. Copie le dossier [`tp4_bis_chasse_aux_bugs`](./tp4_bis_chasse_aux_bugs) **en dehors** du dépôt du cours. Ne change pas le nom du package.
2. Dans ce dossier, génère les plateformes et lance les tests :
   ```bash
   flutter create . --empty
   ```
   ```bash
   flutter test
   ```

✅ Tu dois voir **6 tests en échec**, de A à F. C'est normal !

3. Fais un premier commit **avant de toucher à quoi que ce soit**. Ensuite : **un commit par bug**.

---

## 🪜 Étape 2 — Utiliser l'app avant de lire le code (15 min)

Lance l'application sur Chrome, **puis sur un émulateur ou un téléphone**. Essaie d'être un utilisateur pénible : va vite, reviens en arrière, vide, supprime, recommence.

Note tout ce qui te semble bizarre, sans chercher la cause.

> **💡** Si l'application se comporte différemment sur Chrome et sur Android, tu tiens déjà un bug.

---

## 🪜 Étape 3 — Les 6 bugs avec un test

Pour chaque test en échec, dans cet ordre :

1. **Lis le test** : qu'est-ce qu'il attend ?
2. **Reproduis** le problème à la main dans l'app
3. **Trouve la cause**, pas seulement la ligne qui plante
4. **Corrige**, relance **tous** les tests, commite

Ne modifie jamais `test/chasse_test.dart`.

---

## 🪜 Étape 4 — Les 4 bugs sans test

Tous les tests sont verts ? L'application n'est pas correcte pour autant. Reprends la liste « Ce que l'application doit faire » point par point et demande-toi : *« est-ce que quelque chose vérifie ça ? »*

Pour chaque bug trouvé, **écris d'abord le test** dans `test/mes_tests_test.dart`. Il doit être **rouge avant** ta correction et **vert après**. Un bug sans test compte à moitié.

> **💡 Où chercher ?** Les 4 se voient en utilisant l'app, sans lire le code :
> - Un dans la **liste** de l'accueil
> - Un dans la **recherche**
> - Deux dans le **panier** : essaie les nombres pile à la limite d'une règle

---

## 🪜 Étape 5 — Le rapport

Crée un fichier `RAPPORT.md` à la racine, avec cette fiche pour **chacun des 10 bugs** :

```markdown
## Bug n° — titre court

- **Ce que voit l'utilisateur** : (un scénario précis, pas du vocabulaire technique)
- **Cause** : (fichier, ligne, et pourquoi ce code est faux)
- **Preuve** : (nom du test, rouge avant, vert après)
- **Correction** : (ce que tu as changé)
- **Autre solution possible** : (et pourquoi tu ne l'as pas prise)
- **Gravité** : bloquant / gênant / mineur, et pourquoi
```

Puis deux parties :

```markdown
## Ce que je n'ai pas touché
(les 2 passages suspects mais corrects, et la preuve qu'ils sont corrects)

## Si je ne pouvais en corriger que 3 avant ce soir
(lesquels, et pourquoi ceux-là)
```

---

## 🎤 Défense orale

À la fin de la séance 5, un des 6 bugs avec test est tiré au sort : tu l'expliques, code à l'écran.

---

## 💾 Rendu attendu

- Dépôt GitHub nommé **`tp4bis_nom_prenom`**, avec un commit par bug
- `RAPPORT.md` complet
- `test/mes_tests_test.dart` avec tes tests
- `flutter analyze` sans problème et `flutter test` entièrement vert

---

## 🧮 Barème de notation

| Critère | Détails | Points |
|----------|----------|--------|
| **Bugs avec test** | 0,5 point par test fourni qui passe, sans l'avoir modifié | 3 |
| **Bugs sans test** | 1 point par bug trouvé, prouvé par un test et corrigé | 4 |
| **Rapport** | Scénarios utilisateur précis, vraies causes, alternatives crédibles | 5 |
| **Fausses pistes** | Les 2 passages repérés, laissés intacts, avec une preuve | 2 |
| **Corrections ciblées** | Changements minimaux, un commit par bug, rien de cassé | 2 |
| **Défense orale** | Explication claire de la cause et de la correction | 4 |
| **Total** |  | **/20** |

### 🎁 Bonus (+1 point possible)

**À toi de piéger** : ajoute un 11e bug dans ton projet corrigé. Il doit passer `flutter analyze` et tous les tests. Échange avec un camarade : trouve celui de l'autre. +1 si tu trouves le sien, et si le tien est réaliste.

---

## 📚 Ressources utiles

- **Déboguer une app Flutter** : https://docs.flutter.dev/testing/debugging
- **Tests de widgets** : https://docs.flutter.dev/cookbook/testing/widget/introduction
- [Cheatsheet du cours](../CHEATSHEET.md)
