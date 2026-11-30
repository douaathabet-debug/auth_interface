# Mon Répertoire (Flutter + SQLite)

Application mobile de gestion de contacts :
inscription / connexion, puis ajout, modification, suppression et recherche de contacts.
Tout est stocké dans une base **SQLite** locale (pas de serveur) : chaque utilisateur voit seulement ses contacts.

## Structure

- `lib/screens/` : écrans `login`, `signup`, `home` (répertoire)
- `lib/services/database_helper.dart` : base SQLite (tables `users` et `contacts`)
- `web/sqflite_sw.js` et `web/sqlite3.wasm` : fichiers nécessaires à SQLite sur Chrome

## Lancer

```powershell
flutter pub get
flutter run -d chrome
```

Sur Android (émulateur ou téléphone) : `flutter run` — SQLite est natif, aucun réglage.

## Si les fichiers web sont perdus (SQLite sur Chrome)

```powershell
dart run sqflite_common_ffi_web:setup
```
