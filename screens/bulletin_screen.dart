import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/notes_service.dart';
import '../services/conduite_service.dart';
import '../models/user_model.dart';

class BulletinScreen extends StatefulWidget {
  @override
  _BulletinScreenState createState() => _BulletinScreenState();
}

class _BulletinScreenState extends State<BulletinScreen> {
  final _authService = AuthService();
  final _notesService = NotesService();
  final _conduiteService = ConduiteService();
  String _selectedTrimestre = 'Trimestre 1';

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    
    if (user == null) {
      Future.microtask(() => Navigator.pushReplacementNamed(context, '/'));
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Bulletin Scolaire'),
        actions: [
          IconButton(
            icon: Icon(Icons.picture_as_pdf),
            onPressed: () => _exportToPdf(),
            tooltip: 'Exporter en PDF',
          ),
          IconButton(
            icon: Icon(Icons.share),
            onPressed: () => _shareBulletin(),
            tooltip: 'Partager',
          ),
        ],
      ),
      body: Column(
        children: [
          // Sélecteur de trimestre
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Trimestre',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                DropdownButton<String>(
                  value: _selectedTrimestre,
                  items: ['Trimestre 1', 'Trimestre 2', 'Trimestre 3']
                      .map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedTrimestre = newValue;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(user),
                  SizedBox(height: 24),
                  _buildResultatsSection(user.id),
                  SizedBox(height: 24),
                  _buildConduiteSection(user.id),
                  SizedBox(height: 24),
                  _buildAppreciationSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(User user) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.school, color: Colors.white, size: 40),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CPET JEAN PIAGET',
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Bulletin Scolaire - $_selectedTrimestre',
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(color: Colors.white24, height: 32),
          _buildInfoRow('Élève', '${user.prenom} ${user.nom}'),
          _buildInfoRow('Matricule', user.matricule ?? 'N/A'),
          _buildInfoRow('Classe', user.classe ?? 'N/A'),
          _buildInfoRow('Année scolaire', '2024-2025'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultatsSection(String eleveId) {
    final matieres = _notesService.getAllMatieres();
    final moyenneGenerale = _notesService.getMoyenneGenerale(eleveId, _selectedTrimestre);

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Résultats Scolaires',
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1565C0),
            ),
          ),
          SizedBox(height: 16),
          
          // En-tête du tableau
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'Matière',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  'Coef.',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: Text(
                  'Moyenne',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          Divider(),
          
          // Liste des matières
          ...matieres.map((matiere) {
            final moyenne = _notesService.getMoyenneMatiere(eleveId, matiere.id);
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(
                      matiere.nom,
                      style: GoogleFonts.outfit(fontSize: 14),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      matiere.coefficient.toString(),
                      style: GoogleFonts.outfit(fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      moyenne > 0 ? moyenne.toStringAsFixed(2) : '--',
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _getColorForMoyenne(moyenne),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          
          Divider(thickness: 2),
          
          // Moyenne générale
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Moyenne Générale',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: _getColorForMoyenne(moyenneGenerale),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${moyenneGenerale.toStringAsFixed(2)} / 20',
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConduiteSection(String eleveId) {
    final niveauConduite = _conduiteService.getNiveauConduite(eleveId);
    final noteConduite = _conduiteService.getNoteConduite(eleveId);
    final heuresColle = _conduiteService.getTotalHeuresColle(eleveId);
    final absences = _conduiteService.getTotalAbsences(eleveId);
    final absencesNonJustifiees = _conduiteService.getAbsencesNonJustifiees(eleveId);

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Vie Scolaire et Conduite',
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1565C0),
            ),
          ),
          SizedBox(height: 16),
          
          _buildConduiteRow('Note de conduite', '${noteConduite.toStringAsFixed(1)} / 20'),
          _buildConduiteRow('Niveau', niveauConduite),
          _buildConduiteRow('Heures de colle', '$heuresColle h'),
          _buildConduiteRow('Absences totales', '$absences'),
          _buildConduiteRow('Absences non justifiées', '$absencesNonJustifiees'),
        ],
      ),
    );
  }

  Widget _buildConduiteRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.outfit(fontSize: 14),
          ),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppreciationSection() {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Appréciation Générale',
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1565C0),
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Élève sérieux et assidu. Les résultats sont encourageants. Continuez dans cette voie.',
            style: GoogleFonts.outfit(
              fontSize: 14,
              height: 1.5,
            ),
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Le Directeur',
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'M. Jean DUPONT',
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getColorForMoyenne(double moyenne) {
    if (moyenne >= 16) return Color(0xFF4CAF50);
    if (moyenne >= 14) return Color(0xFF8BC34A);
    if (moyenne >= 12) return Color(0xFFFFC107);
    if (moyenne >= 10) return Color(0xFFFF9800);
    return Color(0xFFF44336);
  }

  void _exportToPdf() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Export PDF en cours de développement...'),
        backgroundColor: Color(0xFF1565C0),
      ),
    );
  }

  void _shareBulletin() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Partage en cours de développement...'),
        backgroundColor: Color(0xFF1565C0),
      ),
    );
  }
}
