# Organisation de l'équipe DevTask

## Qui fait quoi

| Membre  | Écran                       | Widget (exclusif)  | Provider (sa section)                       | Branche                         | PR relue par | Relit la PR de |
|---------|-----------------------------|--------------------|---------------------------------------------|---------------------------------|--------------|----------------|
| Diae    | `dashboard_screen.dart`     | `stat_card.dart`   | `projectCount`, `taskCount`, `doneTaskCount` | `feature/diae-dashboard`        | Wissal       | Kaoutar        |
| Wissal  | `project_list_screen.dart`  | `project_card.dart`| `stateOf`, `filterProjects`                 | `feature/wissal-project-list`   | Marawa       | Diae           |
| Marawa  | `project_detail_screen.dart`| `task_tile.dart`   | `changeStatus`, `deleteTask`                | `feature/marawa-project-detail` | Safae        | Wissal         |
| Safae   | `project_form_screen.dart`  | —                  | `addProject`, `updateProject`, `deleteProject` | `feature/safae-project-form` | Kaoutar      | Marawa         |
| Kaoutar | `task_form_screen.dart`     | —                  | `addTask`, `updateTask`                     | `feature/kaoutar-task-form`     | Diae         | Safae          |

Fichiers partagés (on n'écrit que dans sa section) :
`lib/providers/devtask_provider.dart`, `lib/utils/validators.dart` (Safae, Kaoutar),
`test/provider_test.dart`, `test/validators_test.dart`.
Chaque section est entourée de `// ===== Prénom ... =====` et `// ===== fin Prénom =====`.

## Règles Git
- Branches : `feature/<prénom>-<sujet>`, toujours créées depuis `develop`.
- Commits : `type: description` (`feat:`, `fix:`, `test:`, `docs:`, `chore:`).
- Pull Request vers `develop`, liée à son Issue (`Closes #n`). Jamais de push direct sur `main` ni `develop`, jamais de `--force`.
- Avant chaque PR : `flutter analyze && flutter test`.
- Le socle (modèles, `demo_data`, `app.dart`, cœur du provider, widgets communs, `constants.dart`) est **gelé** après le tag `v0-socle` : un besoin = une Issue, l'équipe décide.
- `context.read` dans les `onPressed`, `context.watch` dans `build`.

## Routine
```bash
git checkout develop && git pull origin develop
git checkout -b feature/<prénom>-<sujet>
# à chaque séance
git pull origin develop
flutter analyze && flutter test
git add . && git commit -m "feat: ..." && git push origin feature/<prénom>-<sujet>
```
