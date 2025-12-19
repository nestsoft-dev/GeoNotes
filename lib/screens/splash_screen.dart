import 'package:flutter/material.dart';
import 'package:goenotes/screens/notes_list_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const NotesListScreen()),
      );
    });
    return Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
