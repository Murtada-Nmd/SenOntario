class Validators {
  // Champ obligatoire
  static String? requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ce champ est obligatoire';
    }
    return null;
  }

  // Nom complet
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez entrer votre nom';
    }

    if (value.trim().length < 3) {
      return 'Le nom doit contenir au moins 3 caractères';
    }

    return null;
  }

  // Adresse email
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez entrer votre adresse e-mail';
    }

    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!regex.hasMatch(value.trim())) {
      return 'Adresse e-mail invalide';
    }

    return null;
  }

  // Mot de passe
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer votre mot de passe';
    }

    if (value.length < 8) {
      return 'Minimum 8 caractères';
    }

    return null;
  }

  // Confirmation du mot de passe
  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Veuillez confirmer votre mot de passe';
    }

    if (value != password) {
      return 'Les mots de passe ne correspondent pas';
    }

    return null;
  }

  // Numéro de téléphone
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez entrer votre téléphone';
    }

    final regex = RegExp(r'^\+?[0-9\s\-()]{10,20}$');

    if (!regex.hasMatch(value.trim())) {
      return 'Numéro de téléphone invalide';
    }

    return null;
  }
}
