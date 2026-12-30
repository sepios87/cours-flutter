# 📘 Guide – Structure des TPs Flutter

Bienvenue dans l'arène ! Ce document explique **comment seront organisés tous les TPs Flutter** du module.
Chaque TP suit une structure identique pour vous permettre de progresser étape par étape vers un projet complet.

**Spoiler alert** : À la fin de ce module, vous serez capables de build votre propre app. Oui oui, une vraie.

---

## 📚 Glossaire des TPs

Retrouvez ci-dessous les liens directs vers les sujets de chaque TP :

- [TP0 – Configuration de l'environnement et premiers pas](./tp/tp0.md)
- [TP1 – Carte de profil interactive](./tp/tp1.md)
- [TP2 – Quiz interactif avec score](./tp/tp2.md)
- [TP2 bis – Un quiz écrit par une IA (Gemma), dans ton app](./tp/tp2_bis.md)
- [TP3 – Liste de films avec favoris (JSON local)](./tp/tp3.md)
- [TP4 – Liste de films avec API (Watchmode) et Dio](./tp/tp4.md)
- [TP4 bis – Chasse aux bugs](./tp/tp4_bis.md)
- [TP5 – Projet final en binôme](./tp/tp5.md)

---

## 🧱 Structure générale d’un TP

Chaque TP est présenté sous la forme d’un document contenant les sections suivantes :

### 1. **Titre et description**
Exemple :
```markdown
# 🧱 TP1 – Carte de profil interactive
```
Le titre indique le numéro du TP et le sujet (assez logique jusque là).
Une brève description et des **objectifs pédagogiques** vous indiquent ce que vous allez apprendre (oui, vraiment apprendre, pas juste copier-coller).

---

### 2. **🎯 Objectifs**
Cette section liste les **compétences et notions Flutter** travaillées :
- Les widgets ou concepts abordés
- Les fonctionnalités à mettre en place (ce qui va impressionner votre grand-mère)
- L'objectif d'apprentissage global : UI, navigation, data, etc.

---

### 3. **🕐 Durée estimée**
Indique le **temps moyen** prévu pour réaliser le TP.
Vous pouvez prendre plus ou moins de temps selon votre rythme (et le nombre de cafés consommés).

La date de rendu de chaque TP est indiquée dans le [planning](#-planning-des-séances). ⏰ Oui, c'est une deadline, pas une suggestion optimiste.

---

### 4. **🪜 Étapes**
Les étapes sont numérotées et décrivent **le déroulé du travail à effectuer**.  
Chaque étape contient :
- une explication simple de l’objectif (ex : “Créer un nouveau projet”)
- parfois un **exemple de code** à reproduire ou adapter
- des ✅ **indications de validation** pour vérifier que votre code fonctionne

> ⚠️ Les exemples de code sont là pour vous guider, **pas pour être copiés à la lettre**.  
> Vous pouvez (et devez) personnaliser le code à travers le style, les couleurs, les textes, etc.

---

### 5. **✅ Objectif final**
Cette partie résume **le rendu attendu à la fin du TP** (la ligne d'arrivée, le graal, le moment où vous pourrez enfin souffler) :
quelles fonctionnalités doivent être présentes et ce que l'application doit faire.

---

### 6. **💾 Rendu attendu**
Cette section indique :
- le **nom du projet Flutter** à rendre (ex : `tp1_nom_prenom`)
- les **fichiers ou captures** à déposer (souvent une capture d’écran + projet complet)
- le **format du rendu** (GitHub)

---

### 7. **🧮 Barème de notation**
Chaque TP est noté sur **20 points**, sauf le TP0, qui n'est pas noté. Le barème reprend à peu près toujours les mêmes blocs :
- **Ce qui est demandé fonctionne** : chaque fonctionnalité se vérifie en lançant l'app
- **Code** : bien rangé, noms clairs, `flutter analyze` sans avertissement (les variables `a`, `b`, `c` ne sont pas vos amies)
- **Soin** : une interface agréable, avec votre touche personnelle
- **Compréhension** : 2 minutes à l'oral, avec une question sur votre code et une petite modification en direct (exemple : « fais durer ce message 8 secondes »)

---

### 8. **🎁 Bonus**
Chaque TP comporte des bonus qui sont des **défis facultatifs** permettant d'aller plus loin (et de briller en société).

> 💡 Les bonus **n'ont pas d'instructions détaillées** : ils sont volontairement ouverts (oui, c'est fait exprès).
> Vous devez chercher par vous-même comment les réaliser à partir des notions vues en cours ou à partir de recherches et de la documentation.
> C'est là qu'on sépare les ninjas des simples mortels.
> Exemple : "Ajouter un mode sombre avec `ThemeData`" ou "Mettre en place un partage sur les réseaux".
> Conseil de pro : Stack Overflow et la doc Flutter sont vos meilleurs alliés ici.

---

### 9. **💡 Conseils**
À la fin de chaque TP, quelques astuces sont proposées :
- conseils de bonnes pratiques Flutter  
- gestion des erreurs fréquentes  
- pistes pour améliorer votre projet ou aller plus loin

---

## 📅 Organisation d'une séance de TP

Chaque séance de TP suit le déroulé suivant :

### 🎬 **Début de séance (15 minutes)**

1. **Présentation des TPs précédents** (10 min)
   - 1/2 étudiants tirés au sort présentent leur TP précédent devant la classe
   - Présentation de 5 minutes maximum par étudiant
   - Objectif : partager les solutions, apprendre des autres, s'entraîner à présenter son travail

2. **Widget of the Week** (5 min)
   - À chaque séance, un étudiant est **tiré au sort** et on visionne la vidéo "Widget of the Week" du widget qu'il a choisi
   - Ces vidéos courtes (1-2 min chacune) présentent des widgets utiles pour vos TPs
   - Playlist : https://www.youtube.com/playlist?list=PLjxrf2q8roU23XGwz3Km7sQZFTdB996iG

### 💻 **Pendant le TP**

- **Règle des 10 minutes** : Si vous êtes bloqué sur un problème pendant plus de 10 minutes, appelez l'enseignant
  - Ne restez JAMAIS bloqué en silence
  - Expliquez ce que vous avez déjà essayé
- Utilisez les ressources : documentation Flutter, Stack Overflow, vos camarades

### 🏁 **Fin de séance (5-10 minutes)**

- **Checkpoint collectif** : "Est-ce que tout est OK ?"
- Questions/réponses sur les difficultés rencontrées
- Rappel des délais de rendu

---

## 📆 Planning des séances

Le module est organisé en **7 séances d'environ 2h30 (soit 17h30)** :

Les séances 1 à 5 sont consacrées aux TP, les séances 6 et 7 au projet final.

| Séance | En classe | À la maison | À rendre au début de la séance |
|--------|-----------|-------------|--------------------------------|
| **1** | Présentation, TP0, début du TP1 (étapes 1 et 2) | Finir l'installation si besoin | - |
| **2** | TP1 (étapes 3 à 8), TP2 (étape 1) | TP2 (étapes 2 et 3) | TP0 |
| **3** | Questions sur le TP2, TP3 (étapes 1 à 6) | Finir le TP2 et les étapes 1 à 6 du TP3 | TP1 |
| **4** | Questions sur le TP3, TP4 (étapes 1 à 4) | TP3 (étape 7), TP4 (étape 7 : les tests) | TP2 |
| **5** | TP4 (étapes 5 et 6), TP4 bis (étapes 1 à 3), choix des binômes et du sujet | Finir le TP4, TP4 bis (étapes 4 et 5) | TP3 |
| **6** | TP5 : développement, chaque binôme demande une fonctionnalité à un autre | TP5, dont la fonctionnalité demandée | TP4 |
| **7** | TP5 : finalisation et démos | - | TP4 bis, TP5 |

Le **TP2 bis** (quiz écrit par Gemma) est **facultatif**, à faire à la maison après le TP2.

> 💡 Les TP sont parfois à cheval sur deux séances : fiez-vous à la dernière colonne pour les rendus.

---

## 🧰 Bonnes pratiques à suivre dans tous les TPs

- Toujours nommer vos projets `tpX_nom_prenom`
- Bien commenter votre code pour expliquer vos choix (votre futur vous dans 2 semaines vous remerciera)
- Tester sur **un vrai téléphone** quand c'est possible
- Respecter la **structure Flutter standard** (`lib/`, `assets/`, etc.)
- Ne pas laisser de code inutilisé ou de variables non nommées clairement
- **⏱️ Règle des 10 minutes** : Bloqué ? Appelez l'enseignant ! Ne perdez pas de temps à tourner en rond

---

## 🤖 Utilisation de l'IA

### ✅ Autorisé et encouragé :
- **Copilot/autocomplete** : Pas de problème pour l'autocomplétion, mais lisez et comprenez ce qui est généré sur la ligne en question (ça fait quand même gagner un temps fou)
- **Poser des questions** : ChatGPT, Claude, Codex, Gemini, etc. pour comprendre des concepts ou débloquer des problèmes
- **Aide au debugging** : Demander de l'aide pour comprendre une erreur et ne pas rester bloqué
- **Apprentissage** : Utiliser l'IA pour apprendre et comprendre de nouvelles notions

### 🧰 Un assistant réglé pour le cours (facultatif)
Copiez les fichiers du dossier [`ia/`](./ia) à la racine de votre projet Flutter : votre IA connaîtra la version de Flutter du cours et vous expliquera ce qu'elle écrit.
- [`AGENTS.md`](./ia/AGENTS.md) contient les consignes (Codex, Copilot)
- `CLAUDE.md` et `GEMINI.md` y renvoient (Claude Code, Gemini CLI)

Vous pouvez modifier `AGENTS.md` comme vous voulez : donner de bonnes consignes à une IA, ça s'apprend aussi.

### ❌ Pas trop cool :
- **Tout faire générer par l'IA** : Si vous copiez-collez du code sans le comprendre, ça se verra
- **Code trop clean trop vite** : Un code parfait et volumineux produit en quelques heures est suspect (mais possible en soi)
- **Ne pas comprendre son propre code** : Vous devez pouvoir expliquer chaque ligne de votre projet

### ⚠️ Attention si vous suivez l'option pas trop cool :
- À chaque TP, **je poserai des questions** sur votre code
- Si vous savez expliquer et comprendre ce que vous avez fait (même généré avec l'IA) : ✅ **pas de problème**
- Si vous ne savez pas l'expliquer : ❌ vous perdez les **points de compréhension** du barème (5 points sur la plupart des TP)

### 💡 Conseil :
Utilisez l'IA comme un **tuteur**, pas comme un **remplaçant**. L'objectif est d'apprendre, pas juste de produire du code. Si vous ne comprenez pas quelque chose que l'IA a généré, demandez-lui de vous l'expliquer avant de l'intégrer. En entreprise, vous pourrez utiliser l'IA pour générer des choses que vous pourrez ne pas comprendre si c'est nécessaire (même si vous aurez du mal à le maintenir), mais ici l'objectif est d'apprendre à coder vous-même ;)
