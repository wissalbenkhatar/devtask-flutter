# Phase 0 — le socle (toute l'équipe, ensemble)

Le socle est déjà écrit dans la branche `feature/socle`. Il reste à le relire à 5, puis à le geler.

## Checklist
- [ ] Tout le monde : `flutter doctor` sans erreur ; émulateur ou téléphone Android qui démarre
- [ ] Tout le monde : dépôt cloné, accès vérifié (Wissal ajoute les collaboratrices : Settings > Collaborators)
- [ ] Wissal : protéger `main` et `develop` (Settings > Branches : PR obligatoire, pas de force push)
- [ ] Wissal : créer les 5 Issues (voir `docs/ISSUES.md`)
- [ ] Ouvrir la PR `feature/socle` → `develop` ; relecture par les 5
- [ ] `flutter pub get && flutter analyze && flutter test` : tout est propre
- [ ] Fusion dans `develop`, puis tag : `git tag v0-socle && git push origin v0-socle`
- [ ] Tout le monde : `git checkout develop && git pull origin develop`, puis crée sa branche (voir sa fiche)

## Ce que contient le socle
- `models/` : Project, Task, Member, enums (TaskStatus, TaskPriority, ProjectState), TaskFormArgs
- `data/demo_data.dart` : 4 membres, 3 projets (dont un sans tâche), 7 tâches
- `providers/devtask_provider.dart` : listes, `projectById`, `memberById`, `tasksOf`, `progressOf`, `newId` + signatures de toutes les méthodes (en `UnimplementedError` jusqu'à ce que chacune les implémente)
- `app.dart` / `main.dart` : thème, barre du bas à 2 onglets, routes nommées et leurs arguments
- `widgets/` communs : ProgressBar, StatusChip, PriorityBadge, EmptyState, `showConfirmDialog`
- `utils/` : constants (routes, libellés, couleurs), validators (signatures)
- 5 écrans squelettes + tests de base du cœur

## À savoir
Tant qu'une méthode n'est pas implémentée par sa propriétaire, l'appeler lève `UnimplementedError('TODO Prénom')` : c'est voulu, pour ne pas échouer silencieusement.
