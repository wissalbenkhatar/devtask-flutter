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

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'dueDate': dueDate.toIso8601String(),
  };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String,
    dueDate: DateTime.parse(json['dueDate'] as String),
  );

  Project copyWith({String? name, String? description, DateTime? dueDate}) {
    return Project(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}
