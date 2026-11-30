
import 'package:flutter/material.dart';
import '../services/database_helper.dart';

// Houni 3malna class mta3 page Login
class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

// Houni nebdew n7ottou les variables w fonctions
class _LoginScreenState extends State<LoginScreen> {

  // Controller bech na9raw l'email
  final TextEditingController _emailController =
      TextEditingController();

  // Controller bech na9raw mot de passe
  final TextEditingController _passwordController =
      TextEditingController();

  // Variable tetbadel ki nabdew chargement
  bool _isLoading = false;

  // true = password makhfi
  // false = password dhaher
  bool _obscurePassword = true;

  // true ba3d ma l'utilisateur yenzel Se connecter
  bool _submitted = false;

  // Erreur jeyya men base de données (email wala mot de passe ghalet)
  String? _loginError;

  // Email: obligatoire + format valide (temps réel)
  String? get _emailError {
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      return _submitted ? 'L\'email est obligatoire' : null;
    }
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Veuillez entrer un email valide';
    }
    return null;
  }

  // Mot de passe: obligatoire (+ erreur de connexion)
  String? get _passwordError {
    if (_passwordController.text.isEmpty) {
      return _submitted ? 'Le mot de passe est obligatoire' : null;
    }
    return _loginError;
  }

  // Fonction mta3 connexion
  Future<void> _handleLogin() async {

    // Nodh'hrou les erreurs taht les champs
    setState(() {
      _submitted = true;
      _loginError = null;
    });

    if (_emailError != null || _passwordError != null) {
      return;
    }

    // Na5dhou les valeurs mel champs
    String email = _emailController.text.trim();
    String password = _passwordController.text;

    // Nabdew chargement
    setState(() {
      _isLoading = true;
    });

    // Connexion 7a9i9iya m3a el backend (base de données)
    try {
      await DatabaseHelper.instance.login(email, password);

      // Nethabtou elli page mazelt maftou7a
      if (!mounted) return;

      _emailController.clear();
      _passwordController.clear();

      // Nemchiw direct lel page Répertoire
      Navigator.pushReplacementNamed(context, '/home');
    } on DbException catch (e) {
      if (!mounted) return;
      // Erreur taht champ mot de passe
      setState(() {
        _loginError = e.message;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Fonction bech nemchiw lel page Sign Up
  void _navigateToSignUp() {
    Navigator.pushNamed(context, '/signup');
  }

  // Houni nebdew nbniw l'interface graphique
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // Couleur de fond
      backgroundColor: Colors.grey[100],

      body: SafeArea(
        // Bech najmou na3mlou scroll
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(24.0),

            // Column t7ot les éléments fou9 ba3dhhom
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // Icône utilisateur
                Icon(
                  Icons.account_circle,
                  size: 80,
                  color: Colors.blue,
                ),

                SizedBox(height: 20),

                // Titre
                Text(
                  'Connexion',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),

                SizedBox(height: 40),

                // Champ Email
                TextField(
                  controller: _emailController,
                  onChanged: (_) => setState(() {
                    _loginError = null;
                  }),
                  decoration: InputDecoration(
                    errorText: _emailError,
                    labelText: 'Email',
                    hintText: 'entrez@votre.email',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),

                SizedBox(height: 20),

                // Champ Mot de passe
                TextField(
                  controller: _passwordController,
                  onChanged: (_) => setState(() {
                    _loginError = null;
                  }),
                  decoration: InputDecoration(
                    errorText: _passwordError,
                    labelText: 'Mot de passe',
                    hintText: 'Entrez votre mot de passe',
                    prefixIcon: Icon(Icons.lock),

                    // Bouton l'oeil bech nodh'hrou password
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),

                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),

                  // Ken true, password yeb9a makhfi
                  obscureText: _obscurePassword,
                ),

                SizedBox(height: 30),

                // Bouton Connexion
                _isLoading
                    ? CircularProgressIndicator()
                    : SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _handleLogin,
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 15),
                            child: Text(
                              'Se connecter',
                              style: TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                      ),

                SizedBox(height: 20),

                // Séparateur
                Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text('Ou'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),

                SizedBox(height: 20),

                // Bouton Créer un compte
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _navigateToSignUp,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 15),
                      child: Text(
                        'Créer un compte',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Nettoyage mta3 controllers ki nsakrou page
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}