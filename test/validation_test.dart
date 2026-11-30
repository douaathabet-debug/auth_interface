import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:auth_interface/screens/login_screen.dart';
import 'package:auth_interface/screens/signup_screen.dart';

// Meme routes que main.dart (sans la base de donnees)
Widget buildApp() {
  return MaterialApp(
    routes: {
      '/': (context) => LoginScreen(),
      '/login': (context) => LoginScreen(),
      '/signup': (context) => SignUpScreen(),
    },
    initialRoute: '/',
  );
}

Future<void> openSignUp(WidgetTester tester) async {
  await tester.pumpWidget(buildApp());
  await tester.tap(find.text('Créer un compte'));
  await tester.pumpAndSettle();
}

Future<void> fillSignUp(
  WidgetTester tester, {
  String first = 'Test',
  String last = 'User',
  String email = 'test@x.com',
  String password = '123456',
  String confirm = '123456',
}) async {
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), first);
  await tester.enterText(fields.at(1), last);
  await tester.enterText(fields.at(2), email);
  await tester.enterText(fields.at(3), password);
  await tester.enterText(fields.at(4), confirm);
}

Future<void> submitSignUp(WidgetTester tester) async {
  await tester.ensureVisible(find.text('S\'inscrire'));
  await tester.tap(find.text('S\'inscrire'));
  await tester.pumpAndSettle();
}

void main() {
  group('Inscription - validation', () {
    testWidgets('champs vides (messages sous chaque champ)', (tester) async {
      await openSignUp(tester);
      await submitSignUp(tester);
      expect(find.text('Le prénom est obligatoire'), findsOneWidget);
      expect(find.text('Le nom est obligatoire'), findsOneWidget);
      expect(find.text('L\'email est obligatoire'), findsOneWidget);
      expect(find.text('Le mot de passe est obligatoire'), findsOneWidget);
      expect(find.text('Veuillez confirmer le mot de passe'), findsOneWidget);
    });

    testWidgets('validation en temps reel (sans cliquer sur S\'inscrire)',
        (tester) async {
      await openSignUp(tester);
      await fillSignUp(
        tester,
        email: 'test',
        password: '123',
        confirm: '12',
      );
      await tester.pump();
      expect(find.text('Veuillez entrer un email valide'), findsOneWidget);
      expect(
        find.text('Le mot de passe doit contenir au moins 6 caractères'),
        findsOneWidget,
      );
      expect(
        find.text('Les mots de passe ne correspondent pas'),
        findsOneWidget,
      );
    });

    testWidgets('email invalide', (tester) async {
      await openSignUp(tester);
      await fillSignUp(tester, email: 'test');
      await submitSignUp(tester);
      expect(find.text('Veuillez entrer un email valide'), findsOneWidget);
    });

    testWidgets('mot de passe court', (tester) async {
      await openSignUp(tester);
      await fillSignUp(tester, password: '123', confirm: '123');
      await submitSignUp(tester);
      expect(
        find.text('Le mot de passe doit contenir au moins 6 caractères'),
        findsOneWidget,
      );
    });

    testWidgets('mots de passe differents', (tester) async {
      await openSignUp(tester);
      await fillSignUp(tester, confirm: '654321');
      await submitSignUp(tester);
      expect(
        find.text('Les mots de passe ne correspondent pas'),
        findsOneWidget,
      );
    });
  });

  group('Connexion - validation', () {
    testWidgets('champs vides (messages sous chaque champ)', (tester) async {
      await tester.pumpWidget(buildApp());
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();
      expect(find.text('L\'email est obligatoire'), findsOneWidget);
      expect(find.text('Le mot de passe est obligatoire'), findsOneWidget);
    });

    testWidgets('email invalide', (tester) async {
      await tester.pumpWidget(buildApp());
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'test');
      await tester.enterText(fields.at(1), '123456');
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();
      expect(find.text('Veuillez entrer un email valide'), findsOneWidget);
    });
  });

  group('Navigation', () {
    testWidgets('Login -> Sign Up -> Login', (tester) async {
      await openSignUp(tester);
      expect(find.text('Inscription'), findsOneWidget);

      await tester.ensureVisible(find.text('Déjà un compte ? Se connecter'));
      await tester.tap(find.text('Déjà un compte ? Se connecter'));
      await tester.pumpAndSettle();
      expect(find.text('Connexion'), findsOneWidget);
    });

    testWidgets('retour arriere depuis Sign Up', (tester) async {
      await openSignUp(tester);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Connexion'), findsOneWidget);
    });
  });
}
