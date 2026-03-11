import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class ConduiteService extends ChangeNotifier {
  final List<Punition> _punitions = [
    Punition(
      id: '1',
      eleveId: '3',
      motif: 'Retard non justifié',
      heuresColle: 1,
      date: DateTime.now().subtract(Duration(days: 7)),
      gravite: 'Légère',
      effectuee: true,
    ),
    Punition(
      id: '2',
      eleveId: '3',
      motif: 'Bavardage en classe',
      heuresColle: 2,
      date: DateTime.now().subtract(Duration(days: 3)),
      gravite: 'Moyenne',
      effectuee: false,
    ),
  ];

  final List<Absence> _absences = [
    Absence(
      id: '1',
      eleveId: '3',
      date: DateTime.now().subtract(Duration(days: 15)),
      matiere: 'Mathématiques',
      justifiee: true,
      motif: 'Rendez-vous médical',
    ),
    Absence(
      id: '2',
      eleveId: '3',
      date: DateTime.now().subtract(Duration(days: 5)),
      matiere: 'Physique',
      justifiee: false,
    ),
  ];

  // Constantes pour les seuils
  static const int SEUIL_HEURES_AVERTISSEMENT = 5;
  static const int SEUIL_HEURES_BLAME = 10;
  static const int SEUIL_HEURES_EXCLUSION = 15;
  static const int SEUIL_ABSENCES_AVERTISSEMENT = 3;
  static const int SEUIL_ABSENCES_CONVOCATION = 5;

  List<Punition> getPunitionsByEleve(String eleveId) {
    return _punitions.where((p) => p.eleveId == eleveId).toList();
  }

  List<Absence> getAbsencesByEleve(String eleveId) {
    return _absences.where((a) => a.eleveId == eleveId).toList();
  }

  int getTotalHeuresColle(String eleveId) {
    final punitions = getPunitionsByEleve(eleveId);
    return punitions.fold(0, (sum, p) => sum + p.heuresColle);
  }

  int getHeuresColleRestantes(String eleveId) {
    final punitions = getPunitionsByEleve(eleveId);
    return punitions
        .where((p) => !p.effectuee)
        .fold(0, (sum, p) => sum + p.heuresColle);
  }

  int getTotalAbsences(String eleveId) {
    return getAbsencesByEleve(eleveId).length;
  }

  int getAbsencesNonJustifiees(String eleveId) {
    return getAbsencesByEleve(eleveId).where((a) => !a.justifiee).length;
  }

  String getNiveauConduite(String eleveId) {
    final heuresColle = getTotalHeuresColle(eleveId);
    final absencesNonJustifiees = getAbsencesNonJustifiees(eleveId);

    if (heuresColle >= SEUIL_HEURES_EXCLUSION || 
        absencesNonJustifiees >= SEUIL_ABSENCES_CONVOCATION) {
      return 'Critique';
    } else if (heuresColle >= SEUIL_HEURES_BLAME || 
               absencesNonJustifiees >= SEUIL_ABSENCES_AVERTISSEMENT) {
      return 'Moyen';
    } else if (heuresColle >= SEUIL_HEURES_AVERTISSEMENT) {
      return 'À surveiller';
    } else {
      return 'Bon';
    }
  }

  double getNoteConduite(String eleveId) {
    final heuresColle = getTotalHeuresColle(eleveId);
    final absencesNonJustifiees = getAbsencesNonJustifiees(eleveId);

    double note = 20.0;
    
    // Déduction pour heures de colle
    note -= heuresColle * 0.5;
    
    // Déduction pour absences non justifiées
    note -= absencesNonJustifiees * 1.0;

    return note < 0 ? 0 : note;
  }

  Future<bool> addPunition(Punition punition) async {
    try {
      await Future.delayed(Duration(milliseconds: 300));
      _punitions.add(punition);
      notifyListeners();
      return true;
    } catch (e) {
      print('Erreur ajout punition: $e');
      return false;
    }
  }

  Future<bool> updatePunition(Punition punition) async {
    try {
      await Future.delayed(Duration(milliseconds: 300));
      final index = _punitions.indexWhere((p) => p.id == punition.id);
      if (index != -1) {
        _punitions[index] = punition;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Erreur modification punition: $e');
      return false;
    }
  }

  Future<bool> deletePunition(String punitionId) async {
    try {
      await Future.delayed(Duration(milliseconds: 300));
      _punitions.removeWhere((p) => p.id == punitionId);
      notifyListeners();
      return true;
    } catch (e) {
      print('Erreur suppression punition: $e');
      return false;
    }
  }

  Future<bool> addAbsence(Absence absence) async {
    try {
      await Future.delayed(Duration(milliseconds: 300));
      _absences.add(absence);
      notifyListeners();
      return true;
    } catch (e) {
      print('Erreur ajout absence: $e');
      return false;
    }
  }

  Future<bool> updateAbsence(Absence absence) async {
    try {
      await Future.delayed(Duration(milliseconds: 300));
      final index = _absences.indexWhere((a) => a.id == absence.id);
      if (index != -1) {
        _absences[index] = absence;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Erreur modification absence: $e');
      return false;
    }
  }

  Future<bool> deleteAbsence(String absenceId) async {
    try {
      await Future.delayed(Duration(milliseconds: 300));
      _absences.removeWhere((a) => a.id == absenceId);
      notifyListeners();
      return true;
    } catch (e) {
      print('Erreur suppression absence: $e');
      return false;
    }
  }

  Future<bool> justifierAbsence(String absenceId, String motif) async {
    try {
      await Future.delayed(Duration(milliseconds: 300));
      final index = _absences.indexWhere((a) => a.id == absenceId);
      if (index != -1) {
        final absence = _absences[index];
        _absences[index] = Absence(
          id: absence.id,
          eleveId: absence.eleveId,
          date: absence.date,
          matiere: absence.matiere,
          justifiee: true,
          motif: motif,
        );
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Erreur justification absence: $e');
      return false;
    }
  }

  Future<bool> marquerColleEffectuee(String punitionId) async {
    try {
      await Future.delayed(Duration(milliseconds: 300));
      final index = _punitions.indexWhere((p) => p.id == punitionId);
      if (index != -1) {
        final punition = _punitions[index];
        _punitions[index] = Punition(
          id: punition.id,
          eleveId: punition.eleveId,
          motif: punition.motif,
          heuresColle: punition.heuresColle,
          date: punition.date,
          gravite: punition.gravite,
          effectuee: true,
        );
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Erreur marquage colle: $e');
      return false;
    }
  }
}
