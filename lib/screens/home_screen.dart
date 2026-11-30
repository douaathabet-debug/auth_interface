import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/database_helper.dart';

// Houni 3malna class mta3 page Répertoire
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

// Houni n7ottou les variables w fonctions mta3 page
class _HomeScreenState extends State<HomeScreen> {

  // Liste mta3 les contacts (tjih mel base de données)
  List<Map<String, dynamic>> contacts = [];

  // true = chargement en cours
  bool _isLoading = true;

  // Controller mta3 recherche
  final TextEditingController _searchController =
      TextEditingController();

  // Variable mta3 recherche
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  // Fonction bech njibou les contacts mel backend
  Future<void> _loadContacts() async {
    try {
      final data = await DatabaseHelper.instance.getContacts();
      if (!mounted) return;
      setState(() {
        contacts = data;
        _isLoading = false;
      });
    } on DbException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      _showMessage(e.message);

      // Session expirée => nraj3ou lel login
      if (DatabaseHelper.instance.currentUser == null) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  // Fonction bech nodh'hrou message SnackBar
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Fonction ajout wala modification contact
  void _showContactDialog({Map<String, dynamic>? contact}) {
    final bool isEditing = contact != null;

    final TextEditingController nameController =
        TextEditingController(text: isEditing ? contact['name'] : '');

    final TextEditingController phoneController =
        TextEditingController(text: isEditing ? contact['phone'] : '');

    final TextEditingController emailController =
        TextEditingController(text: isEditing ? contact['email'] : '');

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isEditing ? 'Modifier contact' : 'Ajouter contact',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Nom complet',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 15),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,

                  // Masque de saisie: chiffres seulement, 8 au maximum
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(8),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Téléphone',
                    prefixIcon: Icon(Icons.phone),
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 15),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                String name = nameController.text.trim();
                String phone = phoneController.text.trim();
                String email = emailController.text.trim();

                // Nethabtou ken les champs m3amrin
                if (name.isEmpty || phone.isEmpty || email.isEmpty) {
                  _showMessage('Veuillez remplir tous les champs');
                  return;
                }

                try {
                  // Nsajlou fel base de données
                  if (isEditing) {
                    await DatabaseHelper.instance.updateContact(
                      contact['id'],
                      name,
                      phone,
                      email,
                    );
                  } else {
                    await DatabaseHelper.instance.addContact(
                      name,
                      phone,
                      email,
                    );
                  }

                  // Nsakrou formulaire
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }

                  // Nrajjou njibou la liste ajdida
                  await _loadContacts();
                } on DbException catch (e) {
                  _showMessage(e.message);
                }
              },
              child: Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }

  // Fonction suppression contact
  void _deleteContact(Map<String, dynamic> contact) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Supprimer contact ?'),
          content: Text(
            'Voulez-vous vraiment supprimer ${contact['name']} ?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();

                try {
                  await DatabaseHelper.instance.deleteContact(contact['id']);
                  await _loadContacts();
                } on DbException catch (e) {
                  _showMessage(e.message);
                }
              },
              child: Text(
                'Supprimer',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  // Fonction déconnexion
  Future<void> _logout() async {
    await DatabaseHelper.instance.logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  // Fonction recherche contacts
  List<Map<String, dynamic>> get filteredContacts {
    String query = searchQuery.toLowerCase();

    return contacts.where((contact) {
      return contact['name'].toString().toLowerCase().contains(query) ||
          contact['phone'].toString().contains(query) ||
          contact['email'].toString().toLowerCase().contains(query);
    }).toList();
  }

  // Interface graphique
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      // Barre supérieure
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Mon Répertoire',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          // Bouton déconnexion
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Déconnexion',
          ),
        ],
      ),

      // Contenu principal
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un contact...',
                prefixIcon: Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      searchQuery = '';
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),

          // Nombre de contacts
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  'Mes contacts (${filteredContacts.length})',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 10),

          // Liste des contacts
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : filteredContacts.isEmpty
                    ? Center(
                        child: Text('Aucun contact trouvé'),
                      )
                    : ListView.builder(
                        itemCount: filteredContacts.length,
                        itemBuilder: (context, index) {
                          final contact = filteredContacts[index];
                          final String name = contact['name'];

                          return Card(
                            margin: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            elevation: 2,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.blue,
                                child: Text(
                                  name[0].toUpperCase(),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                '${contact['phone']}\n${contact['email']}',
                              ),
                              isThreeLine: true,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Bouton modification
                                  IconButton(
                                    icon: Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                    ),
                                    onPressed: () {
                                      _showContactDialog(contact: contact);
                                    },
                                  ),

                                  // Bouton suppression
                                  IconButton(
                                    icon: Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      _deleteContact(contact);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),

      // Bouton ajouter contact
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showContactDialog();
        },
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: Icon(Icons.add),
      ),
    );
  }

  // Nettoyage controller recherche
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
