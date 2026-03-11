import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/notes_service.dart';
import '../services/conduite_service.dart';
import '../models/user_model.dart';

class AdminScreen extends StatefulWidget {
  @override
  _AdminScreenState createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  final _authService = AuthService();
  final _notesService = NotesService();
  final _conduiteService = ConduiteService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    
    if (user == null || user.role != UserRole.ADMINISTRATEUR) {
      Future.microtask(() => Navigator.pushReplacementNamed(context, '/'));
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Administration'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(icon: Icon(Icons.people), text: 'Utilisateurs'),
            Tab(icon: Icon(Icons.book), text: 'Matières'),
            Tab(icon: Icon(Icons.bar_chart), text: 'Statistiques'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUsersTab(),
          _buildMatieresTab(),
          _buildStatsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(),
        backgroundColor: Color(0xFF1565C0),
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildUsersTab() {
    return FutureBuilder<List<User>>(
      future: _authService.getAllUsers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(child: Text('Aucun utilisateur'));
        }

        final users = snapshot.data!;
        
        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            return Card(
              margin: EdgeInsets.only(bottom: 12),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getColorForRole(user.role),
                  child: Icon(
                    _getIconForRole(user.role),
                    color: Colors.white,
                  ),
                ),
                title: Text(
                  '${user.prenom} ${user.nom}',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.email, style: GoogleFonts.outfit(fontSize: 12)),
                    if (user.classe != null)
                      Text(
                        'Classe: ${user.classe}',
                        style: GoogleFonts.outfit(fontSize: 12),
                      ),
                  ],
                ),
                trailing: Chip(
                  label: Text(
                    _getRoleLabel(user.role),
                    style: TextStyle(fontSize: 10, color: Colors.white),
                  ),
                  backgroundColor: _getColorForRole(user.role),
                ),
                onTap: () => _showUserDetails(user),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMatieresTab() {
    final matieres = _notesService.getAllMatieres();
    
    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: matieres.length,
      itemBuilder: (context, index) {
        final matiere = matieres[index];
        return Card(
          margin: EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Color(0xFF1565C0).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.book, color: Color(0xFF1565C0)),
            ),
            title: Text(
              matiere.nom,
              style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              'Coefficient: ${matiere.coefficient}',
              style: GoogleFonts.outfit(fontSize: 12),
            ),
            trailing: IconButton(
              icon: Icon(Icons.edit),
              onPressed: () => _editMatiere(matiere),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Statistiques Générales',
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1565C0),
            ),
          ),
          SizedBox(height: 16),
          
          // Cartes de statistiques
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Élèves',
                  '150',
                  Icons.people,
                  Color(0xFF4CAF50),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Professeurs',
                  '25',
                  Icons.school,
                  Color(0xFF2196F3),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Classes',
                  '12',
                  Icons.class_,
                  Color(0xFF9C27B0),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Matières',
                  '${_notesService.getAllMatieres().length}',
                  Icons.book,
                  Color(0xFFFF9800),
                ),
              ),
            ],
          ),
          
          SizedBox(height: 24),
          
          // Graphiques et analyses
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Moyenne Générale par Classe',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                _buildClasseBar('Terminale S1', 14.5),
                _buildClasseBar('Terminale S2', 13.8),
                _buildClasseBar('Terminale L', 12.9),
                _buildClasseBar('Première S', 13.2),
              ],
            ),
          ),
          
          SizedBox(height: 24),
          
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Taux de Réussite',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                _buildSuccessRate('Baccalauréat 2024', 92),
                _buildSuccessRate('Trimestre 1', 85),
                _buildSuccessRate('Trimestre 2', 88),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: color),
          SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClasseBar(String classe, double moyenne) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(classe, style: GoogleFonts.outfit(fontSize: 14)),
              Text(
                moyenne.toStringAsFixed(1),
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          LinearProgressIndicator(
            value: moyenne / 20,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(
              _getColorForMoyenne(moyenne),
            ),
            minHeight: 8,
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessRate(String label, int percentage) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.outfit(fontSize: 14)),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: percentage >= 80 ? Colors.green : Colors.orange,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$percentage%',
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorForRole(UserRole role) {
    switch (role) {
      case UserRole.ELEVE:
        return Color(0xFF4CAF50);
      case UserRole.PROFESSEUR:
        return Color(0xFF2196F3);
      case UserRole.ADMINISTRATEUR:
        return Color(0xFFF44336);
    }
  }

  IconData _getIconForRole(UserRole role) {
    switch (role) {
      case UserRole.ELEVE:
        return Icons.person;
      case UserRole.PROFESSEUR:
        return Icons.school;
      case UserRole.ADMINISTRATEUR:
        return Icons.admin_panel_settings;
    }
  }

  String _getRoleLabel(UserRole role) {
    switch (role) {
      case UserRole.ELEVE:
        return 'Élève';
      case UserRole.PROFESSEUR:
        return 'Professeur';
      case UserRole.ADMINISTRATEUR:
        return 'Admin';
    }
  }

  Color _getColorForMoyenne(double moyenne) {
    if (moyenne >= 16) return Color(0xFF4CAF50);
    if (moyenne >= 14) return Color(0xFF8BC34A);
    if (moyenne >= 12) return Color(0xFFFFC107);
    if (moyenne >= 10) return Color(0xFFFF9800);
    return Color(0xFFF44336);
  }

  void _showAddDialog() {
    final currentTab = _tabController.index;
    if (currentTab == 0) {
      _showAddUserDialog();
    } else if (currentTab == 1) {
      _showAddMatiereDialog();
    }
  }

  void _showAddUserDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ajout d\'utilisateur en cours de développement...')),
    );
  }

  void _showAddMatiereDialog() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ajout de matière en cours de développement...')),
    );
  }

  void _showUserDetails(User user) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Détails de ${user.prenom} ${user.nom}')),
    );
  }

  void _editMatiere(Matiere matiere) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Édition de ${matiere.nom}')),
    );
  }
}
