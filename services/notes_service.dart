import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class NotesService extends ChangeNotifier {
  final List<Note> _notes = [
    Note(
      id: '1',
      eleveId: '3',
      matiereId: '1',
      valeur: 15.5,
      coefficient: 2,
      date: DateTime.now().subtract(Duration(days: 10)),
      typeEvaluation: 'Devoir Surveillé',
      trimestre: 'Trimestre 1',
    ),
    Note(
      id: '2',
      eleveId: '3',
      matiereId: '2',
      valeur: 14.0,
      coefficient: 1.5,
      date: DateTime.now().subtract(Duration(days: 5)),
      typeEvaluation: 'Interrogation',
      trimestre: 'Trimestre 1',
    ),
  ];

  final List<Matiere> _matieres = [
    Matiere(id: '1', nom: 'Mathématiques', coefficient: 4, professeurId: '2'),
    Matiere(id: '2', nom: 'Physique-Chimie', coefficient: 3.5, professeurId: '2'),
    Matiere(id: '3', nom: 'SVT', coefficient: 2, professeurId: '2'),
    Matiere(id: '4', nom: 'Français', coefficient: 3, professeurId: '2'),
    Matiere(id: '5', nom: 'Histoire-Géo', coefficient: 2.5, professeurId: '2'),
    Matiere(id: '6', nom: 'Anglais', coefficient: 2, professeurId: '2'),
    Matiere(id: '7', nom: 'Philosophie', coefficient: 3, professeurId: '2'),
  ];

  List<Note> getNotesByEleve(String eleveId) {
    return _notes.where((n) => n.eleveId == eleveId).toList();
  }

  List<Note> getNotesByMatiere(String eleveId, String matiereId) {
    return _notes
        .where((n) => n.eleveId == eleveId && n.matiereId == matiereId)
        .toList();
  }

  double getMoyenneMatiere(String eleveId, String matiereId) {
    final notes = getNotesByMatiere(eleveId, matiereId);
    if (notes.isEmpty) return 0;

    double somme = 0;
    double coefficients = 0;

    for (var note in notes) {
      somme += note.valeur * note.coefficient;
      coefficients += note.coefficient;
    }

    return coefficients > 0 ? somme / coefficients : 0;
  }

  double getMoyenneGenerale(String eleveId, String trimestre) {
    final notesEleve = _notes
        .where((n) => n.eleveId == eleveId && n.trimestre == trimestre)
        .toList();

    if (notesEleve.isEmpty) return 0;

    Map<String, List<Note>> notesByMatiere = {};
    for (var note in notesEleve) {
      if (!notesByMatiere.containsKey(note.matiereId)) {
        notesByMatiere[note.matiereId] = [];
      }
      notesByMatiere[note.matiereId]!.add(note);
    }

    double somme = 0;
    double coefficientTotal = 0;

    for (var matiereId in notesByMatiere.keys) {
      final matiere = _matieres.firstWhere((m) => m.id == matiereId);
      final moyenneMatiere = getMoyenneMatiere(eleveId, matiereId);
      
      somme += moyenneMatiere * matiere.coefficient;
      coefficientTotal += matiere.coefficient;
    }

    return coefficientTotal > 0 ? somme / coefficientTotal : 0;
  }

  Future<bool> addNote(Note note) async {
    try {
      await Future.delayed(Duration(milliseconds: 300));
      _notes.add(note);
      notifyListeners();
      return true;
    } catch (e) {
      print('Erreur ajout note: $e');
      return false;
    }
  }

  Future<bool> updateNote(Note note) async {
    try {
      await Future.delayed(Duration(milliseconds: 300));
      final index = _notes.indexWhere((n) => n.id == note.id);
      if (index != -1) {
        _notes[index] = note;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Erreur modification note: $e');
      return false;
    }
  }

  Future<bool> deleteNote(String noteId) async {
    try {
      await Future.delayed(Duration(milliseconds: 300));
      _notes.removeWhere((n) => n.id == noteId);
      notifyListeners();
      return true;
    } catch (e) {
      print('Erreur suppression note: $e');
      return false;
    }
  }

  List<Matiere> getAllMatieres() {
    return _matieres;
  }

  Matiere? getMatiereById(String id) {
    try {
      return _matieres.firstWhere((m) => m.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<bool> addMatiere(Matiere matiere) async {
    try {
      await Future.delayed(Duration(milliseconds: 300));
      _matieres.add(matiere);
      notifyListeners();
      return true;
    } catch (e) {
      print('Erreur ajout matière: $e');
      return false;
    }
  }
}
