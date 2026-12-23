// Socle : signatures. Chaque personne remplit UNIQUEMENT sa section.
// Convention : retourne null si la valeur est valide, sinon le message d'erreur.

// ===== Safae : formulaire de projet =====
String? validateProjectName(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Veuillez renseigner le nom du projet.';
  }
  return null;
}

String? validateDueDate(DateTime? value) {
  if (value == null) {
    return 'L\'échéance est obligatoire';
  }
  return null;
}
// ===== fin Safae =====

// ===== Kaoutar : formulaire de tâche =====
String? validateTaskTitle(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Veuillez saisir un titre.';
  }

  return null;
}
// ===== fin Kaoutar =====
