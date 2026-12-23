// Propriétaire : Safae

import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // formater la date (jj / mm / aaaa)
import 'package:provider/provider.dart'; // accéder au DevTaskProvider

import '../models/project.dart';
import '../providers/devtask_provider.dart';
import '../utils/validators.dart';

class ProjectFormScreen extends StatefulWidget {
  const ProjectFormScreen({super.key, this.project});

  /// null = création, sinon modification (on prè-remplit les champs).
  final Project? project;

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  // Clé du formulaire : sert à appeler validate() sur tous les champs d'un coup.
  final _formKey = GlobalKey<FormState>();

  // Les contrôleurs lisent ce que l'utilisateur tape dans les champs texte.
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  // Date choisie avec le calendrier (null tant qu'aucune n'est choisie).
  DateTime? _dueDate;

  // Vrai si on modifie un projet existant, faux si on en crée un.
  bool get _isEditing => widget.project != null;

  @override
  void initState() {
    super.initState();
    // En modification, les champs démarrent avec les valeurs du projet.
    _nameController = TextEditingController(text: widget.project?.name);
    _descriptionController = TextEditingController(
      text: widget.project?.description,
    );
    _dueDate = widget.project?.dueDate;
  }

  @override
  void dispose() {
    // Libère la mémoire des contrôleurs quand l'écran est fermé.
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Ouvre le calendrier et mémorise la date choisie.
  Future<void> _pickDate(FormFieldState<DateTime> field) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final current = _dueDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? today,
      // Si l'échéance existante est déjà passée, elle doit rester choisissable,
      // sinon showDatePicker plante.
      firstDate: current != null && current.isBefore(today) ? current : today,
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return; // annulé, ou écran déjà fermé
    setState(
      () => _dueDate = picked,
    ); // redessine l'écran avec la nouvelle date
    field.didChange(picked); // dit au formulaire que la valeur a changé
  }

  // Bouton « Enregistrer » : valide, puis crée ou modifie le projet.
  void _save() {
    // Si un validateur renvoie un message, on s'arrête : les erreurs s'affichent.
    if (!_formKey.currentState!.validate()) return;

    // read (et non watch) : on lit le provider une seule fois, dans une action.
    final provider = context.read<DevTaskProvider>();
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();

    if (_isEditing) {
      provider.updateProject(
        widget.project!.copyWith(
          name: name,
          description: description,
          dueDate: _dueDate,
        ),
      );
    } else {
      provider.addProject(
        Project(
          id: provider.newId(), // identifiant unique fourni par le provider
          name: name,
          description: description,
          dueDate: _dueDate!, // non null : validateDueDate l'a vérifié
        ),
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_isEditing ? 'Projet modifié' : 'Projet créé')),
    );
    Navigator.pop(context); // retour à l'écran précédent
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier le projet' : 'Nouveau projet'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom du projet',
                  border: OutlineInputBorder(),
                ),
                validator: validateProjectName, // ton validateur
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (facultative)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              // FormField sert à valider un champ qui n'est pas un texte (la date).
              FormField<DateTime>(
                initialValue: _dueDate,
                validator: validateDueDate, // ton validateur
                builder: (field) => InkWell(
                  onTap: () => _pickDate(field),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Échéance',
                      border: const OutlineInputBorder(),
                      suffixIcon: const Icon(Icons.calendar_today),
                      errorText: field.errorText, // erreur éventuelle
                    ),
                    child: Text(
                      _dueDate == null
                          ? 'Choisir une date'
                          : DateFormat('dd / MM / yyyy').format(_dueDate!),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _save, child: const Text('Enregistrer')),
            ],
          ),
        ),
      ),
    );
  }
}
