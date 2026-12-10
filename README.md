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

## Répartition du travail
| Membre  | Partie |
|---------|--------|
| Diae    | Tableau de bord, test du scénario complet |
| Wissal  | Liste des projets (recherche, filtre par état), GitHub et README |
| Marawa  | Détail du projet, statut des tâches, progression |
| Safae   | Formulaire de projet, suppression en cascade |
| Kaoutar | Formulaire de tâche, affectation et priorité |

## Choix techniques par écran
<!-- Chacune écrit UN paragraphe court dans sa section : widgets, navigation, modèles, gestion d'état. -->

### Tableau de bord (Diae)
_À rédiger._

### Liste des projets (Wissal)
_À rédiger._

### Détail du projet (Marawa)
_À rédiger._

### Formulaire de projet (Safae)
_À rédiger._

### Formulaire de tâche (Kaoutar)
_À rédiger._

## Captures d'écran
Voir le dossier `screenshots/`.
