import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/conduite_service.dart';
import '../models/user_model.dart';

class ConduiteScreen extends StatefulWidget {
  @override
  _ConduiteScreenState createState() => _ConduiteScreenState();
}

class _ConduiteScreenState extends State<ConduiteScreen> with SingleTickerProviderStateMixin {
  final _authService = AuthService();
  final _conduiteService = ConduiteService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    
    if (user == null) {
      Future.microtask(() => Navigator.pushReplacementNamed(context, '/'));
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final niveauConduite = _conduiteService.getNiveauConduite(user.id);
    final noteConduite = _conduiteService.getNoteConduite(user.id);
    final heuresColleTotal = _conduiteService.getTotalHeuresColle(user.id);
    final heuresColleRestantes = _conduiteService.getHeuresColleRestantes(user.id);
    final absencesTotal = _conduiteService.getTotalAbsences(user.id);
    final absencesNonJustifiees = _conduiteService.getAbsencesNonJustifiees(user.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('Cahier de Conduite'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Punitions'),
            Tab(text: 'Absences'),
          ],
        ),
        actions: [
          if (user.role == UserRole.PROFESSEUR || user.role == UserRole.ADMINISTRATEUR)
            PopupMenuButton<String>(
              icon: Icon(Icons.add),
              onSelected: (value) {
                if (value == 'punition') {
                  _showAddPunitionDialog(context);
                } else if (value == 'absence') {
                  _showAddAbsenceDialog(context);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'punition',
                  child: Row(
                    children: [
                      Icon(Icons.warning, size: 20),
                      SizedBox(width: 8),
                      Text('Ajouter punition'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'absence',
                  child: Row(
                    children: [
                      Icon(Icons.event_busy, size: 20),
                      SizedBox(width: 8),
                      Text('Ajouter absence'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          // Vue d'ensemble de la conduite
          Container(
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _getGradientColors(niveauConduite),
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
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Niveau de Conduite',
                          style: GoogleFonts.outfit(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          niveauConduite,
                          style: GoogleFonts.outfit(
                            fontSize: 28,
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
                        _getIconForNiveau(niveauConduite),
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Divider(color: Colors.white24),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('Note', '${noteConduite.toStringAsFixed(1)}/20'),
                    _buildStatItem('Heures colle', '$heuresColleRestantes/$heuresColleTotal'),
                    _buildStatItem('Absences', '$absencesNonJustifiees/$absencesTotal'),
                  ],
                ),
              ],
            ),
          ),
          
          // Contenu des onglets
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPunitionsTab(user.id),
                _buildAbsencesTab(user.id),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildPunitionsTab(String eleveId) {
    final punitions = _conduiteService.getPunitionsByEleve(eleveId);
    
    if (punitions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text(
              'Aucune punition',
              style: GoogleFonts.outfit(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: punitions.length,
      itemBuilder: (context, index) {
        final punition = punitions[index];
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
                color: _getColorForGravite(punition.gravite).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                punition.effectuee ? Icons.check_circle : Icons.warning,
                color: _getColorForGravite(punition.gravite),
              ),
            ),
            title: Text(
              punition.motif,
              style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text(
                  '${punition.heuresColle}h de colle - ${punition.gravite}',
                  style: GoogleFonts.outfit(fontSize: 12),
                ),
                Text(
                  '${punition.date.day}/${punition.date.month}/${punition.date.year}',
                  style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            trailing: punition.effectuee
                ? Chip(
                    label: Text('Effectuée', style: TextStyle(fontSize: 10)),
                    backgroundColor: Colors.green,
                    labelStyle: TextStyle(color: Colors.white),
                  )
                : Chip(
                    label: Text('En attente', style: TextStyle(fontSize: 10)),
                    backgroundColor: Colors.orange,
                    labelStyle: TextStyle(color: Colors.white),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildAbsencesTab(String eleveId) {
    final absences = _conduiteService.getAbsencesByEleve(eleveId);
    
    if (absences.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text(
              'Aucune absence',
              style: GoogleFonts.outfit(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: absences.length,
      itemBuilder: (context, index) {
        final absence = absences[index];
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
                color: (absence.justifiee ? Colors.green : Colors.orange)
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                absence.justifiee ? Icons.check : Icons.event_busy,
                color: absence.justifiee ? Colors.green : Colors.orange,
              ),
            ),
            title: Text(
              absence.matiere,
              style: GoogleFonts.outfit(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text(
                  '${absence.date.day}/${absence.date.month}/${absence.date.year}',
                  style: GoogleFonts.outfit(fontSize: 12),
                ),
                if (absence.motif != null)
                  Text(
                    'Motif: ${absence.motif}',
                    style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey),
                  ),
              ],
            ),
            trailing: absence.justifiee
                ? Chip(
                    label: Text('Justifiée', style: TextStyle(fontSize: 10)),
                    backgroundColor: Colors.green,
                    labelStyle: TextStyle(color: Colors.white),
                  )
                : Chip(
                    label: Text('Non justifiée', style: TextStyle(fontSize: 10)),
                    backgroundColor: Colors.orange,
                    labelStyle: TextStyle(color: Colors.white),
                  ),
          ),
        );
      },
    );
  }

  List<Color> _getGradientColors(String niveau) {
    switch (niveau) {
      case 'Bon':
        return [Color(0xFF4CAF50), Color(0xFF388E3C)];
      case 'À surveiller':
        return [Color(0xFFFFC107), Color(0xFFFFA000)];
      case 'Moyen':
        return [Color(0xFFFF9800), Color(0xFFF57C00)];
      case 'Critique':
        return [Color(0xFFF44336), Color(0xFFD32F2F)];
      default:
        return [Color(0xFF1565C0), Color(0xFF0D47A1)];
    }
  }

  IconData _getIconForNiveau(String niveau) {
    switch (niveau) {
      case 'Bon':
        return Icons.sentiment_very_satisfied;
      case 'À surveiller':
        return Icons.sentiment_neutral;
      case 'Moyen':
        return Icons.sentiment_dissatisfied;
      case 'Critique':
        return Icons.sentiment_very_dissatisfied;
      default:
        return Icons.person;
    }
  }

  Color _getColorForGravite(String gravite) {
    switch (gravite) {
      case 'Légère':
        return Color(0xFFFFC107);
      case 'Moyenne':
        return Color(0xFFFF9800);
      case 'Grave':
        return Color(0xFFF44336);
      default:
        return Colors.grey;
    }
  }

  void _showAddPunitionDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final _motifController = TextEditingController();
    final _heuresController = TextEditingController(text: '1');
    String _selectedGravite = 'Moyenne';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ajouter une punition', style: GoogleFonts.outfit()),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _motifController,
                  decoration: InputDecoration(labelText: 'Motif'),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer un motif';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _heuresController,
                  decoration: InputDecoration(labelText: 'Heures de colle'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer le nombre d\'heures';
                    }
                    final heures = int.tryParse(value);
                    if (heures == null || heures <= 0) {
                      return 'Nombre d\'heures invalide';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedGravite,
                  decoration: InputDecoration(labelText: 'Gravité'),
                  items: ['Légère', 'Moyenne', 'Grave'].map((gravite) {
                    return DropdownMenuItem(
                      value: gravite,
                      child: Text(gravite),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) _selectedGravite = value;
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
                final punition = Punition(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  eleveId: _authService.currentUser!.id,
                  motif: _motifController.text,
                  heuresColle: int.parse(_heuresController.text),
                  date: DateTime.now(),
                  gravite: _selectedGravite,
                  effectuee: false,
                );
                
                _conduiteService.addPunition(punition);
                Navigator.pop(context);
                setState(() {});
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Punition ajoutée')),
                );
              }
            },
            child: Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void _showAddAbsenceDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final _matiereController = TextEditingController();
    DateTime _selectedDate = DateTime.now();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Ajouter une absence', style: GoogleFonts.outfit()),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _matiereController,
                decoration: InputDecoration(labelText: 'Matière'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer la matière';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              ListTile(
                title: Text('Date'),
                subtitle: Text(
                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                ),
                trailing: Icon(Icons.calendar_today),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime.now().subtract(Duration(days: 365)),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() => _selectedDate = date);
                  }
                },
              ),
            ],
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
                final absence = Absence(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  eleveId: _authService.currentUser!.id,
                  date: _selectedDate,
                  matiere: _matiereController.text,
                  justifiee: false,
                );
                
                _conduiteService.addAbsence(absence);
                Navigator.pop(context);
                setState(() {});
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Absence ajoutée')),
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
