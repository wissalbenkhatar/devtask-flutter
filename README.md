# DevTask — Gestion de projets informatiques

Mini-projet 01 · Développement mobile multiplateforme · ENIAD Berkane · Filière GINF · Pr. Mohamed Boudchiche · 2026–2027

Application Flutter qui permet à une équipe de suivre ses projets et leurs tâches : créer un projet avec une échéance, lui ajouter des tâches affectées aux membres, faire avancer chaque tâche (à faire → en cours → terminé) et suivre la progression.
Les projets et les tâches sont sauvegardés sur le téléphone avec `shared_preferences` (pas de serveur ni d'API).

**Équipe :** Diae, Wissal, Marwa, Safae, Kaoutar.

## Installation et lancement
```bash
git clone https://github.com/wissalbenkhatar/devtask-flutter.git
cd devtask-flutter
git checkout develop
flutter pub get
flutter run                     # téléphone Android ou émulateur
flutter analyze && flutter test # vérifications
```

## Fonctionnalités
- **Tableau de bord** : nombre de projets, de tâches et de tâches terminées (avec le pourcentage), bandeau des projets en retard ou à échéance proche, projets récents.
- **Liste des projets** : recherche par nom, filtre par état (non commencé, en cours, terminé), progression de chaque projet.
- **Détail du projet** : informations du projet, progression, liste des tâches avec filtre « Toutes / Restantes », changement de statut, modification et suppression.
- **Formulaire de projet** : création et modification (nom, description, échéance).
- **Formulaire de tâche** : création et modification (titre, membre affecté, priorité, statut).

## Règles métier
- Un titre de tâche vide (ou fait d'espaces) est refusé ; un nom de projet vide aussi ; l'échéance est obligatoire.
- Une tâche appartient toujours à un projet existant (`addTask` retourne `false` sinon).
- Statuts d'une tâche : à faire → en cours → terminé.
- **Progression** d'un projet = tâches terminées ÷ tâches totales ; **0 %** si le projet n'a aucune tâche. Exemple : 2 tâches dont 1 terminée = 50 %.
- **État** d'un projet : terminé = au moins une tâche et toutes terminées ; non commencé = aucune tâche ou toutes « à faire » ; en cours = tous les autres cas.
- **En retard** : échéance passée et projet non terminé. **Échéance proche** : dans les 7 prochains jours (aujourd'hui compris).
- Supprimer un projet demande une confirmation et supprime aussi ses tâches.
- Chaque modification passe par le provider, qui appelle `notifyListeners()` : tous les écrans se mettent à jour.

## Données de démonstration
5 membres et 3 projets (fichier `lib/data/demo_data.dart`) :

| Projet | Tâches | Progression | État |
| --- | --- | --- | --- |
| Site Web | 4, dont 1 terminée | 25 % | En cours |
| Application mobile | 3, toutes terminées | 100 % | Terminé |
| Migration base de données | aucune | 0 % | Non commencé, en retard |

## Structure du code
```
lib/
  main.dart, app.dart        point d'entrée, thème, barre du bas, routes nommées
  models/                    Project, Task (+ enums, TaskFormArgs), Member
  data/demo_data.dart        jeu de données de démonstration
  providers/                 DevTaskProvider (état partagé, ChangeNotifier)
  screens/                   les 5 écrans
  widgets/                   widgets réutilisables (cartes, badges, barre de progression…)
  utils/                     couleurs, thème, constantes, validateurs
test/                        tests du provider, des validateurs et du scénario complet
screenshots/<prénom>/        captures d'écran de chacune
```

## Choix techniques
- **Gestion d'état** : un seul `DevTaskProvider` (`ChangeNotifier`), fourni à toute l'appli par `ChangeNotifierProvider` dans `main.dart`. Les écrans lisent les données avec `context.watch` (affichage) et appellent les méthodes avec `context.read` (actions). Les listes internes sont privées et exposées en lecture seule.
- **Navigation** : une barre du bas à 2 onglets (`NavigationBar` + `IndexedStack`) pour le tableau de bord et la liste, et des **routes nommées** (`onGenerateRoute`) pour le détail et les formulaires, avec des arguments typés (id du projet, `Project?`, `TaskFormArgs`).
- **Modèles** : classes immuables avec `copyWith` ; statuts, priorités et états en `enum` (aucune faute de frappe possible).
- **Listes** : `ListView.builder` pour les listes de projets et de tâches.
- **Tests** : chaque règle métier est vérifiée dans `test/` (progression, 0 % sans tâche, recalcul après modification ou suppression, tâche liée à un projet existant, titres vides refusés, suppression en cascade, retards et échéances, scénario complet).

## Répartition du travail

| Membre | Écran | Méthodes du provider | Autres contributions |
| --- | --- | --- | --- |
| Diae | Tableau de bord | `projectCount`, `taskCount`, `doneTaskCount`, `isOverdue`, `isDueSoon` | Bandeau des retards, icône de l'appli, scénario complet |
| Wissal | Liste des projets | `stateOf`, `filterProjects` | Socle, dépôt GitHub, thème Figma, fusion des PR |
| Marwa | Détail du projet | `changeStatus`, `deleteTask` | `TaskTile`, `ProgressBar` |
| Safae | Formulaire de projet | `addProject`, `updateProject`, `deleteProject` | Validateurs du projet, `ConfirmDialog` |
| Kaoutar | Formulaire de tâche | `addTask`, `updateTask` | Validateur du titre |

Organisation de l'équipe, branches et règles Git : voir [CONTRIBUTING.md](CONTRIBUTING.md).

## Choix techniques par écran

### Tableau de bord (Diae)
Un `StatelessWidget` qui lit le provider avec `context.watch` : les compteurs (`projectCount`, `taskCount`, `doneTaskCount`) sont des getters recalculés à chaque lecture, donc toujours à jour après un `notifyListeners()`. L'en-tête utilise `Stack` + `Positioned` (cercles décoratifs) et `Transform.translate` pour faire chevaucher les cartes, comme dans la maquette Figma. `StatCard` est un widget réutilisable (icône, valeur, libellé, couleurs `AppColors`). Un bandeau signale les projets en retard (rouge), les échéances proches (orange) ou indique que tout est à jour (vert). Les 2 derniers projets ajoutés réutilisent la `ProjectCard` de la liste ; « Tout voir » change d'onglet grâce à une fonction (`onSeeAll`) passée par `HomeShell`.

### Liste des projets (Wissal)
Un `StatefulWidget` qui garde le texte de recherche et le filtre choisi. `filterProjects` combine la recherche (insensible à la casse) et le filtre par état ; les projets sont affichés avec `ListView.builder` et la carte `ProjectCard`, qui montre l'état, l'échéance et la progression. Les cas vides sont gérés : « Aucun projet » et « Aucun résultat ».

### Détail du projet (Marwa)
Un `StatefulWidget` qui garde le filtre « Toutes / Restantes ». L'écran affiche le projet, sa progression (`progressOf`) et ses tâches avec `TaskTile` : la case à cocher et le menu de statut appellent `changeStatus`, un appui long supprime la tâche après confirmation. Les boutons Modifier et Supprimer ouvrent le formulaire de projet ou la boîte de confirmation ; si le projet n'existe plus, un message s'affiche au lieu d'une erreur.

### Formulaire de projet (Safae)
Cet écran sert à créer un projet ou à modifier un projet existant : si on lui passe un `Project`, les champs sont pré-remplis (modification), sinon il est vide (création). C'est un `StatefulWidget`, car il garde en mémoire les textes saisis (`TextEditingController`) et la date choisie avec `showDatePicker`. La validation utilise un `Form` avec une `GlobalKey<FormState>` : chaque champ a un `validator` qui vient de `validators.dart` (nom vide ou fait d'espaces refusé, échéance obligatoire). Les données passent par le `DevTaskProvider` : `addProject` et `updateProject` modifient la liste, et `deleteProject` supprime aussi les tâches du projet (suppression en cascade). Chaque méthode appelle `notifyListeners()` pour mettre à jour tous les écrans. Les règles sont vérifiées par des tests dans `validators_test.dart` et `provider_test.dart`.

### Formulaire de tâche (Kaoutar)
Un `StatefulWidget` qui reçoit `TaskFormArgs` (le projet, et la tâche en cas de modification). Le titre est validé par `validateTaskTitle` (vide ou fait d'espaces refusé) ; le membre (« Non affectée » possible), la priorité et le statut se choisissent avec des `DropdownButtonFormField`. `addTask` refuse une tâche dont le projet n'existe pas ; un `SnackBar` confirme l'enregistrement.

## Améliorations
- Bandeau des projets en retard et des échéances proches sur le tableau de bord.
- Icône de l'application aux couleurs de DevTask.

## Captures d'écran
Dans `screenshots/<prénom>/` : tableau de bord, liste des projets (recherche et filtre), détail du projet (avant et après le passage d'une tâche à « terminé »), formulaires avec erreur puis valides, confirmation de suppression.
