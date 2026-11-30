import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';

// Houni tebda l'application
Future<void> main() async {
  // N7adhrou Flutter 9bal ma nesta3mlou database
  WidgetsFlutterBinding.ensureInitialized();

  // Ken application tekhdem 3al Chrome (SQLite bidoun web worker)
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWebNoWebWorker;
  }

  // Nchaghlou application
  runApp(MyApp());
}

// Class principale mta3 application
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mon Répertoire',

      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),

      // Routes mta3 les pages
      routes: {
        '/': (context) => LoginScreen(),
        '/login': (context) => LoginScreen(),
        '/signup': (context) => SignUpScreen(),
        '/home': (context) => HomeScreen(),
      },

      initialRoute: '/',
    );
  }
}
