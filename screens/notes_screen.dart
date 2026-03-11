import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/notes_service.dart';
import '../models/user_model.dart';

class NotesScreen extends StatefulWidget {
  @override
  _NotesScreenState createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _authService = AuthService();
  final _notesService = NotesService();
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
        title: Text('Cahier de Notes'),
        actions: [
          if (user.role == UserRole.PROFESSEUR || user.role == UserRole.ADMINISTRATEUR)
            IconButton(
              icon: Icon(Icons.add),
              onPressed: () => _showAddNoteDialog(context),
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
          
          // Moyenne générale
          Container(
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Moyenne Générale',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '${_notesService.getMoyenneGenerale(user.id, _selectedTrimestre).toStringAsFixed(2)} / 20',
                      style: GoogleFonts.outfit(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.trending_up,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          
          // Liste des matières et notes
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16),
              itemCount: _notesService.getAllMatieres().length,
              itemBuilder: (context, index) {
                final matiere = _notesService.getAllMatieres()[index];
                final moyenne = _notesService.getMoyenneMatiere(user.id, matiere.id);
                final notes = _notesService.getNotesByMatiere(user.id, matiere.id);
                
                return Card(
                  margin: EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ExpansionTile(
                    leading: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _getColorForMoyenne(moyenne).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.book,
                        color: _getColorForMoyenne(moyenne),
                      ),
                    ),
                    title: Text(
                      matiere.nom,
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      'Coefficient: ${matiere.coefficient}',
                      style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    trailing: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getColorForMoyenne(moyenne),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        moyenne > 0 ? moyenne.toStringAsFixed(2) : '--',
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    children: [
                      if (notes.isEmpty)
                        Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Aucune note pour cette matière',
                            style: GoogleFonts.outfit(
                              color: Colors.grey,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        )
                      else
                        ...notes.map((note) => ListTile(
                          dense: true,
                          title: Text(
                            note.typeEvaluation,
                            style: GoogleFonts.outfit(fontSize: 14),
                          ),
                          subtitle: Text(
                            '${note.date.day}/${note.date.month}/${note.date.year}',
                            style: GoogleFonts.outfit(fontSize: 12),
                          ),
                          trailing: Text(
                            '${note.valeur}/20',
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: _getColorForMoyenne(note.valeur),
                            ),
                          ),
                        )).toList(),
                    ],
                  ),
                );
              },
            ),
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

  void _showAddNoteDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final _valeurController = TextEditingController();
    final _coefficientController = TextEditingController(text: '1');
    String _selectedMatiere = _notesService.getAllMatieres().first.id;
    String _selectedType = 'Devoir Surveillé';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ajouter une note', style: GoogleFonts.outfit()),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedMatiere,
                  decoration: InputDecoration(labelText: 'Matière'),
                  items: _notesService.getAllMatieres().map((matiere) {
                    return DropdownMenuItem(
                      value: matiere.id,
                      child: Text(matiere.nom),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) _selectedMatiere = value;
                  },
                ),
                SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedType,
                  decoration: InputDecoration(labelText: 'Type'),
                  items: [
                    'Devoir Surveillé',
                    'Interrogation',
                    'Devoir Maison',
                    'Oral',
                    'Travaux Pratiques'
                  ].map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) _selectedType = value;
                  },
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _valeurController,
                  decoration: InputDecoration(labelText: 'Note / 20'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer une note';
                    }
                    final note = double.tryParse(value);
                    if (note == null || note < 0 || note > 20) {
                      return 'Note invalide (0-20)';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _coefficientController,
                  decoration: InputDecoration(labelText: 'Coefficient'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer un coefficient';
                    }
                    final coef = double.tryParse(value);
                    if (coef == null || coef <= 0) {
                      return 'Coefficient invalide';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                final note = Note(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  eleveId: _authService.currentUser!.id,
                  matiereId: _selectedMatiere,
                  valeur: double.parse(_valeurController.text),
                  coefficient: double.parse(_coefficientController.text),
                  date: DateTime.now(),
                  typeEvaluation: _selectedType,
                  trimestre: _selectedTrimestre,
                );
                
                _notesService.addNote(note);
                Navigator.pop(context);
                setState(() {});
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Note ajoutée avec succès')),
                );
              }
            },
            child: Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}
