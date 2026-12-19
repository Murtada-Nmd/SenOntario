# SenOntario — Web, Windows, Android et Vercel

## Lancement sur Android

Avec Android Studio, le SDK Android et un émulateur actif (ou un téléphone avec le débogage USB) :

```powershell
flutter pub get
flutter emulators
flutter emulators --launch Pixel_10a
flutter devices
```

Utiliser ensuite l'identifiant retourné par `flutter devices` :

```powershell
flutter run -d <identifiant-android>
```

## Lancement Web (Chrome)

```powershell
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter run -d chrome --web-port=8080
```

Le programme sélectionne automatiquement le moteur SQLite au démarrage. La commande de préparation génère `web/sqlite3.wasm` et `web/sqflite_sw.js` ; ces fichiers doivent être régénérés après un changement de version de la dépendance. Garder la même origine (par exemple le port 8080) pour retrouver les données locales.

Pour compiler la version distribuable :

```powershell
flutter build web --release --base-href /
```

Ne pas ouvrir directement `build/web/index.html` depuis le système de fichiers ; utiliser un serveur HTTP local ou HTTPS en hébergement.

## Déploiement sur Vercel

1. Connecter Vercel à GitHub et autoriser explicitement l'accès au dépôt `Murtada-Nmd/SenOntario`.
2. Importer le dépôt. Choisir le preset **Other** et la racine `./`.
3. Le fichier `vercel.json` configure automatiquement la commande `bash scripts/build_vercel.sh`, le dossier de sortie `build/web` et la désactivation de l'installation automatique npm.
4. Le script installe Flutter stable, résout les dépendances, génère les deux fichiers SQLite Web et compile l'application. La variable facultative `FLUTTER_REF` permet de sélectionner un tag Flutter compatible avec le SDK Dart indiqué dans `pubspec.yaml` (par défaut : `stable`). Le script s'arrête si les fichiers SQLite sont manquants.
5. Déployer d'abord une Preview de la branche de développement. Vérifier l'inscription, la connexion, le profil et la persistance après rechargement avant de fusionner vers `main`.

Après la première résolution de la nouvelle dépendance, ajouter et committer le fichier `pubspec.lock` régénéré pour figer les versions :

```powershell
flutter pub get
git add pubspec.lock
git commit -m "Lock Web SQLite dependencies"
git push
```

Vercel héberge uniquement les fichiers statiques Flutter. SQLite s'exécute dans le navigateur ; les comptes sont séparés par navigateur, profil et origine (y compris entre Preview et Production). Il n'y a pas de base partagée entre les installations Windows, Android et Web, ni de service d'authentification distant. Utiliser uniquement des données fictives pour la démonstration.

Documentation : [SQLite Web](https://pub.dev/packages/sqflite_common_ffi_web) · [Vercel](https://vercel.com/docs/project-configuration/vercel-json).

## Windows

```powershell
flutter pub get
flutter run -d windows
```

## Vérifications avant la fusion

```powershell
flutter pub get
dart format lib test
flutter analyze
flutter test
dart run sqflite_common_ffi_web:setup
flutter build web --release --base-href /
flutter run -d chrome --web-port=8080
```

- Vérifier l'inscription avec des données fictives, la connexion, la déconnexion et la validation du mot de passe.
- Modifier le profil, créer une publication, actualiser la page et contrôler la persistance de ces données et de la session.
- Vérifier les réponses HTTP pour `sqlite3.wasm` et `sqflite_sw.js` (pas d'erreur 404).
- Répéter l'inscription, la connexion et la lecture du profil sous Windows et Android.
- Valider le déploiement Preview Vercel avant de fusionner.

La version Web utilise la même classe `DatabaseService` et le même schéma SQLite que les versions natives. Le dernier bilan de tests du projet précédait ce portage ; relancer les tests. La nouvelle résolution de dépendances doit être enregistrée dans `pubspec.lock` avant la fusion définitive.
