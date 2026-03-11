import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  User? _currentUser;
  
  User? get currentUser => _currentUser;
  
  bool get isAuthenticated => _currentUser != null;

  // Simulation de la base de données avec des utilisateurs de démonstration
  final List<User> _users = [
    User(
      id: '1',
      nom: 'Admin',
      prenom: 'Principal',
      email: 'admin@jeanpiaget.com',
      motDePasse: 'admin123',
      role: UserRole.ADMINISTRATEUR,
    ),
    User(
      id: '2',
      nom: 'Dupont',
      prenom: 'Marie',
      email: 'marie.dupont@jeanpiaget.com',
      motDePasse: 'prof123',
      role: UserRole.PROFESSEUR,
    ),
    User(
      id: '3',
      nom: 'Martin',
      prenom: 'Jean',
      email: 'jean.martin@eleve.jeanpiaget.com',
      motDePasse: 'eleve123',
      role: UserRole.ELEVE,
      classe: 'Terminale S1',
      matricule: 'TS1-2024-001',
    ),
  ];

  Future<bool> login(String email, String motDePasse) async {
    try {
      // Simulation d'une requête API
      await Future.delayed(Duration(seconds: 1));
      
      final user = _users.firstWhere(
        (u) => u.email == email && u.motDePasse == motDePasse,
        orElse: () => throw Exception('Identifiants incorrects'),
      );
      
      _currentUser = user;
      notifyListeners();
      return true;
    } catch (e) {
      print('Erreur de connexion: $e');
      return false;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    notifyListeners();
  }

  Future<bool> register(User user) async {
    try {
      // Simulation d'une requête API
      await Future.delayed(Duration(milliseconds: 500));
      
      // Vérifier si l'email existe déjà
      if (_users.any((u) => u.email == user.email)) {
        throw Exception('Cet email est déjà utilisé');
      }
      
      _users.add(user);
      return true;
    } catch (e) {
      print('Erreur d\'inscription: $e');
      return false;
    }
  }

  Future<List<User>> getAllUsers() async {
    await Future.delayed(Duration(milliseconds: 300));
    return _users;
  }

  Future<List<User>> getUsersByRole(UserRole role) async {
    await Future.delayed(Duration(milliseconds: 300));
    return _users.where((u) => u.role == role).toList();
  }

  Future<bool> updateUser(User user) async {
    try {
      await Future.delayed(Duration(milliseconds: 300));
      final index = _users.indexWhere((u) => u.id == user.id);
      if (index != -1) {
        _users[index] = user;
        return true;
      }
      return false;
    } catch (e) {
      print('Erreur de mise à jour: $e');
      return false;
    }
  }

  Future<bool> deleteUser(String userId) async {
    try {
      await Future.delayed(Duration(milliseconds: 300));
      _users.removeWhere((u) => u.id == userId);
      return true;
    } catch (e) {
      print('Erreur de suppression: $e');
      return false;
    }
  }
}
