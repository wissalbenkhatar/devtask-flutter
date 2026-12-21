# DevTask — Gestion de projets informatiques

Mini-projet 01 · Développement mobile multiplateforme · ENIAD Berkane · Filière GINF · Pr. Mohamed Boudchiche · 2026–2027

Application Flutter qui permet à une équipe de suivre ses projets et leurs tâches.
Les données sont en mémoire (pas de serveur ni d'API).

## Installation et lancement
```bash
git clone https://github.com/wissalbenkhatar/devtask-flutter.git
cd devtask-flutter
git checkout develop
flutter pub get
flutter run          # téléphone Android ou émulateur
flutter analyze && flutter test
```

## Règles métier
- Un titre de tâche vide (ou fait d'espaces) est refusé ; un nom de projet vide aussi ; l'échéance est obligatoire.
- Une tâche appartient toujours à un projet existant (`addTask` retourne `false` sinon).
- Statuts d'une tâche : à faire → en cours → terminé.
- **Progression** d'un projet = tâches terminées ÷ tâches totales ; **0 %** si le projet n'a aucune tâche. Exemple : 2 tâches dont 1 terminée = 50 %.
- **État** d'un projet : terminé = au moins une tâche et toutes terminées ; non commencé = aucune tâche ou toutes « à faire » ; en cours = tous les autres cas.
- Supprimer un projet demande une confirmation et supprime aussi ses tâches.

## Structure du code
```
lib/
  main.dart, app.dart        point d'entrée, thème, barre du bas, routes
  models/                    Project, Task (+ enums, TaskFormArgs), Member
  data/demo_data.dart        jeu de données de démonstration
  providers/                 DevTaskProvider (état partagé, ChangeNotifier)
  screens/                   5 écrans
  widgets/                   widgets réutilisables
  utils/                     constants.dart, validators.dart
test/                        tests du provider, des validateurs, scénario complet
screenshots/<prénom>/        captures d'écran de chacune
```
Organisation de l'équipe, branches et règles Git : voir [CONTRIBUTING.md](CONTRIBUTING.md).


## Choix techniques par écran

### Formulaire de projet (Safae)
Cet écran sert à créer un projet ou à modifier un projet existant : si on lui passe un `Project`, les champs sont pré-remplis (modification), sinon il est vide (création). C'est un `StatefulWidget`, car il garde en mémoire les textes saisis (`TextEditingController`) et la date choisie avec `showDatePicker`. La validation utilise un `Form` avec une `GlobalKey<FormState>` : chaque champ a un `validator` qui vient de `validators.dart` (nom vide ou fait d'espaces refusé, échéance obligatoire). Les données passent par le `DevTaskProvider` : `addProject` et `updateProject` modifient la liste, et `deleteProject` supprime aussi les tâches du projet (suppression en cascade). Chaque méthode appelle `notifyListeners()` pour mettre à jour tous les écrans. Les règles sont vérifiées par des tests dans `validators_test.dart` et `provider_test.dart`.

## Captures d'écran
Voir le dossier `screenshots/`.
