# Issues à créer (une par membre)

Créer chaque Issue sur GitHub (ou avec la CLI `gh`), l'assigner à la personne, puis l'utiliser dans la PR avec `Closes #n`.

| Titre | Assignée | Branche |
|-------|----------|---------|
| Tableau de bord (écran, StatCard, compteurs, test du scénario) | Diae | `feature/diae-dashboard` |
| Liste des projets (recherche, filtre par état, ProjectCard) | Wissal | `feature/wissal-project-list` |
| Détail du projet (progression, filtre, TaskTile, changeStatus, deleteTask) | Marawa | `feature/marawa-project-detail` |
| Formulaire de projet (validations, add/update/delete en cascade) | Safae | `feature/safae-project-form` |
| Formulaire de tâche (affectation, priorité, addTask, updateTask) | Kaoutar | `feature/kaoutar-task-form` |

Corps type : « Voir la fiche individuelle de <prénom> : écran, widget, section du provider, tests `group('<Prénom>')`, captures dans `screenshots/<prénom>/`, section du README. »

```bash
gh issue create --title "Tableau de bord" --body "Voir la fiche de Diae" --assignee <pseudo-github>
```
