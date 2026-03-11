import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/conduite_screen.dart';
import 'screens/bulletin_screen.dart';
import 'screens/emploi_temps_screen.dart';
import 'screens/admin_screen.dart';
import 'models/user_model.dart';
import 'services/auth_service.dart';

void main() {
  runApp(JeanPiagetApp());
}

class JeanPiagetApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CPET Jean Piaget - Gestion Scolaire',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        primaryColor: Color(0xFF1565C0),
        scaffoldBackgroundColor: Color(0xFFF5F5F5),
        textTheme: GoogleFonts.outfitTextTheme(
          Theme.of(context).textTheme,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF1565C0),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => LoginScreen(),
        '/home': (context) => HomeScreen(),
        '/notes': (context) => NotesScreen(),
        '/conduite': (context) => ConduiteScreen(),
        '/bulletin': (context) => BulletinScreen(),
        '/emploi-temps': (context) => EmploiTempsScreen(),
        '/admin': (context) => AdminScreen(),
      },
    );
  }
}
