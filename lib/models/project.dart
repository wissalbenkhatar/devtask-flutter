// Socle (gelé après le tag v0-socle)

/// État d'un projet, déduit de ses tâches (voir DevTaskProvider.stateOf).
enum ProjectState { nonCommence, enCours, termine }

class Project {
  final String id;
  final String name;
  final String description;
  final DateTime dueDate;

  const Project({
    required this.id,
    required this.name,
    this.description = '',
    required this.dueDate,
  });

  Project copyWith({String? name, String? description, DateTime? dueDate}) {
    return Project(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}
