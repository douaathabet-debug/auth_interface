
import 'package:flutter/material.dart';
import '../services/database_helper.dart';

// Houni 3malna class mta3 page Sign Up
class SignUpScreen extends StatefulWidget {

  @override
  _SignUpScreenState createState() => _SignUpScreenState();
}

// Houni nebdew n7ottou les variables w fonctions
class _SignUpScreenState extends State<SignUpScreen> {

  // Controllers mta3 les champs
  final TextEditingController _firstNameController =
      TextEditingController();

  final TextEditingController _lastNameController =
      TextEditingController();

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  final TextEditingController _confirmPasswordController =
      TextEditingController();

  // Variable bech na3rfou ken fama chargement
  bool _isLoading = false;

  // Variables bech nkhafiw wala nodh'hrou les mots de passe
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;


  // true ba3d ma l'utilisateur yenzel S'inscrire (bech yodhhrou kol les erreurs)
  bool _submitted = false;

  // Erreur jeyya men base de données (mathalan email déjà utilisé)
  String? _emailServerError;

  // ---------- Validation (messages taht kol champ) ----------

  // Prénom: obligatoire
  String? get _firstNameError {
    if (_submitted && _firstNameController.text.trim().isEmpty) {
      return 'Le prénom est obligatoire';
    }
    return null;
  }

  // Nom: obligatoire
  String? get _lastNameError {
    if (_submitted && _lastNameController.text.trim().isEmpty) {
      return 'Le nom est obligatoire';
    }
    return null;
  }

