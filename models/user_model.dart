class User {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String motDePasse;
  final UserRole role;
  final String? classe;
  final String? matricule;

  User({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.motDePasse,
    required this.role,
    this.classe,
    this.matricule,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      nom: json['nom'],
      prenom: json['prenom'],
      email: json['email'],
      motDePasse: json['motDePasse'],
      role: UserRole.values.firstWhere((e) => e.toString() == json['role']),
      classe: json['classe'],
      matricule: json['matricule'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'motDePasse': motDePasse,
      'role': role.toString(),
      'classe': classe,
      'matricule': matricule,
    };
  }
}

enum UserRole {
  ELEVE,
  PROFESSEUR,
  ADMINISTRATEUR,
}

class Note {
  final String id;
  final String eleveId;
  final String matiereId;
  final double valeur;
  final double coefficient;
  final DateTime date;
  final String typeEvaluation;
  final String trimestre;

  Note({
    required this.id,
    required this.eleveId,
    required this.matiereId,
    required this.valeur,
    required this.coefficient,
    required this.date,
    required this.typeEvaluation,
    required this.trimestre,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      eleveId: json['eleveId'],
      matiereId: json['matiereId'],
      valeur: json['valeur'].toDouble(),
      coefficient: json['coefficient'].toDouble(),
      date: DateTime.parse(json['date']),
      typeEvaluation: json['typeEvaluation'],
      trimestre: json['trimestre'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eleveId': eleveId,
      'matiereId': matiereId,
      'valeur': valeur,
      'coefficient': coefficient,
      'date': date.toIso8601String(),
      'typeEvaluation': typeEvaluation,
      'trimestre': trimestre,
    };
  }
}

class Matiere {
  final String id;
  final String nom;
  final double coefficient;
  final String professeurId;

  Matiere({
    required this.id,
    required this.nom,
    required this.coefficient,
    required this.professeurId,
  });

  factory Matiere.fromJson(Map<String, dynamic> json) {
    return Matiere(
      id: json['id'],
      nom: json['nom'],
      coefficient: json['coefficient'].toDouble(),
      professeurId: json['professeurId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'coefficient': coefficient,
      'professeurId': professeurId,
    };
  }
}

class Punition {
  final String id;
  final String eleveId;
  final String motif;
  final int heuresColle;
  final DateTime date;
  final String gravite;
  final bool effectuee;

  Punition({
    required this.id,
    required this.eleveId,
    required this.motif,
    required this.heuresColle,
    required this.date,
    required this.gravite,
    this.effectuee = false,
  });

  factory Punition.fromJson(Map<String, dynamic> json) {
    return Punition(
      id: json['id'],
      eleveId: json['eleveId'],
      motif: json['motif'],
      heuresColle: json['heuresColle'],
      date: DateTime.parse(json['date']),
      gravite: json['gravite'],
      effectuee: json['effectuee'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eleveId': eleveId,
      'motif': motif,
      'heuresColle': heuresColle,
      'date': date.toIso8601String(),
      'gravite': gravite,
      'effectuee': effectuee,
    };
  }
}

class Absence {
  final String id;
  final String eleveId;
  final DateTime date;
  final String matiere;
  final bool justifiee;
  final String? motif;

  Absence({
    required this.id,
    required this.eleveId,
    required this.date,
    required this.matiere,
    this.justifiee = false,
    this.motif,
  });

  factory Absence.fromJson(Map<String, dynamic> json) {
    return Absence(
      id: json['id'],
      eleveId: json['eleveId'],
      date: DateTime.parse(json['date']),
      matiere: json['matiere'],
      justifiee: json['justifiee'] ?? false,
      motif: json['motif'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eleveId': eleveId,
      'date': date.toIso8601String(),
      'matiere': matiere,
      'justifiee': justifiee,
      'motif': motif,
    };
  }
}

class Salle {
  final String id;
  final String nom;
  final int capacite;
  final String type;

  Salle({
    required this.id,
    required this.nom,
    required this.capacite,
    required this.type,
  });

  factory Salle.fromJson(Map<String, dynamic> json) {
    return Salle(
      id: json['id'],
      nom: json['nom'],
      capacite: json['capacite'],
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'capacite': capacite,
      'type': type,
    };
  }
}

class EmploiDuTemps {
  final String id;
  final String classeId;
  final String jour;
  final String heureDebut;
  final String heureFin;
  final String matiereId;
  final String salleId;
  final String professeurId;

  EmploiDuTemps({
    required this.id,
    required this.classeId,
    required this.jour,
    required this.heureDebut,
    required this.heureFin,
    required this.matiereId,
    required this.salleId,
    required this.professeurId,
  });

  factory EmploiDuTemps.fromJson(Map<String, dynamic> json) {
    return EmploiDuTemps(
      id: json['id'],
      classeId: json['classeId'],
      jour: json['jour'],
      heureDebut: json['heureDebut'],
      heureFin: json['heureFin'],
      matiereId: json['matiereId'],
      salleId: json['salleId'],
      professeurId: json['professeurId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'classeId': classeId,
      'jour': jour,
      'heureDebut': heureDebut,
      'heureFin': heureFin,
      'matiereId': matiereId,
      'salleId': salleId,
      'professeurId': professeurId,
    };
  }
}
