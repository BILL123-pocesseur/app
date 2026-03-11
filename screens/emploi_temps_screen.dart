import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';

class EmploiTempsScreen extends StatefulWidget {
  @override
  _EmploiTempsScreenState createState() => _EmploiTempsScreenState();
}

class _EmploiTempsScreenState extends State<EmploiTempsScreen> {
  final _authService = AuthService();
  
  final List<String> jours = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi'];
  final List<Map<String, String>> horaires = [
    {'debut': '08:00', 'fin': '09:00'},
    {'debut': '09:00', 'fin': '10:00'},
    {'debut': '10:15', 'fin': '11:15'},
    {'debut': '11:15', 'fin': '12:15'},
    {'debut': '14:00', 'fin': '15:00'},
    {'debut': '15:00', 'fin': '16:00'},
    {'debut': '16:15', 'fin': '17:15'},
  ];

  // Emploi du temps exemple
  final Map<String, Map<int, Map<String, String>>> emploiDuTemps = {
    'Lundi': {
      0: {'matiere': 'Mathématiques', 'salle': 'A101', 'prof': 'M. Dupont'},
      1: {'matiere': 'Mathématiques', 'salle': 'A101', 'prof': 'M. Dupont'},
      2: {'matiere': 'Physique', 'salle': 'B205', 'prof': 'Mme Martin'},
      3: {'matiere': 'Français', 'salle': 'C302', 'prof': 'Mme Dubois'},
      4: {'matiere': 'Anglais', 'salle': 'D104', 'prof': 'M. Smith'},
      5: {'matiere': 'Histoire-Géo', 'salle': 'E201', 'prof': 'M. Bernard'},
    },
    'Mardi': {
      0: {'matiere': 'Philosophie', 'salle': 'C301', 'prof': 'M. Rousseau'},
      1: {'matiere': 'SVT', 'salle': 'B103', 'prof': 'Mme Laurent'},
      2: {'matiere': 'SVT', 'salle': 'B103', 'prof': 'Mme Laurent'},
      3: {'matiere': 'EPS', 'salle': 'Gymnase', 'prof': 'M. Leblanc'},
      4: {'matiere': 'Mathématiques', 'salle': 'A101', 'prof': 'M. Dupont'},
      5: {'matiere': 'Physique', 'salle': 'B205', 'prof': 'Mme Martin'},
    },
    'Mercredi': {
      0: {'matiere': 'Anglais', 'salle': 'D104', 'prof': 'M. Smith'},
      1: {'matiere': 'Français', 'salle': 'C302', 'prof': 'Mme Dubois'},
      2: {'matiere': 'Français', 'salle': 'C302', 'prof': 'Mme Dubois'},
    },
    'Jeudi': {
      0: {'matiere': 'Mathématiques', 'salle': 'A101', 'prof': 'M. Dupont'},
      1: {'matiere': 'Histoire-Géo', 'salle': 'E201', 'prof': 'M. Bernard'},
      2: {'matiere': 'Histoire-Géo', 'salle': 'E201', 'prof': 'M. Bernard'},
      3: {'matiere': 'Physique', 'salle': 'B205', 'prof': 'Mme Martin'},
      4: {'matiere': 'Anglais', 'salle': 'D104', 'prof': 'M. Smith'},
      5: {'matiere': 'SVT', 'salle': 'B103', 'prof': 'Mme Laurent'},
    },
    'Vendredi': {
      0: {'matiere': 'Philosophie', 'salle': 'C301', 'prof': 'M. Rousseau'},
      1: {'matiere': 'Philosophie', 'salle': 'C301', 'prof': 'M. Rousseau'},
      2: {'matiere': 'Mathématiques', 'salle': 'A101', 'prof': 'M. Dupont'},
      3: {'matiere': 'EPS', 'salle': 'Gymnase', 'prof': 'M. Leblanc'},
      4: {'matiere': 'Français', 'salle': 'C302', 'prof': 'Mme Dubois'},
      5: {'matiere': 'Anglais', 'salle': 'D104', 'prof': 'M. Smith'},
    },
    'Samedi': {
      0: {'matiere': 'SVT', 'salle': 'B103', 'prof': 'Mme Laurent'},
      1: {'matiere': 'Physique', 'salle': 'B205', 'prof': 'Mme Martin'},
      2: {'matiere': 'Histoire-Géo', 'salle': 'E201', 'prof': 'M. Bernard'},
    },
  };

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    
    if (user == null) {
      Future.microtask(() => Navigator.pushReplacementNamed(context, '/'));
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Emploi du Temps'),
        actions: [
          IconButton(
            icon: Icon(Icons.picture_as_pdf),
            onPressed: () => _exportToPdf(),
            tooltip: 'Exporter en PDF',
          ),
        ],
      ),
      body: Column(
        children: [
          // En-tête
          Container(
            padding: EdgeInsets.all(16),
            color: Color(0xFF1565C0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Classe: ${user.classe ?? 'N/A'}',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Année: 2024-2025',
                          style: GoogleFonts.outfit(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    Icon(Icons.calendar_today, color: Colors.white, size: 32),
                  ],
                ),
              ],
            ),
          ),
          
          // Légende
          Container(
            padding: EdgeInsets.all(12),
            color: Colors.grey[100],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLegendItem(Color(0xFF4CAF50), 'Cours'),
                _buildLegendItem(Color(0xFFE0E0E0), 'Pause'),
                _buildLegendItem(Color(0xFFFFC107), 'EPS'),
              ],
            ),
          ),
          
          // Grille d'emploi du temps
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                child: DataTable(
                  columnSpacing: 8,
                  headingRowColor: MaterialStateProperty.all(Color(0xFFF5F5F5)),
                  border: TableBorder.all(color: Colors.grey[300]!),
                  columns: [
                    DataColumn(
                      label: Container(
                        width: 80,
                        child: Text(
                          'Horaires',
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    ...jours.map((jour) => DataColumn(
                      label: Container(
                        width: 120,
                        child: Text(
                          jour,
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    )).toList(),
                  ],
                  rows: horaires.asMap().entries.map((entry) {
                    int index = entry.key;
                    Map<String, String> horaire = entry.value;
                    
                    return DataRow(
                      cells: [
                        DataCell(
                          Container(
                            width: 80,
                            child: Text(
                              '${horaire['debut']}\n${horaire['fin']}',
                              style: GoogleFonts.outfit(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        ...jours.map((jour) {
                          final cours = emploiDuTemps[jour]?[index];
                          return DataCell(
                            Container(
                              width: 120,
                              padding: EdgeInsets.all(4),
                              child: cours != null
                                  ? _buildCoursCell(cours)
                                  : Container(),
                            ),
                          );
                        }).toList(),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.outfit(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildCoursCell(Map<String, String> cours) {
    Color backgroundColor;
    if (cours['matiere'] == 'EPS') {
      backgroundColor = Color(0xFFFFF9C4);
    } else {
      backgroundColor = Color(0xFFE8F5E9);
    }

    return Container(
      padding: EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            cours['matiere'] ?? '',
            style: GoogleFonts.outfit(
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 2),
          Text(
            cours['salle'] ?? '',
            style: GoogleFonts.outfit(
              fontSize: 9,
              color: Colors.grey[700],
            ),
          ),
          Text(
            cours['prof'] ?? '',
            style: GoogleFonts.outfit(
              fontSize: 9,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _exportToPdf() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Export PDF en cours de développement...'),
        backgroundColor: Color(0xFF1565C0),
      ),
    );
  }
}