  // Email: obligatoire + format valide (validation en temps réel)
  String? get _emailError {
    final email = _emailController.text.trim();

    if (_emailServerError != null) return _emailServerError;
    if (email.isEmpty) {
      return _submitted ? 'L\'email est obligatoire' : null;
    }
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Veuillez entrer un email valide';
    }
    return null;
  }

  // Mot de passe: obligatoire + 6 caractères au minimum (temps réel)
  String? get _passwordError {
    final password = _passwordController.text;

    if (password.isEmpty) {
      return _submitted ? 'Le mot de passe est obligatoire' : null;
    }
    if (password.length < 6) {
      return 'Le mot de passe doit contenir au moins 6 caractères';
    }
    return null;
  }

  // Confirmation: kif kif m3a mot de passe (temps réel)
  String? get _confirmPasswordError {
    final confirm = _confirmPasswordController.text;

    if (confirm.isEmpty) {
      return _submitted ? 'Veuillez confirmer le mot de passe' : null;
    }
    if (confirm != _passwordController.text) {
      return 'Les mots de passe ne correspondent pas';
    }
    return null;
  }

  // Fonction elli tetnaffeth ki l'utilisateur yenzel S'inscrire
  Future<void> _handleSignUp() async {

    // Nodh'hrou les erreurs taht les champs
    setState(() {
      _submitted = true;
    });

    // Nethabtou ken fama erreur fi ayy champ
    if (_firstNameError != null ||
        _lastNameError != null ||
        _emailError != null ||
        _passwordError != null ||
        _confirmPasswordError != null) {
      return;
    }

    // Na5dhou les valeurs mel champs
    String firstName = _firstNameController.text.trim();
    String lastName = _lastNameController.text.trim();
    String email = _emailController.text.trim();
    String password = _passwordController.text;

    // Ken les conditions s7a7, nabdew chargement
    setState(() {
      _isLoading = true;
    });

    // Inscription 7a9i9iya fel base de données (via backend)
    try {
      await DatabaseHelper.instance.signUp(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      );

      if (!mounted) return;

      // Nodh'hrou message de succès
      _showSuccessDialog();
    } on DbException catch (e) {
      if (!mounted) return;
      // Erreur (email déjà utilisé...) taht champ Email
      setState(() {
        _emailServerError = e.message;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }


  // Fonction bech nodh'hrou message de succès
  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Inscription réussie !'),

          // Naffichiw esm utilisateur fel message
          content: Text(
            'Bienvenue ${_firstNameController.text} ! Votre compte a été créé avec succès.'
          ),

          actions: [
            TextButton(
              onPressed: () {
                // Nsakrou fenêtre
                Navigator.of(context).pop();

                // Nرجعو lel page Login
                _navigateToLogin();
              },
              child: Text('Se connecter'),
            ),
          ],
        );
      },
    );
  }


  // Fonction bech narj3ou lel page Login
  void _navigateToLogin() {
    Navigator.pushReplacementNamed(context, '/login');
  }


  // Houni nebdew nbniw l'interface graphique
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // Couleur de fond mta3 page
      backgroundColor: Colors.grey[100],

      // AppBar hiya barre elli fou9 fel page
      appBar: AppBar(
        title: Text('Créer un compte'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,

        // Nna7iw dhil mta3 AppBar
        elevation: 0,
      ),

      body: SafeArea(
        // Bech najmou na3mlou scroll
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(24.0),

            // Column t7ot les éléments fou9 ba3dhhom
            child: Column(
              children: [

                SizedBox(height: 20),

                // Icône mta3 inscription
                Icon(
                  Icons.person_add,
                  size: 60,
                  color: Colors.blue,
                ),

                SizedBox(height: 20),

                // Titre mta3 page
                Text(
                  'Inscription',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),

                SizedBox(height: 30),

                // Champ Prénom
                TextField(
                  controller: _firstNameController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    errorText: _firstNameError,
                    labelText: 'Prénom',
                    hintText: 'Votre prénom',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),

                SizedBox(height: 15),

                // Champ Nom
                TextField(
                  controller: _lastNameController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    errorText: _lastNameError,
                    labelText: 'Nom',
                    hintText: 'Votre nom',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),

                SizedBox(height: 15),

                // Champ Email
                TextField(
                  controller: _emailController,
                  onChanged: (_) => setState(() {
                    _emailServerError = null;
                  }),
                  decoration: InputDecoration(
                    errorText: _emailError,
                    labelText: 'Email',
                    hintText: 'votre@email.com',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),

                  // Clavier spécial lel email
                  keyboardType: TextInputType.emailAddress,
                ),

                SizedBox(height: 15),

                // Champ Mot de passe
                TextField(
                  controller: _passwordController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    errorText: _passwordError,
                    labelText: 'Mot de passe',
                    hintText: 'Au moins 6 caractères',
                    prefixIcon: Icon(Icons.lock),

                    // Bouton l'oeil bech nodh'hrou wala nkhafiw password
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

                SizedBox(height: 15),

                // Champ Confirmation mot de passe
                TextField(
                  controller: _confirmPasswordController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    errorText: _confirmPasswordError,
                    labelText: 'Confirmer le mot de passe',
                    hintText: 'Retapez votre mot de passe',
                    prefixIcon: Icon(Icons.lock_outline),

                    // Bouton l'oeil mta3 confirmation password
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirmPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureConfirmPassword =
                              !_obscureConfirmPassword;
                        });
                      },
                    ),

                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),

                  // Ken true, confirmation password yeb9a makhfi
                  obscureText: _obscureConfirmPassword,
                ),

                SizedBox(height: 30),

                // Bouton d'inscription
                // Ken fama chargement, nodh'hrou cercle
                _isLoading
                    ? CircularProgressIndicator()
                    : SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _handleSignUp,
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 15),
                            child: Text(
                              'S\'inscrire',
                              style: TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                      ),

                SizedBox(height: 20),

                // Lien bech narj3ou lel connexion
                TextButton(
                  onPressed: _navigateToLogin,
                  child: Text(
                    'Déjà un compte ? Se connecter',
                    style: TextStyle(
                      color: Colors.blue,
                      fontSize: 16,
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


  // Nettoyage mta3 les controllers ki nsakrou page
  @override
  void dispose() {

    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    // Nkammlou nettoyage mta3 class parent
    super.dispose();
  }
}
