import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    
    if (user == null) {
      Future.microtask(() => Navigator.pushReplacementNamed(context, '/'));
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        body: Container(
          height: MediaQuery.of(context).size.height,
          child: Stack(
            alignment: AlignmentDirectional(0, -1),
            children: [
              // Image de fond
              Image.network(
                'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?w=800',
                width: double.infinity,
                height: 500,
                fit: BoxFit.cover,
              ),
              
              // Overlay sombre
              Container(
                width: double.infinity,
                height: 500,
                decoration: BoxDecoration(
                  color: Color(0x8D1565C0),
                ),
              ),
              
              // Contenu
              Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // AppBar personnalisée
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(0, 40, 0, 0),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(16, 0, 0, 0),
                          child: Icon(
                            Icons.school,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(0, 0, 12, 0),
                          child: PopupMenuButton<String>(
                            icon: Icon(
                              Icons.person_outline,
                              color: Colors.white,
                              size: 28,
                            ),
                            onSelected: (value) {
                              if (value == 'logout') {
                                _logout();
                              }
                            },
                            itemBuilder: (BuildContext context) {
                              return [
                                PopupMenuItem(
                                  value: 'profile',
                                  child: Row(
                                    children: [
                                      Icon(Icons.person),
                                      SizedBox(width: 8),
                                      Text('Profil'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'logout',
                                  child: Row(
                                    children: [
                                      Icon(Icons.logout),
                                      SizedBox(width: 8),
                                      Text('Déconnexion'),
                                    ],
                                  ),
                                ),
                              ];
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Titre et informations utilisateur
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(16, 24, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CPET JEAN PIAGET',
                          style: GoogleFonts.outfit(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Bienvenue, ${user.prenom} ${user.nom}',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            color: Colors.white70,
                          ),
                        ),
                        SizedBox(height: 4),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _getRoleLabel(user.role),
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (user.classe != null)
                          Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              'Classe: ${user.classe}',
                              style: GoogleFonts.outfit(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              
              // Menu principal
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(0, 320, 0, 0),
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Color(0xFFE0E3E7),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        
                        SizedBox(height: 24),
                        
                        Text(
                          'Menu Principal',
                          style: GoogleFonts.outfit(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1565C0),
                          ),
                        ),
                        
                        SizedBox(height: 16),
                        
                        // Grille de menus
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          children: _buildMenuItems(user.role),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRoleLabel(UserRole role) {
    switch (role) {
      case UserRole.ELEVE:
        return 'Élève';
      case UserRole.PROFESSEUR:
        return 'Professeur';
      case UserRole.ADMINISTRATEUR:
        return 'Administrateur';
    }
  }

  List<Widget> _buildMenuItems(UserRole role) {
    List<MenuItem> items = [];

    // Menus communs
    items.addAll([
      MenuItem(
        title: 'Cahier de Notes',
        icon: Icons.book,
        color: Color(0xFF4CAF50),
        route: '/notes',
      ),
      MenuItem(
        title: 'Conduite',
        icon: Icons.person_pin,
        color: Color(0xFFFF9800),
        route: '/conduite',
      ),
      MenuItem(
        title: 'Bulletins',
        icon: Icons.description,
        color: Color(0xFF2196F3),
        route: '/bulletin',
      ),
      MenuItem(
        title: 'Emploi du Temps',
        icon: Icons.calendar_today,
        color: Color(0xFF9C27B0),
        route: '/emploi-temps',
      ),
    ]);

    // Menu spécifique administrateur
    if (role == UserRole.ADMINISTRATEUR) {
      items.add(
        MenuItem(
          title: 'Administration',
          icon: Icons.settings,
          color: Color(0xFFF44336),
          route: '/admin',
        ),
      );
    }

    return items.map((item) => _buildMenuItem(item)).toList();
  }

  Widget _buildMenuItem(MenuItem item) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, item.route),
      child: Container(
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: item.color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                item.icon,
                size: 40,
                color: item.color,
              ),
            ),
            SizedBox(height: 12),
            Text(
              item.title,
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout() async {
    await _authService.logout();
    Navigator.pushReplacementNamed(context, '/');
  }
}

class MenuItem {
  final String title;
  final IconData icon;
  final Color color;
  final String route;

  MenuItem({
    required this.title,
    required this.icon,
    required this.color,
    required this.route,
  });
}
