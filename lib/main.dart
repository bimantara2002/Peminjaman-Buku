import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://uyculwcuolyqifcrcpwv.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InV5Y3Vsd2N1b2x5cWlmY3JjcHd2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjcwODQwNjUsImV4cCI6MjA4MjY2MDA2NX0.WbQseAbF3urudH2ajEvzZx5I1FvhixO0LT3dIN3t1kE',
  );
  runApp(const LibraryApp());
}

class LibraryApp extends StatelessWidget {
  const LibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
      ),
      home: Supabase.instance.client.auth.currentSession == null
          ? const AuthScreen()
          : const HomeScreen(),
    );
  }
}
