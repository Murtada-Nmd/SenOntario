# SenOntario

Application communautaire Flutter pour faciliter l'intégration et les échanges des Sénégalais de l'Ontario.

**Auteur :** Ndiogou Dioum  
**Projet :** Développement d’applications — Techniques des Systèmes Informatiques, Collège Boréal, automne 2026  
**Plateforme de démonstration :** Windows

## Présentation

SenOntario transpose un prototype Figma en application locale. Elle regroupe un fil d'actualité, un annuaire de démonstration, des événements et un guide du nouvel arrivant. Le projet met en pratique les formulaires, la navigation, les modèles, la persistance et la gestion d'état Flutter.

## Fonctionnalités

| Module | Fonctionnalités |
| --- | --- |
| Authentification | Inscription, connexion, validation, session locale, déconnexion |
| Publications | Création, lecture, modification et suppression de ses publications ; commentaires |
| Annuaire | Recherche, filtres par catégorie, fiches de démonstration |
| Événements | Liste, détail, participation, confirmation et annulation locales |
| Guide | OHIP, logement, études et numéro d'assurance sociale |
| Profil | Consultation et modification du nom, téléphone, ville et biographie |

## Technologies et données

- Flutter et Dart : interface et logique applicative.
- Material et widgets réutilisables : identité visuelle et formulaires.
- Provider et ChangeNotifier : état de l'authentification et notifications.
- SQLite (`sqflite`, `sqflite_common_ffi`) : comptes et profils, prise en charge Windows.
- `cryptography` : PBKDF2-HMAC-SHA256, sel aléatoire, 600 000 itérations ; stockage du hash du mot de passe.
- `shared_preferences` : identifiant de session, publications et commentaires sérialisés en JSON, participations aux événements.
- Git : historique des fonctionnalités et corrections.

## Installation et lancement sur Windows

Prérequis : Flutter SDK compatible avec `pubspec.yaml`, Git, Visual Studio avec la charge de travail de développement Desktop en C++ et environnement Windows Flutter configuré. Visual Studio Code peut servir d'éditeur.

Depuis la racine du dépôt cloné ou du projet extrait :

```powershell
flutter doctor
flutter pub get
flutter devices
flutter run -d windows
```

La configuration SQLite actuelle ne prend pas en charge le Web. Android peut être ciblé après configuration du SDK et validation sur appareil ; la démonstration confirmée est Windows.

## Architecture

```text
lib/
├── main.dart
├── controllers/
│   └── auth_controller.dart
├── models/
│   ├── user.dart
│   └── community_post.dart
├── services/
│   ├── database_service.dart
│   ├── password_service.dart
│   ├── auth_service.dart
│   ├── session_service.dart
│   └── community_store.dart
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home_screen.dart
│   └── community/
│       ├── post_editor_screen.dart
│       ├── post_details_screen.dart
│       ├── directory_screen.dart
│       ├── events_screen.dart
│       ├── guide_screen.dart
│       └── profile_screen.dart
├── utils/
└── widgets/
assets/
test/
```

Les écrans transmettent les opérations aux services. `AuthController` conserve l'utilisateur courant et notifie les widgets ; `CommunityStore` conserve les publications et notifie le fil d'actualité. `DatabaseService` centralise les opérations SQLite. `PasswordService` calcule et vérifie les hashes ; `SessionService` mémorise l'identifiant du compte.

## Vérifications

```powershell
dart format lib test
flutter analyze
flutter test
```

Dernier bilan automatisé communiqué : **45 tests réussis**, aucune anomalie d'analyse statique. Ce bilan précède la correction de l'initialisation SQLite sur Windows ; relancer ces commandes sur la version finale. La capture d'accueil Windows confirme l'affichage du compte connecté.

## Démonstration

1. Créer un compte fictif et se connecter.
2. Créer une publication, consulter son détail et ajouter un commentaire.
3. Modifier puis supprimer cette publication.
4. Rechercher un commerce dans l'annuaire et ouvrir sa fiche.
5. Ouvrir un événement et enregistrer puis annuler sa participation.
6. Consulter le guide du nouvel arrivant et modifier son profil.
7. Fermer et relancer l'application pour vérifier la session et la persistance, puis se déconnecter.

## Captures d'écran

Pour illustrer la version exécutée, créer `docs/screenshots/` et y placer des captures anonymisées. Emplacements suggérés :

<!-- Une fois les fichiers ajoutés, décommenter les lignes correspondantes.
![Accueil](docs/screenshots/accueil.png)
![Connexion](docs/screenshots/connexion.png)
![Inscription](docs/screenshots/inscription.png)
![Publication](docs/screenshots/publication.png)
![Détail](docs/screenshots/detail.png)
![Annuaire](docs/screenshots/annuaire.png)
![Événements](docs/screenshots/evenements.png)
![Guide](docs/screenshots/guide.png)
![Profil](docs/screenshots/profil.png)
-->

## Limites et améliorations possibles

- Application locale de démonstration, sans API distante ni synchronisation entre appareils.
- Commerces et événements fictifs ; les informations du guide sont générales et doivent être vérifiées auprès des organismes officiels.
- Pas de messagerie, de calendrier complet, de médias ni de réinitialisation du mot de passe.
- La session locale n'est pas un mécanisme d'authentification de production.
- Évolutions envisagées : API sécurisée, base de données distante, notifications et annuaire vérifié.

## Prototype

[Prototype Figma de SenOntario](https://www.figma.com/proto/QBdlVRnpH3u6bbr3XyPAm7/SenOntario?node-id=17-3)

Projet académique réalisé dans le cadre du cours de développement d'applications.
